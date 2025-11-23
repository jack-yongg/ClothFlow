# ClothFlow

A blockchain-based textile supply chain management system built on Stacks using Clarity smart contracts. ClothFlow enables transparent tracking of textile batches through the manufacturing and distribution process, promoting sustainable sourcing practices and supply chain accountability.

## Overview

ClothFlow mints non-fungible tokens (NFTs) representing individual textile batches, providing immutable on-chain records of material origins, manufacturing processes, certifications, and supply chain movements. Each batch token contains comprehensive metadata about the textile's journey from production to end consumer.

## Features

- **Batch Token Minting**: Create unique NFT tokens for textile batches with detailed metadata
- **Material Tracking**: Record material type, quantity, origin, and certification details
- **Sustainability Scoring**: Track and verify sustainability metrics (0-100 scale)
- **Organic Certification**: Boolean flag for organic material verification
- **Manufacturing Records**: Store production dates, facility IDs, process steps, and quality checks
- **Supply Chain Transparency**: Complete transfer history with timestamps and location data
- **Ownership Management**: Secure transfer of batch ownership between supply chain participants
- **Read-Only Verification**: Public functions to verify batch authenticity and credentials

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity (Version 3)
- **Token Standard**: Non-Fungible Token (NFT)
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Data Structure

Each textile batch contains:
- Material type (up to 50 characters)
- Quantity (unsigned integer)
- Origin location (up to 100 characters)
- Manufacturer principal address
- Certification details (up to 50 characters)
- Timestamp (block height)
- Sustainability score (0-100)
- Organic certification status (boolean)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks CLI](https://docs.stacks.co/docs/write-smart-contracts/cli-wallet-quickstart) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ClothFlow
```

2. Navigate to the contract directory:
```bash
cd ClothFlow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Minting a New Textile Batch

```clarity
(contract-call? .ClothFlow mint-batch
    "Organic Cotton"     ;; material-type
    u5000               ;; quantity (in units)
    "Tamil Nadu, India" ;; origin
    "GOTS-2024"        ;; certification
    u95                ;; sustainability-score (0-100)
    true               ;; is-organic
)
```

### Adding Manufacturing Records

```clarity
(contract-call? .ClothFlow add-manufacturing-record
    u1                          ;; batch-id
    u1700000000                ;; production-date (unix timestamp)
    "FACILITY-TN-001"          ;; facility-id
    "Ginning, Spinning, Weaving" ;; process-steps
    true                        ;; quality-check
)
```

### Transferring Batch Ownership

```clarity
(contract-call? .ClothFlow transfer-batch
    u1                                    ;; batch-id
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 ;; recipient
    "Warehouse - Mumbai"                  ;; location
)
```

### Querying Batch Information

```clarity
;; Get complete batch information
(contract-call? .ClothFlow get-batch-info u1)

;; Get current owner
(contract-call? .ClothFlow get-batch-owner u1)

;; Get manufacturing record
(contract-call? .ClothFlow get-manufacturing-record u1)

;; Check if batch is organic
(contract-call? .ClothFlow is-batch-organic u1)

;; Get sustainability score
(contract-call? .ClothFlow get-sustainability-score u1)

;; Get transfer count
(contract-call? .ClothFlow get-transfer-count u1)

;; Get specific transfer record
(contract-call? .ClothFlow get-transfer-record u1 u0)
```

## Contract Functions

### Public Functions

#### `mint-batch`
Creates a new textile batch token with specified attributes.

**Parameters:**
- `material-type` (string-ascii 50): Type of textile material
- `quantity` (uint): Quantity in units
- `origin` (string-ascii 100): Geographic origin
- `certification` (string-ascii 50): Certification identifier
- `sustainability-score` (uint): Score from 0-100
- `is-organic` (bool): Organic certification status

**Returns:** `(response uint uint)` - New batch ID on success

**Access:** Any principal can mint a new batch

#### `add-manufacturing-record`
Adds manufacturing details to an existing batch.

**Parameters:**
- `batch-id` (uint): Target batch identifier
- `production-date` (uint): Production timestamp
- `facility-id` (string-ascii 50): Manufacturing facility identifier
- `process-steps` (string-ascii 200): Description of manufacturing processes
- `quality-check` (bool): Quality verification status

**Returns:** `(response bool uint)`

**Access:** Batch owner only

#### `transfer-batch`
Transfers batch ownership and records the transfer in supply chain history.

**Parameters:**
- `batch-id` (uint): Batch to transfer
- `recipient` (principal): New owner address
- `location` (string-ascii 100): Transfer location

**Returns:** `(response bool uint)`

**Access:** Current batch owner only

#### `update-sustainability-score`
Updates the sustainability score for a batch (verification authority only).

**Parameters:**
- `batch-id` (uint): Target batch
- `new-score` (uint): Updated score (0-100)

**Returns:** `(response bool uint)`

**Access:** Contract owner only

### Read-Only Functions

#### `get-batch-info`
Returns complete batch information including material type, quantity, origin, manufacturer, certification, timestamp, sustainability score, and organic status.

#### `get-batch-owner`
Returns the current owner principal of a batch.

#### `get-manufacturing-record`
Returns manufacturing details for a batch including production date, facility ID, process steps, and quality check status.

#### `get-transfer-record`
Returns details of a specific transfer including sender, recipient, timestamp, and location.

#### `get-transfer-count`
Returns the total number of transfers for a batch.

#### `get-last-batch-id`
Returns the most recently minted batch ID.

#### `get-owner`
Returns the NFT owner from the token registry.

#### `is-batch-organic`
Returns the organic certification status of a batch.

#### `get-sustainability-score`
Returns the sustainability score for a batch.

## Deployment Guide

### Local Development (Devnet)

1. Start the local development environment:
```bash
clarinet integrate
```

2. Deploy contracts in the Clarinet console:
```clarity
::deploy_contracts
```

### Testnet Deployment

1. Configure your testnet settings in `ClothFlow_contract/settings/Testnet.toml`

2. Generate a deployment plan:
```bash
clarinet deployment generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployment apply --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `ClothFlow_contract/settings/Mainnet.toml`

2. Generate mainnet deployment plan:
```bash
clarinet deployment generate --mainnet
```

3. Thoroughly test all functions on testnet before mainnet deployment

4. Deploy to mainnet:
```bash
clarinet deployment apply --mainnet
```

**Important**: Ensure you have sufficient STX tokens for deployment fees and thoroughly audit the contract before mainnet deployment.

## Error Codes

- `u100` - `err-owner-only`: Operation restricted to contract owner
- `u101` - `err-not-found`: Batch ID does not exist
- `u102` - `err-unauthorized`: Caller lacks permission for this operation
- `u103` - `err-already-exists`: Resource already exists
- `u104` - `err-invalid-quantity`: Quantity must be greater than zero
- `u105` - Invalid sustainability score (must be 0-100)

## Security Considerations

### Access Control
- **Batch Minting**: Open to any principal - consider implementing manufacturer whitelist for production use
- **Manufacturing Records**: Restricted to batch owner
- **Batch Transfers**: Restricted to current owner
- **Sustainability Score Updates**: Restricted to contract owner

### Best Practices
1. **Verify Batch Ownership**: Always verify ownership before attempting transfers
2. **Validate Input Data**: Contract validates quantity and sustainability scores, but external validation of string data is recommended
3. **Immutable Records**: Once created, batch metadata cannot be modified (except sustainability scores by contract owner)
4. **Transfer History**: All transfers are permanently recorded on-chain
5. **Contract Owner Privileges**: The contract owner has authority to update sustainability scores - ensure this key is properly secured

### Audit Recommendations
- Conduct thorough security audit before mainnet deployment
- Test all functions with edge cases
- Verify NFT transfer mechanics
- Review access control for all public functions
- Consider implementing time-locks or multi-sig for contract owner operations

## Use Cases

- **Fashion Brands**: Verify sustainable sourcing claims
- **Manufacturers**: Track production batches through facilities
- **Distributors**: Maintain chain of custody documentation
- **Retailers**: Provide customers with transparent product histories
- **Certification Bodies**: Issue and verify sustainability certifications
- **Consumers**: Verify authenticity and sustainability of textile products

## Contributing

Contributions are welcome. Please ensure all smart contract changes include:
- Comprehensive test coverage
- Updated documentation
- Security considerations
- Gas optimization analysis

## License

Please refer to the LICENSE file in the repository for licensing information.

## Support

For questions, issues, or feature requests, please open an issue in the repository or contact the development team.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language, enabling Bitcoin-secured smart contracts for supply chain transparency.
