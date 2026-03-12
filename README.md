## Overview

City DAO is a decentralized autonomous organization (DAO) that functions as a digital municipality. Citizens can register, create proposals, vote on governance decisions, contribute to the treasury, and participate in municipal services management. The system provides a complete framework for digital civic engagement and democratic governance.

## Features

### Core Governance
- **Citizen Registration**: Open registration system for new citizens
- **Proposal Creation**: Citizens can create governance proposals with deposits
- **Democratic Voting**: One-citizen-one-vote system with reputation tracking  
- **Proposal Execution**: Automatic execution of passed proposals
- **Treasury Management**: Collective treasury funded by citizen contributions

### Municipal Functions
- **Municipal Services**: Create and manage city services with budgets
- **City Ordinances**: Enact and manage local laws/regulations
- **Reputation System**: Track citizen participation and voting history
- **Administrative Controls**: Owner functions for city management

### Smart Contract Architecture
- **330+ lines of clean Clarity code**
- **No cross-contract calls or trait dependencies**
- **Comprehensive error handling**
- **Gas-optimized operations**
- **Extensive read-only functions for data access**

## Contract Functions

### Public Functions

#### Citizen Management
- `register-citizen()` - Register as a new citizen
- `get-citizen-info(principal)` - View citizen details

#### Governance & Voting
- `create-proposal(title, description, type, amount, recipient, duration)` - Create new proposal
- `vote-on-proposal(proposal-id, vote)` - Cast vote on active proposal
- `execute-proposal(proposal-id)` - Execute passed proposal
- `get-proposal(proposal-id)` - View proposal details

#### Treasury Operations
- `contribute-to-treasury(amount)` - Contribute STX to city treasury
- `get-treasury-balance()` - Check treasury balance

#### Municipal Services
- `create-municipal-service(id, name, description, budget, manager)` - Create new service
- `get-municipal-service(service-id)` - View service details

#### City Administration  
- `enact-ordinance(id, title, content)` - Create new city ordinance (owner only)
- `update-voting-period(new-period)` - Modify voting duration (owner only)
- `update-city-name(new-name)` - Change city name (owner only)

### Read-Only Functions
- `get-city-stats()` - Complete city statistics
- `get-vote(proposal-id, voter)` - Check specific vote
- `get-ordinance(ordinance-id)` - View city ordinance
- `get-contract-owner()` - View contract owner

## Data Structures

### Citizens Map
```clarity
{
    is-active: bool,
    registration-height: uint,
    voting-power: uint,
    reputation: uint
}
```

### Proposals Map
```clarity
{
    proposer: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposal-type: (string-ascii 20),
    amount: uint,
    recipient: (optional principal),
    start-height: uint,
    end-height: uint,
    votes-for: uint,
    votes-against: uint,
    executed: bool,
    deposit: uint
}
```

## Getting Started

### Prerequisites
- [Clarinet CLI](https://github.com/hirosystems/clarinet) installed
- Node.js for testing (optional)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd city-dao
   ```

2. **Check contract syntax**
   ```bash
   clarinet check
   ```

3. **Run tests**
   ```bash
   npm install
   npm test
   ```

### Deployment

1. **Deploy to Devnet**
   ```bash
   clarinet deploy --devnet
   ```

2. **Deploy to Testnet**
   ```bash
   clarinet deploy --testnet
   ```

## Usage Examples

### Registering as a Citizen
```clarity
(contract-call? .city-dao register-citizen)
```

### Creating a Proposal
```clarity
(contract-call? .city-dao create-proposal 
  "Park Improvement" 
  "Allocate funds for new playground equipment" 
  "treasury" 
  u5000000 
  (some 'SP1HTBVD3JG9C05J7HBJTHGR0GGW7KX9X8ZT2K0VN) 
  u1440)
```

### Voting on a Proposal
```clarity
(contract-call? .city-dao vote-on-proposal u1 true)
```

### Contributing to Treasury
```clarity
(contract-call? .city-dao contribute-to-treasury u1000000)
```

## Configuration

### Default Settings
- **Voting Period**: 1440 blocks (~10 days)
- **Minimum Proposal Deposit**: 1,000,000 microSTX (1 STX)
- **Initial City Name**: "Digital City"
- **Initial Voting Power per Citizen**: 1

### Customizable Parameters
- City name
- Voting period duration
- Proposal deposit requirements
- Municipal service budgets

## Error Codes

- `u100` - ERR_UNAUTHORIZED: Insufficient permissions
- `u101` - ERR_NOT_FOUND: Resource not found
- `u102` - ERR_ALREADY_EXISTS: Duplicate entry
- `u103` - ERR_INSUFFICIENT_FUNDS: Not enough STX
- `u104` - ERR_VOTING_CLOSED: Voting period ended
- `u105` - ERR_ALREADY_VOTED: Duplicate vote attempt
- `u106` - ERR_INVALID_AMOUNT: Invalid amount specified
- `u107` - ERR_PROPOSAL_EXPIRED: Proposal past deadline
- `u108` - ERR_NOT_CITIZEN: User not registered
- `u109` - ERR_INVALID_DURATION: Invalid time period

## Security Considerations

- All functions include proper authorization checks
- Input validation on all user-provided data
- Deposit requirements prevent spam proposals
- Time-based voting windows ensure fair participation
- Treasury funds protected by governance process

## Development

### Project Structure
```
city-dao/
├── contracts/
│   └── city-dao.clar          # Main contract
├── tests/
│   └── city-dao.test.ts       # Test suite
├── settings/
│   ├── Devnet.toml           # Development config
│   ├── Testnet.toml          # Testnet config
│   └── Mainnet.toml          # Production config
├── Clarinet.toml             # Project configuration
├── package.json              # Dependencies
└── README.md                 # This file
```

### Testing
The contract includes comprehensive tests covering:
- Citizen registration and validation
- Proposal creation and voting
- Treasury operations
- Municipal service management
- Error conditions and edge cases

### Contributing
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request

## License

This project is open source and available under the [MIT License](LICENSE).

## Support

For questions, issues, or contributions:
- Create an issue in the GitHub repository
- Join the community discussions
- Review the Clarity documentation

---

**City DAO** - Building the future of digital governance on the blockchain.