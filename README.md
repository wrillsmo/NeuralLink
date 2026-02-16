# NeuralLink

A decentralized protocol for managing synthetic assets representing the brain-computer interface and neurotechnology sector on the Stacks blockchain.

## Overview

NeuralLink is a comprehensive smart contract system built in Clarity that enables the creation and management of synthetic primitives for the neurotechnology sector. The protocol combines tokenization, staking mechanisms, data recording capabilities, and decentralized governance to create a robust ecosystem for neurotech-related digital assets.

## Features

### Token Management
- Native fungible token (NLINK) with 6 decimal places
- Initial supply of 1 billion tokens
- Standard transfer functionality with memo support
- Balance and supply tracking

### Staking System
- Stake NLINK tokens to participate in governance and earn rewards
- Minimum stake requirement: 1 token (1,000,000 micro-units)
- Automatic reward calculation based on staking duration
- 5% APY reward mechanism
- Flexible unstaking with reward accumulation

### Neural Data Recording
- Register authorized neural interface devices
- Record cryptographic hashes of neural data on-chain
- Device ownership verification
- Data verification by contract owner
- Immutable timestamp-based record keeping

### Decentralized Governance
- Proposal creation by token stakers
- Vote weight proportional to staked tokens
- 10-day voting period per proposal
- Vote tracking and proposal execution framework
- Protection against double voting

### Security Features
- Contract pause mechanism for emergency situations
- Owner-only administrative functions
- Authorization checks for device operations
- Balance verification before transfers

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Language**: Clarity
- **Version**: 1.0.0

### Token Details
- **Name**: NeuralLink Token
- **Symbol**: NLINK
- **Decimals**: 6
- **Total Supply**: 1,000,000,000 NLINK (1,000,000,000,000,000 micro-units)
- **Type**: SIP-010 Fungible Token

### Economic Parameters
- **Protocol Fee**: 0.25% (25 basis points)
- **Minimum Stake**: 1 NLINK (1,000,000 micro-units)
- **Reward Rate**: ~5% APY
- **Voting Period**: 1,440 blocks (~10 days)

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) (latest version)
- Node.js (v16 or higher)
- Git

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd NeuralLink
```

2. Navigate to the contract directory:
```bash
cd NeuralLink_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize the Contract

```clarity
(contract-call? .NeuralLink initialize)
```

### Transfer Tokens

```clarity
(contract-call? .NeuralLink transfer
  u1000000 ;; 1 NLINK
  tx-sender
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
  none)
```

### Stake Tokens

```clarity
(contract-call? .NeuralLink stake u10000000) ;; Stake 10 NLINK
```

### Unstake Tokens

```clarity
(contract-call? .NeuralLink unstake u5000000) ;; Unstake 5 NLINK
```

### Claim Staking Rewards

```clarity
(contract-call? .NeuralLink claim-rewards)
```

### Register a Neural Device

```clarity
(contract-call? .NeuralLink register-device "device-001")
```

### Record Neural Data

```clarity
(contract-call? .NeuralLink record-data
  "device-001"
  0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Create a Governance Proposal

```clarity
(contract-call? .NeuralLink create-proposal
  u"Increase staking rewards to 7% APY")
```

### Vote on a Proposal

```clarity
(contract-call? .NeuralLink vote u1 true) ;; Vote 'yes' on proposal #1
```

### Query Functions

```clarity
;; Check token balance
(contract-call? .NeuralLink get-balance tx-sender)

;; Get stake information
(contract-call? .NeuralLink get-stake tx-sender)

;; Get total staked amount
(contract-call? .NeuralLink get-total-staked)

;; Get device information
(contract-call? .NeuralLink get-device-info "device-001")

;; Get proposal details
(contract-call? .NeuralLink get-proposal u1)

;; Check if contract is paused
(contract-call? .NeuralLink is-paused)
```

## Contract Functions Documentation

### Public Functions

#### Token Operations

**initialize()**
- Initializes the contract and mints initial token supply
- Only callable by contract owner
- Mints 1 billion NLINK tokens to the owner
- Returns: `(ok true)` on success

**transfer(amount, sender, recipient, memo)**
- Transfers tokens between accounts
- Parameters:
  - `amount`: Number of tokens to transfer (uint)
  - `sender`: Source principal
  - `recipient`: Destination principal
  - `memo`: Optional transaction memo (buff 34)
- Requires sender authorization
- Contract must not be paused
- Returns: `(ok true)` on success

#### Staking Operations

**stake(amount)**
- Stake tokens to earn rewards and participate in governance
- Parameters:
  - `amount`: Number of tokens to stake (minimum 1 NLINK)
- Transfers tokens to contract custody
- Updates user stake record and total staked amount
- Returns: `(ok amount)` on success

**unstake(amount)**
- Unstake tokens and calculate accrued rewards
- Parameters:
  - `amount`: Number of tokens to unstake
- Calculates rewards based on staking duration
- Returns tokens to user wallet
- Returns: `(ok amount)` on success

**claim-rewards()**
- Claim accumulated staking rewards
- Transfers rewards from reward pool to user
- Resets user's reward counter
- Returns: `(ok total-rewards)` on success

#### Device and Data Management

**register-device(device-id)**
- Register a neural interface device
- Parameters:
  - `device-id`: Unique device identifier (string-ascii 64)
- Associates device with caller's principal
- Returns: `(ok true)` on success

**record-data(device-id, data-hash)**
- Record neural data hash on-chain
- Parameters:
  - `device-id`: Registered device identifier
  - `data-hash`: Cryptographic hash of data (buff 32)
- Requires device ownership
- Creates timestamped, immutable record
- Returns: `(ok true)` on success

**verify-data(user, timestamp)**
- Verify a data record (owner only)
- Parameters:
  - `user`: Principal who recorded the data
  - `timestamp`: Block height when data was recorded
- Marks record as verified
- Returns: `(ok true)` on success

#### Governance Functions

**create-proposal(description)**
- Create a governance proposal
- Parameters:
  - `description`: Proposal description (string-utf8 256)
- Requires active stake
- Sets 10-day voting period
- Returns: `(ok proposal-id)` on success

**vote(proposal-id, vote-for)**
- Vote on a governance proposal
- Parameters:
  - `proposal-id`: ID of the proposal
  - `vote-for`: true for yes, false for no
- Vote weight equals staked token amount
- Cannot vote twice on same proposal
- Returns: `(ok true)` on success

#### Administrative Functions

**fund-rewards(amount)**
- Add tokens to the reward pool (owner only)
- Parameters:
  - `amount`: Number of tokens to add
- Returns: `(ok true)` on success

**toggle-pause()**
- Pause or unpause the contract (owner only)
- Emergency stop mechanism
- Returns: `(ok paused-state)` on success

### Read-Only Functions

**get-balance(account)** - Get token balance for an account

**get-total-supply()** - Get total token supply

**get-stake(user)** - Get staking information for a user

**get-total-staked()** - Get total amount of staked tokens

**get-device-info(device-id)** - Get device registration details

**get-data-record(user, timestamp)** - Get neural data record

**get-proposal(proposal-id)** - Get proposal details

**get-vote(proposal-id, voter)** - Get vote information

**get-reward-pool()** - Get reward pool balance

**is-paused()** - Check if contract is paused

**get-name()** - Get token name ("NeuralLink Token")

**get-symbol()** - Get token symbol ("NLINK")

**get-decimals()** - Get token decimals (6)

## Deployment Guide

### Local Development Deployment

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy the contract:
```clarity
(contract-call? .NeuralLink initialize)
```

### Testnet Deployment

1. Configure your deployment settings in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p <deployment-plan>
```

3. Initialize the contract after deployment

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update network configuration:
```bash
clarinet deployments generate --mainnet
```

3. Deploy to mainnet:
```bash
clarinet deployments apply -p <deployment-plan> --mainnet
```

4. Initialize contract and fund reward pool

### Post-Deployment Steps

1. **Initialize Contract**: Call `initialize()` to mint initial supply
2. **Fund Reward Pool**: Transfer tokens to reward pool using `fund-rewards()`
3. **Verify Deployment**: Check token supply and contract state
4. **Configure Monitoring**: Set up event monitoring for critical functions
5. **Document Contract Address**: Record deployment address for frontend integration

## Security Notes

### Access Control
- **Contract Owner**: Has exclusive rights to initialize, verify data, fund rewards, and pause contract
- **Device Owners**: Can only record data from their registered devices
- **Stakers**: Can create proposals and vote with weight proportional to stake
- **Transfer Authorization**: Senders must match `tx-sender` for transfers

### Security Considerations

1. **Reward Pool Management**
   - Ensure sufficient funds in reward pool before users claim rewards
   - Monitor reward pool balance regularly
   - Only contract owner can fund the reward pool

2. **Staking Mechanism**
   - Minimum stake enforced to prevent spam
   - Rewards calculated based on block time
   - Staked tokens held in contract custody

3. **Data Integrity**
   - Neural data stored as cryptographic hashes only
   - Timestamps are immutable (based on block height)
   - Device ownership verified before data recording

4. **Governance Security**
   - Proposals require active stake to prevent spam
   - Vote weight proportional to stake prevents Sybil attacks
   - No double voting allowed
   - Time-limited voting periods

5. **Emergency Controls**
   - Contract pause mechanism stops transfers and staking
   - Owner-only pause function for emergency situations
   - Read-only functions remain accessible when paused

### Best Practices

- **Regular Audits**: Conduct periodic security audits
- **Monitoring**: Implement real-time monitoring for unusual activity
- **Reward Pool**: Maintain adequate reward pool balance
- **Device Management**: Regularly audit authorized devices
- **Proposal Review**: Review governance proposals before voting
- **Upgrade Planning**: Plan for potential contract upgrades

### Known Limitations

1. **Reward Calculation**: Simple APY calculation based on blocks staked
2. **Proposal Execution**: Manual execution framework (not automated)
3. **Device Deactivation**: No built-in device deactivation mechanism
4. **Token Burns**: No token burning mechanism implemented
5. **Slashing**: No stake slashing for malicious behavior

### Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Insufficient token balance
- `u102`: Invalid amount (zero or negative)
- `u103`: Not authorized to perform action
- `u104`: Already registered (device or vote)
- `u105`: Not registered (user, device, or record)
- `u106`: Invalid stake (below minimum)
- `u107`: No rewards available to claim

## Contributing

Contributions are welcome! Please ensure all tests pass before submitting pull requests.

## License

This project is licensed under the terms specified in the LICENSE file.

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

**Disclaimer**: This smart contract handles digital assets. Users should conduct their own security audits and due diligence before using this contract in production environments.
