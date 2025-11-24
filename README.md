# 🎯 Skill Badging for Hobbyists

A decentralized skill verification and badging system built on the Stacks blockchain using Clarity smart contracts. This platform allows hobbyists to showcase their skills, track experience, earn verifiable badges, and connect with mentors in various domains.

## 🌟 Features

### 📚 Skill Management
- **Create Skills**: Define new skill categories with descriptions and minimum experience requirements
- **Skill Levels**: Set up progression levels (1-5) with specific hour requirements
- **Categories**: Organize skills into logical categories for better discovery

### 🏆 Badge System
- **NFT Badges**: Each badge is a unique NFT representing skill achievement
- **Progressive Levels**: Earn higher-level badges as you gain experience
- **Verification**: Badges can be verified by mentors or skill creators
- **Proof System**: Attach evidence/proof when earning badges

### 📊 Experience Tracking
- **Hour Logging**: Track time spent practicing skills
- **Progress Monitoring**: View accumulated experience across all skills
- **Historical Data**: Maintain records of learning journey

### 👥 Mentorship Network
- **Mentor Registration**: Skilled users can become mentors
- **Mentee Support**: Connect with experienced practitioners
- **Badge Verification**: Mentors can verify others' achievements

## 🚀 Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet (for testnet/mainnet deployment)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-username/skill-badging-for-hobbyist.git
cd skill-badging-for-hobbyist
```

2. Install dependencies:
```bash
npm install
```

3. Check contract compilation:
```bash
clarinet check
```

4. Run tests:
```bash
npm test
```

## 📖 Usage Guide

### 🎨 Creating a New Skill

```clarity
(contract-call? .skill-badging-for-hobbyist create-skill 
  "Guitar Playing" 
  "Learn acoustic and electric guitar techniques" 
  "Music" 
  u10)
```

### 📈 Adding Skill Levels

```clarity
(contract-call? .skill-badging-for-hobbyist add-skill-level 
  u1 
  u1 
  "Beginner" 
  u20 
  "Can play basic chords and simple songs")
```

### ⏱️ Logging Practice Hours

```clarity
(contract-call? .skill-badging-for-hobbyist log-experience u1 u5)
```

### 🏅 Earning Your First Badge

```clarity
(contract-call? .skill-badging-for-hobbyist earn-badge 
  u1 
  u1 
  "Completed beginner course and practiced 20 hours")
```

### ✅ Getting Badge Verified

```clarity
(contract-call? .skill-badging-for-hobbyist verify-badge 
  u1 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### 🎓 Becoming a Mentor

```clarity
(contract-call? .skill-badging-for-hobbyist establish-mentorship 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  u1)
```

## 🔍 Reading Contract Data

### View Available Skills
```clarity
(contract-call? .skill-badging-for-hobbyist get-skill u1)
```

### Check User's Badge
```clarity
(contract-call? .skill-badging-for-hobbyist get-user-badge 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1)
```

### View Experience Progress
```clarity
(contract-call? .skill-badging-for-hobbyist get-user-experience 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1)
```

### Check Eligibility
```clarity
(contract-call? .skill-badging-for-hobbyist can-earn-badge 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1 u2)
```

## 🏗️ Contract Architecture

### Data Structures

- **Skills**: Core skill definitions with categories and requirements
- **Badges**: NFT tokens representing achieved skill levels
- **User Experience**: Time tracking for each user-skill combination
- **Skill Levels**: Progressive achievement tiers
- **Mentorships**: Mentor-mentee relationships
- **Categories**: Skill organization system

### Key Functions

#### Public Functions
- `create-skill`: Define new skills
- `add-skill-level`: Set progression levels
- `log-experience`: Track practice time
- `earn-badge`: Claim skill achievements
- `verify-badge`: Mentor verification
- `establish-mentorship`: Create mentor relationships
- `upgrade-badge`: Progress to higher levels
- `revoke-badge`: Admin function for moderation

#### Read-Only Functions
- `get-skill`: Retrieve skill information
- `get-badge`: View badge details
- `get-user-badge`: Check user's badges
- `get-user-experience`: View experience data
- `can-earn-badge`: Check eligibility
- `get-contract-stats`: Platform statistics

## 🛡️ Error Codes

| Code | Error | Description |
|------|--------|-----------|
| u100 | ERR_UNAUTHORIZED | Insufficient permissions |
| u101 | ERR_BADGE_NOT_FOUND | Badge doesn't exist |
| u102 | ERR_BADGE_ALREADY_EXISTS | User already has badge for skill |
| u103 | ERR_INVALID_SKILL | Invalid skill parameters |
| u104 | ERR_INSUFFICIENT_EXPERIENCE | Not enough practice hours |
| u105 | ERR_ALREADY_VERIFIED | Badge already verified |
| u106 | ERR_VERIFICATION_FAILED | Verification process failed |
| u107 | ERR_INVALID_LEVEL | Invalid skill level |
| u108 | ERR_SKILL_NOT_FOUND | Skill doesn't exist |
| u109 | ERR_INVALID_MENTOR | Invalid mentor credentials |
| u110 | ERR_SELF_MENTORING | Cannot mentor yourself |

## 🎯 Example User Journey

1. **Discover Skills** 🔍: Browse available skills in your areas of interest
2. **Start Learning** 📚: Begin practicing and logging hours
3. **Track Progress** 📊: Monitor your experience accumulation
4. **Earn Badges** 🏆: Claim achievements when requirements are met
5. **Get Verified** ✅: Have mentors verify your accomplishments
6. **Level Up** 🚀: Progress through skill levels
7. **Become Mentor** 🎓: Help others once you've mastered skills

## 🤝 Contributing

We welcome contributions! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙋‍♀️ Support

- 📧 Email: support@skillbadging.dev
- 💬 Discord: [Join our community](https://discord.gg/skillbadging)
- 🐛 Issues: [GitHub Issues](https://github.com/your-username/skill-badging-for-hobbyist/issues)

---

Built with ❤️ for the hobbyist community on Stacks blockchain 🟠
