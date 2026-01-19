# Decentralized Gift Registry

A universal gift registry platform built on the Stacks blockchain for all occasions. This system enables seamless gift coordination through multi-store integration, group gifting capabilities, cash funds, and comprehensive thank-you tracking.

## Overview

The Decentralized Gift Registry revolutionizes how people create and manage gift registries by providing a blockchain-based solution that aggregates items from multiple stores, enables transparent gift claiming, and facilitates group contributions. Whether it's a wedding, baby shower, birthday, or any special occasion, this platform ensures a smooth gift-giving experience for both registry creators and gift givers.

## Features

### Core Functionality
- **Universal Registry Creation**: Create gift registries for any occasion with customizable settings
- **Multi-Store Integration**: Aggregate desired items from various retailers in one unified registry
- **Gift Claiming System**: Transparent tracking of which gifts have been claimed or purchased
- **Group Gifting**: Enable multiple people to contribute toward higher-value items
- **Cash Fund Management**: Accept monetary contributions for specific purposes
- **Privacy Controls**: Manage registry visibility and sharing permissions
- **Thank-You Tracking**: Keep track of thank-you notes sent to gift givers

### Technical Features
- Immutable registry records on the blockchain
- Secure gift claim management
- Transparent purchase tracking
- Owner-controlled registry updates
- Public registry discovery

## Smart Contract: registry-creator

The `registry-creator` contract manages the entire lifecycle of gift registries on the blockchain.

### Key Capabilities
1. **Registry Management**
   - Create new registries with occasion type and description
   - Update registry details and status
   - Control registry visibility (public/private)
   - Close registries after events

2. **Item Management**
   - Add items from any store with details and pricing
   - Mark items as claimed or purchased
   - Support group gifting with contribution tracking
   - Link to external product pages

3. **Gift Tracking**
   - Record gift claims by specific users
   - Track purchase confirmations
   - Monitor group contribution progress
   - Maintain gift history

4. **Thank-You Management**
   - Track thank-you notes sent to givers
   - Monitor acknowledgment completion
   - Maintain gratitude records

## Use Cases

### Wedding Registry
Couples can create comprehensive wedding registries that combine items from department stores, specialty retailers, and cash funds for honeymoon or home down payment.

### Baby Shower
Expectant parents can list essential baby items from multiple stores, allowing friends and family to claim specific items or contribute to larger purchases like cribs or strollers.

### Birthday Celebrations
Individuals can create wish lists for milestone birthdays, enabling group gifting for expensive items and providing clear guidance to gift givers.

### Housewarming
New homeowners can register for furniture, appliances, and home essentials from various retailers, with options for group contributions on big-ticket items.

## Benefits

### For Registry Creators
- Single platform for all gift needs
- Freedom to add items from any store
- Transparent gift tracking
- No duplicate gifts
- Easy thank-you management
- Permanent registry records

### For Gift Givers
- Clear view of what's needed and claimed
- Ability to contribute to group gifts
- Confidence in gift selection
- Optional cash contributions
- Transparent purchase tracking

### For Everyone
- Blockchain-verified transactions
- No central authority control
- Privacy and security
- Permanent records
- Fair and transparent system

## Getting Started

### Prerequisites
- Stacks wallet
- STX tokens for transaction fees
- Clarinet for development and testing

### Installation
```bash
# Clone the repository
git clone https://github.com/TeshaHackbarth/decentralized-gift-registry.git

# Navigate to project directory
cd decentralized-gift-registry

# Install dependencies
npm install

# Run tests
npm test
```

### Usage
```clarity
;; Create a new registry
(contract-call? .registry-creator create-registry 
  "Wedding Registry" 
  "Jane & John's Wedding - June 2026" 
  true)

;; Add an item to registry
(contract-call? .registry-creator add-item 
  u1 
  "Kitchen Aid Mixer" 
  "Professional stand mixer" 
  u35000 
  "https://store.com/mixer")

;; Claim a gift
(contract-call? .registry-creator claim-gift u1 u1)
```

## Architecture

The system is built on Clarity smart contracts deployed on the Stacks blockchain, ensuring:
- **Immutability**: Registry records cannot be tampered with
- **Transparency**: All claims and purchases are publicly verifiable
- **Decentralization**: No single point of failure or control
- **Security**: Cryptographic verification of all transactions

## Development

### Contract Testing
```bash
clarinet check
clarinet test
```

### Local Development
```bash
clarinet console
```

## Contributing

Contributions are welcome! Please feel free to submit pull requests or open issues for bugs and feature requests.

## License

MIT License - see LICENSE file for details

## Support

For questions or support, please open an issue on GitHub or contact the development team.

---

Built with ❤️ on Stacks blockchain
