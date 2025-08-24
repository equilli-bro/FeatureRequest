# FeatureRequest

A decentralized voting system smart contract built on the Stacks blockchain for software feature prioritization. This contract enables communities to submit, vote on, and prioritize feature requests in a transparent and democratic manner.

## 📋 Table of Contents

- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [Testing](#testing)
- [Contributing](#contributing)
- [License](#license)

## ✨ Features

- **Feature Submission**: Users can submit feature requests with titles and descriptions
- **Democratic Voting**: Community members can vote on feature requests
- **Vote Management**: Users can remove their votes if they change their mind
- **Status Tracking**: Contract owner can update feature status (open, closed, implemented)
- **Anti-Fraud Protection**: Prevents duplicate voting by the same user
- **Transparency**: All votes and feature requests are publicly viewable
- **Immutable Record**: Permanent record of all feature requests and voting history

## 🔧 Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Size**: ~162 lines of code

### Data Structures

- **Features Map**: Stores feature requests with metadata (title, description, votes, status, etc.)
- **User Votes Map**: Tracks which users have voted for which features
- **Next Feature ID**: Auto-incrementing counter for feature IDs

### Constants and Error Codes

- `ERR-OWNER-ONLY (100)`: Only contract owner can perform this action
- `ERR-NOT-FOUND (101)`: Feature or vote not found
- `ERR-ALREADY-VOTED (102)`: User has already voted for this feature
- `ERR-INVALID-FEATURE (103)`: Invalid feature request
- `ERR-FEATURE-CLOSED (104)`: Cannot vote on closed features

## 📦 Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Git](https://git-scm.com/)

### Setup

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd FeatureRequest
   ```

2. **Install dependencies**
   ```bash
   cd FeatureRequest_contract
   npm install
   ```

3. **Verify installation**
   ```bash
   clarinet check
   ```

## 🚀 Usage Examples

### Submitting a Feature Request

```clarity
;; Submit a new feature request
(contract-call? .FeatureRequest submit-feature 
  "Dark Mode Support" 
  "Add dark mode theme option to improve user experience in low-light environments")
```

### Voting for a Feature

```clarity
;; Vote for feature ID 1
(contract-call? .FeatureRequest vote-feature u1)
```

### Removing a Vote

```clarity
;; Remove vote from feature ID 1
(contract-call? .FeatureRequest remove-vote u1)
```

### Checking Feature Details

```clarity
;; Get feature details
(contract-call? .FeatureRequest get-feature u1)
```

### Updating Feature Status (Owner Only)

```clarity
;; Mark feature as implemented
(contract-call? .FeatureRequest update-feature-status u1 "implemented")
```

## 📚 Contract Functions

### Public Functions

#### `submit-feature`
```clarity
(submit-feature (title (string-ascii 100)) (description (string-ascii 500)))
```
- **Purpose**: Submit a new feature request
- **Parameters**: 
  - `title`: Feature title (max 100 characters)
  - `description`: Feature description (max 500 characters)
- **Returns**: `(ok feature-id)` on success
- **Access**: Anyone

#### `vote-feature`
```clarity
(vote-feature (feature-id uint))
```
- **Purpose**: Vote for an existing feature request
- **Parameters**: `feature-id` - ID of the feature to vote for
- **Returns**: `(ok true)` on success
- **Access**: Anyone (once per feature per user)
- **Restrictions**: Cannot vote on closed features or vote twice

#### `remove-vote`
```clarity
(remove-vote (feature-id uint))
```
- **Purpose**: Remove your vote from a feature request
- **Parameters**: `feature-id` - ID of the feature to remove vote from
- **Returns**: `(ok true)` on success
- **Access**: Users who have previously voted

#### `update-feature-status`
```clarity
(update-feature-status (feature-id uint) (new-status (string-ascii 20)))
```
- **Purpose**: Update the status of a feature request
- **Parameters**: 
  - `feature-id` - ID of the feature to update
  - `new-status` - New status ("open", "closed", "implemented")
- **Returns**: `(ok true)` on success
- **Access**: Contract owner only

### Read-Only Functions

#### `get-feature`
```clarity
(get-feature (feature-id uint))
```
- **Purpose**: Get complete feature details
- **Returns**: Feature data or `none` if not found

#### `has-user-voted`
```clarity
(has-user-voted (feature-id uint) (voter principal))
```
- **Purpose**: Check if a user has voted for a specific feature
- **Returns**: `true` if voted, `false` otherwise

#### `get-next-feature-id`
```clarity
(get-next-feature-id)
```
- **Purpose**: Get the next feature ID that will be assigned
- **Returns**: Next feature ID as `uint`

#### `get-contract-owner`
```clarity
(get-contract-owner)
```
- **Purpose**: Get the contract owner's principal
- **Returns**: Owner's principal address

#### `get-total-features`
```clarity
(get-total-features)
```
- **Purpose**: Get total number of features submitted
- **Returns**: Total count as `uint`

## 🚀 Deployment Guide

### Local Development

1. **Start Clarinet console**
   ```bash
   clarinet console
   ```

2. **Deploy contract**
   ```clarity
   ::deploy_contracts
   ```

3. **Test functions**
   ```clarity
   (contract-call? .FeatureRequest submit-feature "Test Feature" "This is a test")
   ```

### Testnet Deployment

1. **Configure testnet settings**
   Edit `settings/Testnet.toml` with your testnet configuration.

2. **Deploy to testnet**
   ```bash
   clarinet deployments apply -p testnet
   ```

### Mainnet Deployment

1. **Configure mainnet settings**
   Edit `settings/Mainnet.toml` with your mainnet configuration.

2. **Deploy to mainnet**
   ```bash
   clarinet deployments apply -p mainnet
   ```

## 🔒 Security Notes

### Security Features

- **Access Control**: Only contract owner can update feature status
- **Vote Integrity**: Prevents double voting through user-vote mapping
- **Input Validation**: Enforces string length limits for titles and descriptions
- **State Consistency**: Atomic operations ensure data consistency

### Security Considerations

- **Contract Immutability**: Once deployed, the contract logic cannot be changed
- **Owner Privileges**: The contract owner has special privileges to update feature status
- **Gas Costs**: Consider transaction costs when submitting features and voting
- **String Limits**: Titles limited to 100 characters, descriptions to 500 characters

### Best Practices

- Always verify feature IDs before voting
- Check feature status before attempting to vote
- Monitor gas costs for transactions
- Regularly check for contract updates and announcements

## 🧪 Testing

### Running Tests

```bash
# Run all tests
npm test

# Run tests with coverage
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Coverage

The contract includes comprehensive tests covering:
- Feature submission functionality
- Voting mechanisms
- Vote removal
- Access control
- Error handling
- Edge cases

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes
4. Add tests for new functionality
5. Run the test suite (`npm test`)
6. Commit your changes (`git commit -m 'Add amazing feature'`)
7. Push to the branch (`git push origin feature/amazing-feature`)
8. Open a Pull Request

### Development Guidelines

- Follow Clarity best practices
- Add tests for all new functions
- Update documentation for API changes
- Use clear, descriptive commit messages

## 📄 License

This project is licensed under the ISC License. See the LICENSE file for details.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://book.clarity-lang.org/)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)

---

Built with ❤️ for the Stacks ecosystem