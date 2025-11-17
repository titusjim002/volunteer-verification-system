
A blockchain-based platform for NGOs to verify volunteer contributions and reward them with achievement badges and tokens for their service.

## Overview

This system allows NGOs to register volunteers, track their service hours, verify completed activities, and award recognition tokens and badges. Volunteers build verifiable service records on-chain, creating transparent proof of their community contributions.

## Core Features

### Volunteer Management
- Register volunteers with profile information
- Track cumulative service hours
- Monitor active/inactive status
- Store verified activity records

### Badge System
- Multiple badge tiers (Bronze, Silver, Gold, Platinum, Diamond)
- Automatic badge upgrades based on hours served
- Permanent on-chain badge records
- Unique badge identifiers

### Token Rewards
- Service tokens awarded per verified hour
- Configurable reward rates per NGO
- Token balance tracking per volunteer
- Withdrawal and transfer capabilities

### Activity Verification
- NGOs submit volunteer activities for verification
- Track activity status (pending, verified, rejected)
- Record hours, activity type, and descriptions
- Verification timestamps

### NGO Operations
- NGO registration and management
- Custom reward rate settings
- Activity submission and verification
- Volunteer statistics access

## Smart Contract Functions

### Administrative
- `initialize` - Set up contract owner and parameters
- `register-ngo` - Register new NGO organizations
- `update-reward-rate` - Modify token rewards per hour

### Volunteer Operations
- `register-volunteer` - Create volunteer profile
- `update-volunteer-status` - Enable/disable volunteer accounts
- `withdraw-tokens` - Transfer earned tokens

### Activity Management
- `submit-activity` - NGOs submit volunteer activities
- `verify-activity` - Confirm and process activities
- `reject-activity` - Decline submitted activities

### Query Functions
- `get-volunteer` - Retrieve volunteer details
- `get-ngo` - Fetch NGO information
- `get-activity` - View activity records
- `get-volunteer-badges` - List earned badges
- `get-token-balance` - Check token balance

## Data Structures

### Volunteer Record
- Principal address
- Name
- Total hours served
- Badge level
- Active status
- Registration timestamp

### NGO Record
- Principal address
- Organization name
- Reward rate per hour
- Total activities submitted
- Active status

### Activity Record
- Unique activity ID
- Volunteer principal
- NGO principal
- Hours contributed
- Activity type
- Description
- Status (pending/verified/rejected)
- Submission and verification timestamps

### Badge Record
- Badge tier
- Hours requirement
- Issue timestamp

## Badge Tiers

| Tier | Hours Required |
|------|----------------|
| Bronze | 10 hours |
| Silver | 50 hours |
| Gold | 100 hours |
| Platinum | 250 hours |
| Diamond | 500 hours |

## Security Features

- Owner-only administrative functions
- NGO-only activity submission
- Volunteer identity verification
- Status checks before operations
- Duplicate registration prevention

## Usage Example

1. Owner initializes contract
2. NGOs register with `register-ngo`
3. Volunteers register with `register-volunteer`
4. NGOs submit activities with `submit-activity`
5. NGOs verify activities with `verify-activity`
6. System automatically awards tokens and upgrades badges
7. Volunteers check balances and withdraw tokens

## Development

Built with Clarity smart contract language for Stacks blockchain.

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity syntax

### Testing
```bash
clarinet check
```

## License

MIT License
