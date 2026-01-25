(define-non-fungible-token skill-badge uint)

(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_BADGE_NOT_FOUND (err u101))
(define-constant ERR_BADGE_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_SKILL (err u103))
(define-constant ERR_INSUFFICIENT_EXPERIENCE (err u104))
(define-constant ERR_ALREADY_VERIFIED (err u105))
(define-constant ERR_VERIFICATION_FAILED (err u106))
(define-constant ERR_INVALID_LEVEL (err u107))
(define-constant ERR_SKILL_NOT_FOUND (err u108))
(define-constant ERR_INVALID_MENTOR (err u109))
(define-constant ERR_SELF_MENTORING (err u110))
(define-constant ERR_CANNOT_ENDORSE_SELF (err u111))
(define-constant ERR_ALREADY_ENDORSED (err u112))
(define-constant ERR_INVALID_ENDORSEMENT (err u113))
(define-constant ERR_TRANSFER_DISABLED (err u114))
(define-constant ERR_NOT_BADGE_OWNER (err u115))

(define-map badge-transfer-settings
  { badge-id: uint }
  { transferable: bool, transfer-count: uint, max-transfers: uint }
)

(define-data-var next-badge-id uint u1)
(define-data-var total-badges uint u0)
(define-data-var total-skills uint u0)

(define-map skills
  { skill-id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    category: (string-ascii 30),
    min-experience-hours: uint,
    created-at: uint,
    creator: principal
  }
)

(define-map badges
  { badge-id: uint }
  {
    skill-id: uint,
    holder: principal,
    level: uint,
    experience-hours: uint,
    verified: bool,
    mentor: (optional principal),
    earned-at: uint,
    verification-proof: (string-ascii 100)
  }
)

(define-map badge-endorsements
  { badge-id: uint, endorser: principal }
  { endorsement: (string-ascii 100), endorsed-at: uint }
)

(define-map user-badges
  { user: principal, skill-id: uint }
  { badge-id: uint, level: uint }
)

(define-map skill-levels
  { skill-id: uint, level: uint }
  {
    name: (string-ascii 30),
    required-hours: uint,
    requirements: (string-ascii 150)
  }
)

(define-map user-experience
  { user: principal, skill-id: uint }
  { total-hours: uint, last-updated: uint }
)

(define-map mentorship-relationships
  { mentor: principal, mentee: principal }
  { skill-id: uint, established-at: uint, active: bool }
)

(define-map skill-categories
  { category: (string-ascii 30) }
  { description: (string-ascii 100), skill-count: uint }
)

(define-public (create-skill (name (string-ascii 50)) (description (string-ascii 200)) (category (string-ascii 30)) (min-hours uint))
  (let
    (
      (skill-id (+ (var-get total-skills) u1))
      (current-block u1)
    )
    (asserts! (> (len name) u0) ERR_INVALID_SKILL)
    (asserts! (> min-hours u0) ERR_INVALID_SKILL)
    (map-set skills
      { skill-id: skill-id }
      {
        name: name,
        description: description,
        category: category,
        min-experience-hours: min-hours,
        created-at: current-block,
        creator: tx-sender
      }
    )
    (map-set skill-categories
      { category: category }
      {
        description: category,
        skill-count: (+ (default-to u0 (get skill-count (map-get? skill-categories { category: category }))) u1)
      }
    )
    (var-set total-skills skill-id)
    (ok skill-id)
  )
)

(define-public (add-skill-level (skill-id uint) (level uint) (name (string-ascii 30)) (required-hours uint) (requirements (string-ascii 150)))
  (let
    (
      (skill-info (unwrap! (map-get? skills { skill-id: skill-id }) ERR_SKILL_NOT_FOUND))
    )
    (asserts! (or (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get creator skill-info))) ERR_UNAUTHORIZED)
    (asserts! (and (>= level u1) (<= level u5)) ERR_INVALID_LEVEL)
    (asserts! (> required-hours u0) ERR_INVALID_SKILL)
    (map-set skill-levels
      { skill-id: skill-id, level: level }
      {
        name: name,
        required-hours: required-hours,
        requirements: requirements
      }
    )
    (ok true)
  )
)

(define-public (log-experience (skill-id uint) (hours uint))
  (let
    (
      (current-exp (default-to { total-hours: u0, last-updated: u0 } (map-get? user-experience { user: tx-sender, skill-id: skill-id })))
      (new-total (+ (get total-hours current-exp) hours))
      (current-block u1)
    )
    (asserts! (is-some (map-get? skills { skill-id: skill-id })) ERR_SKILL_NOT_FOUND)
    (asserts! (> hours u0) ERR_INVALID_SKILL)
    (map-set user-experience
      { user: tx-sender, skill-id: skill-id }
      { total-hours: new-total, last-updated: current-block }
    )
    (ok new-total)
  )
)

(define-public (earn-badge (skill-id uint) (level uint) (proof (string-ascii 100)))
  (let
    (
      (badge-id (var-get next-badge-id))
      (skill-info (unwrap! (map-get? skills { skill-id: skill-id }) ERR_SKILL_NOT_FOUND))
      (level-info (unwrap! (map-get? skill-levels { skill-id: skill-id, level: level }) ERR_INVALID_LEVEL))
      (user-exp (default-to { total-hours: u0, last-updated: u0 } (map-get? user-experience { user: tx-sender, skill-id: skill-id })))
      (current-block u1)
    )
    (asserts! (is-none (map-get? user-badges { user: tx-sender, skill-id: skill-id })) ERR_BADGE_ALREADY_EXISTS)
    (asserts! (>= (get total-hours user-exp) (get required-hours level-info)) ERR_INSUFFICIENT_EXPERIENCE)
    (asserts! (>= (get total-hours user-exp) (get min-experience-hours skill-info)) ERR_INSUFFICIENT_EXPERIENCE)
    (try! (nft-mint? skill-badge badge-id tx-sender))
    (map-set badges
      { badge-id: badge-id }
      {
        skill-id: skill-id,
        holder: tx-sender,
        level: level,
        experience-hours: (get total-hours user-exp),
        verified: false,
        mentor: none,
        earned-at: current-block,
        verification-proof: proof
      }
    )
    (map-set user-badges
      { user: tx-sender, skill-id: skill-id }
      { badge-id: badge-id, level: level }
    )
    (var-set next-badge-id (+ badge-id u1))
    (var-set total-badges (+ (var-get total-badges) u1))
    (ok badge-id)
  )
)

(define-public (verify-badge (badge-id uint) (mentor principal))
  (let
    (
      (badge-info (unwrap! (map-get? badges { badge-id: badge-id }) ERR_BADGE_NOT_FOUND))
      (skill-info (unwrap! (map-get? skills { skill-id: (get skill-id badge-info) }) ERR_SKILL_NOT_FOUND))
    )
    (asserts! (not (is-eq mentor (get holder badge-info))) ERR_SELF_MENTORING)
    (asserts! (not (get verified badge-info)) ERR_ALREADY_VERIFIED)
    (asserts! (or (is-eq tx-sender mentor) (is-eq tx-sender CONTRACT_OWNER) (is-eq tx-sender (get creator skill-info))) ERR_UNAUTHORIZED)
    (map-set badges
      { badge-id: badge-id }
      (merge (unwrap-panic (map-get? badges { badge-id: badge-id }))
             { verified: true, mentor: (some mentor) })
    )
    (ok true)
  )
)

(define-public (endorse-badge (badge-id uint) (endorsement (string-ascii 100)))
  (let
    (
      (badge-info (unwrap! (map-get? badges { badge-id: badge-id }) ERR_BADGE_NOT_FOUND))
      (existing (map-get? badge-endorsements { badge-id: badge-id, endorser: tx-sender }))
      (current-block u1)
    )
    (asserts! (not (is-eq tx-sender (get holder badge-info))) ERR_CANNOT_ENDORSE_SELF)
    (asserts! (> (len endorsement) u0) ERR_INVALID_ENDORSEMENT)
    (asserts! (is-none existing) ERR_ALREADY_ENDORSED)
    (map-set badge-endorsements
      { badge-id: badge-id, endorser: tx-sender }
      { endorsement: endorsement, endorsed-at: current-block }
    )
    (ok true)
  )
)

(define-public (establish-mentorship (mentee principal) (skill-id uint))
  (let
    (
      (current-block u1)
      (skill-info (unwrap! (map-get? skills { skill-id: skill-id }) ERR_SKILL_NOT_FOUND))
      (mentor-badge (map-get? user-badges { user: tx-sender, skill-id: skill-id }))
    )
    (asserts! (not (is-eq tx-sender mentee)) ERR_SELF_MENTORING)
    (asserts! (is-some mentor-badge) ERR_INVALID_MENTOR)
    (map-set mentorship-relationships
      { mentor: tx-sender, mentee: mentee }
      { skill-id: skill-id, established-at: current-block, active: true }
    )
    (ok true)
  )
)

(define-public (revoke-badge (badge-id uint))
  (let
    (
      (badge-info (unwrap! (map-get? badges { badge-id: badge-id }) ERR_BADGE_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (try! (nft-burn? skill-badge badge-id (get holder badge-info)))
    (map-delete badges { badge-id: badge-id })
    (map-delete user-badges { user: (get holder badge-info), skill-id: (get skill-id badge-info) })
    (var-set total-badges (- (var-get total-badges) u1))
    (ok true)
  )
)

(define-public (upgrade-badge (skill-id uint) (new-level uint) (proof (string-ascii 100)))
  (let
    (
      (current-badge (unwrap! (map-get? user-badges { user: tx-sender, skill-id: skill-id }) ERR_BADGE_NOT_FOUND))
      (badge-info (unwrap! (map-get? badges { badge-id: (get badge-id current-badge) }) ERR_BADGE_NOT_FOUND))
      (level-info (unwrap! (map-get? skill-levels { skill-id: skill-id, level: new-level }) ERR_INVALID_LEVEL))
      (user-exp (default-to { total-hours: u0, last-updated: u0 } (map-get? user-experience { user: tx-sender, skill-id: skill-id })))
    )
    (asserts! (> new-level (get level current-badge)) ERR_INVALID_LEVEL)
    (asserts! (>= (get total-hours user-exp) (get required-hours level-info)) ERR_INSUFFICIENT_EXPERIENCE)
    (map-set badges
      { badge-id: (get badge-id current-badge) }
      (merge badge-info
             {
               level: new-level,
               experience-hours: (get total-hours user-exp),
               verified: false,
               verification-proof: proof
             })
    )
    (map-set user-badges
      { user: tx-sender, skill-id: skill-id }
      { badge-id: (get badge-id current-badge), level: new-level }
    )
    (ok (get badge-id current-badge))
  )
)

(define-read-only (get-skill (skill-id uint))
  (map-get? skills { skill-id: skill-id })
)

(define-read-only (get-badge (badge-id uint))
  (map-get? badges { badge-id: badge-id })
)

(define-read-only (get-badge-endorsement (badge-id uint) (endorser principal))
  (map-get? badge-endorsements { badge-id: badge-id, endorser: endorser })
)

(define-read-only (get-user-badge (user principal) (skill-id uint))
  (map-get? user-badges { user: user, skill-id: skill-id })
)

(define-read-only (get-skill-level (skill-id uint) (level uint))
  (map-get? skill-levels { skill-id: skill-id, level: level })
)

(define-read-only (get-user-experience (user principal) (skill-id uint))
  (map-get? user-experience { user: user, skill-id: skill-id })
)

(define-read-only (get-mentorship (mentor principal) (mentee principal))
  (map-get? mentorship-relationships { mentor: mentor, mentee: mentee })
)

(define-read-only (get-skill-category (category (string-ascii 30)))
  (map-get? skill-categories { category: category })
)

(define-read-only (get-contract-stats)
  {
    total-badges: (var-get total-badges),
    total-skills: (var-get total-skills),
    next-badge-id: (var-get next-badge-id)
  }
)

(define-read-only (get-badge-owner (badge-id uint))
  (nft-get-owner? skill-badge badge-id)
)

(define-public (enable-badge-transfer (badge-id uint) (max-transfers uint))
  (let
    (
      (badge-info (unwrap! (map-get? badges { badge-id: badge-id }) ERR_BADGE_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get holder badge-info)) ERR_NOT_BADGE_OWNER)
    (map-set badge-transfer-settings
      { badge-id: badge-id }
      { transferable: true, transfer-count: u0, max-transfers: max-transfers }
    )
    (ok true)
  )
)

(define-public (transfer-badge (badge-id uint) (recipient principal))
  (let
    (
      (badge-info (unwrap! (map-get? badges { badge-id: badge-id }) ERR_BADGE_NOT_FOUND))
      (transfer-settings (unwrap! (map-get? badge-transfer-settings { badge-id: badge-id }) ERR_TRANSFER_DISABLED))
      (current-holder (get holder badge-info))
    )
    (asserts! (is-eq tx-sender current-holder) ERR_NOT_BADGE_OWNER)
    (asserts! (get transferable transfer-settings) ERR_TRANSFER_DISABLED)
    (asserts! (< (get transfer-count transfer-settings) (get max-transfers transfer-settings)) ERR_TRANSFER_DISABLED)
    (asserts! (is-none (map-get? user-badges { user: recipient, skill-id: (get skill-id badge-info) })) ERR_BADGE_ALREADY_EXISTS)
    (try! (nft-transfer? skill-badge badge-id current-holder recipient))
    (map-set badges
      { badge-id: badge-id }
      (merge badge-info { holder: recipient, verified: false, mentor: none })
    )
    (map-delete user-badges { user: current-holder, skill-id: (get skill-id badge-info) })
    (map-set user-badges
      { user: recipient, skill-id: (get skill-id badge-info) }
      { badge-id: badge-id, level: (get level badge-info) }
    )
    (map-set badge-transfer-settings
      { badge-id: badge-id }
      (merge transfer-settings { transfer-count: (+ (get transfer-count transfer-settings) u1) })
    )
    (ok true)
  )
)

(define-public (disable-badge-transfer (badge-id uint))
  (let
    (
      (badge-info (unwrap! (map-get? badges { badge-id: badge-id }) ERR_BADGE_NOT_FOUND))
    )
    (asserts! (is-eq tx-sender (get holder badge-info)) ERR_NOT_BADGE_OWNER)
    (map-set badge-transfer-settings
      { badge-id: badge-id }
      (merge (default-to { transferable: false, transfer-count: u0, max-transfers: u0 } (map-get? badge-transfer-settings { badge-id: badge-id }))
             { transferable: false })
    )
    (ok true)
  )
)

(define-read-only (get-badge-transfer-settings (badge-id uint))
  (map-get? badge-transfer-settings { badge-id: badge-id })
)

(define-read-only (can-earn-badge (user principal) (skill-id uint) (level uint))
  (let
    (
      (skill-info (map-get? skills { skill-id: skill-id }))
      (level-info (map-get? skill-levels { skill-id: skill-id, level: level }))
      (user-exp (default-to { total-hours: u0, last-updated: u0 } (map-get? user-experience { user: user, skill-id: skill-id })))
      (existing-badge (map-get? user-badges { user: user, skill-id: skill-id }))
    )
    (and
      (is-some skill-info)
      (is-some level-info)
      (is-none existing-badge)
      (>= (get total-hours user-exp) (get required-hours (unwrap-panic level-info)))
      (>= (get total-hours user-exp) (get min-experience-hours (unwrap-panic skill-info)))
    )
  )
)
