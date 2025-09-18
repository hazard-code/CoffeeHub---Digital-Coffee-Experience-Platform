# CoffeeHub - Digital Coffee Experience Platform

A blockchain-based platform built on Stacks that connects coffee enthusiasts through bean discovery, brewing technique sharing, and community-driven reviews, rewarding coffee exploration with tokenized incentives.

## Overview

CoffeeHub transforms coffee appreciation into a collaborative digital ecosystem where:
- **Coffee enthusiasts discover new beans** through a comprehensive registry
- **Brewing sessions are logged** with detailed technical parameters
- **Community reviews** help identify exceptional coffees
- **Expertise develops** through tracked brewing experience and skill progression
- **Coffee culture thrives** through shared knowledge and recognition

## Key Features

### Coffee Enthusiast Profiles
- Customizable usernames and preferred brewing methods
- Skill level progression (1-5) based on brewing experience
- Track reviews written, brewing sessions logged, and expertise development
- Support for major brewing methods: Espresso, Pour-over, French Press, Cold Brew

### Coffee Bean Registry
- Comprehensive database of coffee beans from global origins
- Roast level classifications: Light, Medium, Dark
- Detailed flavor note descriptions (up to 64 characters)
- Community-driven average ratings based on reviews
- Origin country tracking for geographic exploration

### Brewing Log System
- Technical brewing parameter tracking:
  - Grind size specifications (coarse, medium, fine)
  - Water temperature monitoring (70-100°C)
  - Brew time precision (seconds)
  - Personal taste ratings (1-10 scale)
- Session history for technique refinement
- Progression tracking through logged experiences

### Community Review System
- 10-point rating system for comprehensive evaluation
- Detailed review text (up to 128 characters)
- Brewing method context for review relevance
- Anti-spam protection (one review per coffee per user)
- Dynamic average rating calculation

### Achievement Milestones
- **reviewer-10**: Community Contributor (10+ reviews written)
- **brewer-25**: Brewing Expert (25+ brewing sessions logged)
- Milestone rewards: 6 CBT tokens per achievement

## CoffeeHub Bean Token (CBT)

### Token Economics
- **Symbol**: CBT
- **Decimals**: 6
- **Max Supply**: 30,000 CBT
- **Distribution**: Merit-based rewards for community participation

### Reward Structure
- **Coffee Review**: 2 CBT tokens
- **Brewing Session**: 1 CBT token
- **Milestone Achievement**: 6 CBT tokens

## Technical Architecture

### Smart Contract Functions

#### Public Functions
- `add-coffee-bean`: Submit new coffee beans to the community registry
- `write-review`: Share detailed coffee evaluations with ratings and notes
- `log-brew`: Record brewing sessions with technical parameters
- `claim-milestone`: Unlock achievement rewards for community contributions
- `update-username`: Personalize profile identity

#### Read-Only Functions
- `get-coffee-profile`: Retrieve enthusiast statistics and preferences
- `get-coffee-bean`: Access bean details and community ratings
- `get-review`: Read individual coffee reviews
- `get-brewing-log`: View brewing session records
- `get-milestone`: Check achievement status

### Data Structures

#### Coffee Enthusiast Profile
```clarity
{
  username: (string-ascii 24),
  brew-method: (string-ascii 12),
  reviews-count: uint,
  brews-logged: uint,
  enthusiast-level: uint,
  join-date: uint
}
```

#### Coffee Bean Entry
```clarity
{
  bean-name: (string-ascii 48),
  origin-country: (string-ascii 24),
  roast-level: (string-ascii 8),
  flavor-notes: (string-ascii 64),
  submitter: principal,
  average-rating: uint,
  review-count: uint
}
```

#### Brewing Log Entry
```clarity
{
  brewer: principal,
  coffee-id: uint,
  grind-size: (string-ascii 8),
  water-temp: uint,
  brew-time: uint,
  taste-rating: uint,
  brew-date: uint
}
```

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) development environment
- Stacks wallet for blockchain interactions
- Basic understanding of coffee brewing terminology

### Installation
```bash
# Clone the repository
git clone https://github.com/your-org/coffeehub-platform
cd coffeehub-platform

# Install dependencies
clarinet install

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

### Usage Examples

#### Submit a New Coffee Bean
```clarity
(contract-call? .coffeehub add-coffee-bean 
  "Ethiopian Yirgacheffe" 
  "Ethiopia" 
  "light" 
  "Floral, citrus, tea-like, bright acidity, clean finish")
```

#### Write a Coffee Review
```clarity
(contract-call? .coffeehub write-review
  u1
  u9
  "Exceptional brightness and complexity. Perfect for pour-over brewing."
  "pour-over")
```

#### Log a Brewing Session
```clarity
(contract-call? .coffeehub log-brew
  u1
  "medium"
  u93
  u240
  u8)
```

#### Claim an Achievement
```clarity
(contract-call? .coffeehub claim-milestone "reviewer-10")
```

## Platform Features

### Coffee Discovery
- Explore coffee beans from diverse global origins
- Filter by roast level preferences and flavor profiles
- Community-validated quality through average ratings
- Detailed flavor note descriptions for informed selection

### Brewing Excellence
- Technical parameter tracking for brewing consistency
- Temperature and timing optimization guidance
- Grind size experimentation documentation
- Personal taste preference development

### Community Engagement
- Share coffee discoveries with detailed reviews
- Learn from other enthusiasts' brewing experiences
- Build reputation through consistent participation
- Achieve recognition through milestone accomplishments

### Skill Development
- Progressive enthusiast level advancement
- Quantified improvement through brewing session logs
- Community feedback through review interactions
- Achievement-based progression milestones

## Security Features

- **Input validation** on all user-provided data
- **Duplicate prevention** for reviews per coffee per user
- **Parameter bounds checking** for technical brewing data
- **Supply cap protection** for token minting
- **Authorization verification** for profile updates

## Use Cases

### For Coffee Enthusiasts
- Discover new coffee beans based on community recommendations
- Track brewing experiments and technique refinement
- Share coffee experiences and build community reputation
- Earn rewards for contributing to the coffee knowledge base

### For Coffee Professionals
- Showcase expertise through detailed reviews and brewing logs
- Build professional reputation in the coffee community
- Access comprehensive database of coffee varieties and origins
- Connect with like-minded coffee professionals

### For Coffee Shops and Roasters
- Submit coffee offerings to reach engaged community
- Gather feedback on roasting profiles and bean selections
- Build brand recognition through quality coffee submissions
- Access market insights from community preferences

## Future Enhancements

- **Coffee Shop Integration**: Physical location discovery and check-ins
- **Brewing Recipe Sharing**: Detailed brewing guides with step-by-step instructions
- **Coffee Bean Marketplace**: Token-based trading of specialty coffees
- **Cupping Session Coordination**: Group tasting events and scorecards
- **Mobile App Integration**: Field-friendly brewing logging and discovery

## Contributing

We welcome contributions from the coffee community! Please see our contributing guidelines for details on submitting improvements, reporting issues, or suggesting new features.

Areas for contribution:
- **Smart Contract Enhancements**: Additional features and optimizations
- **Frontend Development**: User interface and experience improvements
- **Coffee Content**: Bean submissions and detailed reviews
- **Community Moderation**: Quality assurance and platform culture development

## Technical Considerations

### Gas Optimization
- Efficient storage patterns minimize transaction costs
- Simplified calculation methods reduce computational overhead
- Batch operations where applicable for cost-effective interactions

### Data Validation
- Temperature bounds (70-100°C) ensure realistic brewing parameters
- Rating scales (1-10) provide consistent evaluation metrics
- String length limits prevent excessive data storage costs
- Required field validation ensures data completeness

### Scalability
- Modular data structures support platform growth
- Efficient mapping patterns for quick data retrieval
- Extensible architecture for additional brewing methods and features

## Community Guidelines

### Quality Standards
- Accurate coffee bean information with verified origins
- Honest reviews based on actual brewing experiences
- Constructive feedback that helps community members
- Respectful interactions that foster learning

### Platform Etiquette
- One review per coffee to prevent spam
- Detailed brewing parameters for educational value
- Descriptive flavor notes that assist others
- Recognition of diverse taste preferences and brewing styles

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Community

- **Discord**: Join coffee enthusiasts for real-time discussions
- **Twitter**: Follow @CoffeeHubDAO for platform updates
- **Blog**: Read about coffee discoveries and brewing innovations

---

*CoffeeHub: Where every cup tells a story, and every story earns its reward.*
