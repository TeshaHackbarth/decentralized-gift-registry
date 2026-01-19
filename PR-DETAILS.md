## Summary
This PR introduces the `registry-creator` smart contract that enables users to create and manage universal gift registries on the Stacks blockchain for any occasion.

## Changes
- Implemented complete gift registry creation and management system
- Added item management with multi-store integration support
- Built gift claiming mechanism with quantity tracking
- Integrated group gifting capabilities
- Added thank-you note tracking functionality
- Implemented privacy controls for registry visibility
- Created read-only functions for registry and item queries

## Contract Features

### Registry Management
- Create registries with customizable titles, descriptions, and occasion types
- Configure public/private visibility settings
- Set optional event dates
- Close/deactivate registries after events
- Update registry details by owner

### Item Management
- Add items from any store with URLs, descriptions, and pricing
- Support multiple quantity requests per item
- Enable group gifting option per item
- Track claimed and purchased quantities independently
- Mark items as available/unavailable

### Gift Claiming & Tracking
- Claim gifts with specified quantities
- Prevent over-claiming with validation
- Mark claimed gifts as purchased
- Track claim history with timestamps
- Link claims to specific users

### Thank-You Notes
- Record thank-you notes to gift givers
- Track note sending status and timestamps
- Associate notes with specific recipients

## Data Structures
- **Registries**: Store owner, details, status, and event information
- **Registry Items**: Track item details, quantities, pricing, and availability
- **Gift Claims**: Record claim details, purchase status, and timestamps
- **Item Claims**: Link users to their specific claims
- **Thank-You Notes**: Manage gratitude tracking for gift givers
- **Cash Funds**: Support monetary contributions (structure defined)

## Error Handling
- Owner-only operations validation
- Registry existence checks
- Authorization verifications
- Status validations (active/closed)
- Quantity limit enforcement
- Item availability checks

## Technical Details
- 342 lines of clean Clarity code
- 7 public functions for state modification
- 8 read-only functions for data queries
- 6 data maps for comprehensive state management
- 3 nonce counters for ID generation
- 7 error constants for validation

## Testing Recommendations
- Test registry creation with various configurations
- Verify item addition and quantity tracking
- Test gift claiming with edge cases (over-claiming, closed registries)
- Validate authorization on protected operations
- Test thank-you note recording
- Verify read-only function responses

## Security Considerations
- Owner-only access controls implemented
- Registry closure prevents new claims
- Quantity validation prevents duplicate gifting
- Immutable claim records on blockchain
- Principal-based authorization throughout
