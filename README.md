# DistrictDAO

A decentralized regional administration smart contract for spatial planning determinations and metropolitan development authorizations on the Stacks blockchain. DistrictDAO enables transparent, community-driven land-use decision-making through structured public consultation phases and democratic voting mechanisms.

## Overview

DistrictDAO provides a comprehensive governance framework for managing land-use proposals, urban planning decisions, and development authorizations. The contract implements a multi-phase approval process that ensures transparency, public participation, and democratic decision-making for regional development initiatives.

## Features

### Governance & Administration
- Multi-level administrator system with configurable approval permissions
- Role-based access control for administrative functions
- Contract owner controls for system parameter configuration
- Transparent administrator registration and management

### Proposal Management
- Create land-use and development proposals with detailed descriptions
- Track proposal lifecycle through multiple status phases
- Unique proposal identification system with auto-incrementing IDs
- Location-based proposal organization

### Public Consultation
- Structured public consultation periods before voting
- Community comment submission for registered voters
- Time-bound consultation phases with block-height tracking
- Transparent feedback collection mechanism

### Democratic Voting System
- Weighted voting mechanism for registered participants
- Configurable voting periods and quorum requirements
- Vote tracking to prevent double-voting
- Support for both approval and rejection votes
- Automatic vote tallying and proposal finalization

### Land Zone Registry
- Register and manage land-use zones
- Track current usage and restrictions for each zone
- Update zone information with modification timestamps
- Zone-based planning reference system

### Configurable Parameters
- Adjustable consultation period duration
- Customizable voting period length
- Configurable quorum percentage requirements
- Owner-controlled governance parameter updates

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Contract Version**: 1.0.0

### Proposal Status States
- **Draft** (0): Initial proposal creation state
- **Consultation** (1): Public consultation phase active
- **Voting** (2): Voting phase active
- **Approved** (3): Proposal passed with sufficient votes
- **Rejected** (4): Proposal failed to achieve approval
- **Implemented** (5): Approved proposal has been executed

### Default Parameters
- **Consultation Period**: 1,440 blocks (approximately 10 days)
- **Voting Period**: 720 blocks (approximately 5 days)
- **Quorum Requirement**: 50% of eligible voters

### Data Structures

#### Proposals
Stores comprehensive proposal information including:
- Title and description (up to 500 characters)
- Location identifier
- Proposer principal address
- Status and timeline information
- Vote counts and voter participation metrics
- Creation timestamp

#### Administrators
Tracks administrator privileges:
- Admin status flag
- Approval permissions
- Registration timestamp

#### Registered Voters
Manages eligible voting participants:
- Registration status
- Voting weight allocation
- Registration timestamp

#### Consultations
Records public consultation submissions:
- Comment content (up to 500 characters)
- Submission timestamp

#### Votes
Maintains voting records:
- Vote choice (for/against)
- Voting weight applied
- Timestamp of vote

#### Land Zones
Catalogs land-use zones:
- Zone identifier and name
- Current usage classification
- Restrictions and regulations (up to 300 characters)
- Last modification timestamp

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime and development tool
- [Node.js](https://nodejs.org/) (v16 or higher) - For running tests
- [Stacks CLI](https://docs.stacks.co/docs/blockchain/stacks-cli) - For blockchain interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd DistrictDAO
```

2. Install dependencies:
```bash
cd DistrictDAO_contract
npm install
```

3. Verify installation:
```bash
clarinet --version
```

## Usage Examples

### Initialize the Contract

The contract owner must initialize the contract after deployment:

```clarity
(contract-call? .DistrictDAO initialize)
```

### Register Administrators

Add administrators with approval permissions:

```clarity
(contract-call? .DistrictDAO add-administrator 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM true)
```

### Register Voters

Administrators can register eligible voters with voting weights:

```clarity
(contract-call? .DistrictDAO register-voter 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5 u100)
```

### Create a Proposal

Registered voters can create new land-use proposals:

```clarity
(contract-call? .DistrictDAO create-proposal
    "Downtown Mixed-Use Rezoning"
    "Proposal to rezone downtown district 5A from commercial-only to mixed-use residential and commercial development"
    "District 5A, Downtown Core")
```

### Start Public Consultation

Administrators initiate the consultation phase:

```clarity
(contract-call? .DistrictDAO start-consultation u1)
```

### Submit Consultation Comments

Registered voters can provide feedback during consultation:

```clarity
(contract-call? .DistrictDAO submit-consultation
    u1
    "This rezoning would improve housing availability while maintaining commercial vitality. Support with density limits.")
```

### Start Voting Phase

After consultation ends, administrators begin voting:

```clarity
(contract-call? .DistrictDAO start-voting u1)
```

### Cast Votes

Registered voters cast weighted votes:

```clarity
;; Vote in favor
(contract-call? .DistrictDAO cast-vote u1 true)

;; Vote against
(contract-call? .DistrictDAO cast-vote u1 false)
```

### Finalize Proposal

Administrators finalize proposals after voting ends:

```clarity
(contract-call? .DistrictDAO finalize-proposal u1 u500)
```

### Mark as Implemented

Track implementation of approved proposals:

```clarity
(contract-call? .DistrictDAO mark-implemented u1)
```

### Register Land Zones

Administrators can register land-use zones:

```clarity
(contract-call? .DistrictDAO register-land-zone
    "ZONE-5A"
    "Downtown Mixed-Use District"
    "Commercial and Residential"
    "Max building height: 30 floors, Min green space: 15%, Parking ratio: 1:3")
```

### Query Proposal Information

Read proposal details:

```clarity
(contract-call? .DistrictDAO get-proposal u1)
```

### Check Voter Registration

Verify voter registration status:

```clarity
(contract-call? .DistrictDAO is-registered-voter 'ST1SJ3DTE5DN7X54YDH5D64R3BCB6A2AG2ZQ8YPD5)
```

### Get Voting Parameters

Retrieve current governance parameters:

```clarity
(contract-call? .DistrictDAO get-voting-parameters)
```

### Update Governance Parameters

Contract owner can adjust system parameters:

```clarity
;; Set consultation period to 2000 blocks
(contract-call? .DistrictDAO set-consultation-period u2000)

;; Set voting period to 1000 blocks
(contract-call? .DistrictDAO set-voting-period u1000)

;; Set quorum to 60%
(contract-call? .DistrictDAO set-quorum-percentage u60)
```

## Contract Functions Documentation

### Read-Only Functions

#### get-proposal
```clarity
(get-proposal (proposal-id uint))
```
Retrieves complete proposal information by ID.

**Returns**: Optional proposal data structure or none

#### is-administrator
```clarity
(is-administrator (address principal))
```
Checks if an address has administrator privileges.

**Returns**: Boolean indicating admin status

#### is-registered-voter
```clarity
(is-registered-voter (address principal))
```
Verifies if an address is a registered voter.

**Returns**: Boolean indicating registration status

#### get-consultation
```clarity
(get-consultation (proposal-id uint) (commenter principal))
```
Retrieves a consultation comment for a specific proposal and commenter.

**Returns**: Optional consultation data or none

#### get-vote
```clarity
(get-vote (proposal-id uint) (voter principal))
```
Retrieves vote record for a specific proposal and voter.

**Returns**: Optional vote data or none

#### get-land-zone
```clarity
(get-land-zone (zone-id (string-ascii 50)))
```
Retrieves land zone information by zone identifier.

**Returns**: Optional zone data or none

#### get-proposal-count
```clarity
(get-proposal-count)
```
Returns the total number of proposals created.

**Returns**: Response with current proposal count

#### get-voting-parameters
```clarity
(get-voting-parameters)
```
Retrieves current governance parameters including consultation period, voting period, and quorum percentage.

**Returns**: Response with parameter object

#### check-quorum
```clarity
(check-quorum (proposal-id uint) (total-eligible uint))
```
Calculates whether a proposal has met the required quorum threshold.

**Returns**: Response with boolean indicating quorum status

### Public Functions

#### initialize
```clarity
(initialize)
```
Initializes the contract by setting the contract owner as the first administrator. Must be called by contract owner.

**Access**: Contract owner only

**Returns**: Response with success boolean

#### add-administrator
```clarity
(add-administrator (new-admin principal) (can-approve bool))
```
Registers a new administrator with specified approval permissions.

**Access**: Administrators only

**Parameters**:
- `new-admin`: Principal address of new administrator
- `can-approve`: Whether admin can approve proposals

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not an administrator
- `err-already-exists`: Address is already an administrator

#### register-voter
```clarity
(register-voter (voter principal) (weight uint))
```
Registers a principal as an eligible voter with specified voting weight.

**Access**: Administrators only

**Parameters**:
- `voter`: Principal address to register
- `weight`: Voting weight allocation

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not an administrator

#### create-proposal
```clarity
(create-proposal (title (string-ascii 100)) (description (string-utf8 500)) (location (string-ascii 100)))
```
Creates a new land-use proposal in draft status.

**Access**: Registered voters only

**Parameters**:
- `title`: Proposal title (max 100 characters)
- `description`: Detailed description (max 500 characters)
- `location`: Location identifier (max 100 characters)

**Returns**: Response with new proposal ID

**Errors**:
- `err-unauthorized`: Caller is not a registered voter

#### start-consultation
```clarity
(start-consultation (proposal-id uint))
```
Initiates the public consultation phase for a draft proposal.

**Access**: Administrators only

**Parameters**:
- `proposal-id`: ID of proposal to start consultation

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not an administrator
- `err-not-found`: Proposal does not exist
- `err-invalid-status`: Proposal is not in draft status

#### submit-consultation
```clarity
(submit-consultation (proposal-id uint) (comment (string-utf8 500)))
```
Submits a consultation comment during the active consultation period.

**Access**: Registered voters only

**Parameters**:
- `proposal-id`: ID of proposal to comment on
- `comment`: Comment text (max 500 characters)

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not a registered voter
- `err-not-found`: Proposal does not exist
- `err-consultation-not-active`: Consultation phase not active or expired

#### start-voting
```clarity
(start-voting (proposal-id uint))
```
Initiates the voting phase after consultation period ends.

**Access**: Administrators only

**Parameters**:
- `proposal-id`: ID of proposal to start voting

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not an administrator
- `err-not-found`: Proposal does not exist
- `err-invalid-status`: Proposal is not in consultation status
- `err-consultation-not-active`: Consultation period has not ended

#### cast-vote
```clarity
(cast-vote (proposal-id uint) (vote-for bool))
```
Casts a weighted vote on an active proposal.

**Access**: Registered voters only

**Parameters**:
- `proposal-id`: ID of proposal to vote on
- `vote-for`: True for approval, false for rejection

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not a registered voter
- `err-not-found`: Proposal does not exist
- `err-voting-not-active`: Voting phase not active or expired
- `err-already-voted`: Voter has already voted on this proposal

#### finalize-proposal
```clarity
(finalize-proposal (proposal-id uint) (total-eligible-voters uint))
```
Finalizes a proposal after voting period ends, determining approval or rejection.

**Access**: Administrators only

**Parameters**:
- `proposal-id`: ID of proposal to finalize
- `total-eligible-voters`: Total number of eligible voters for quorum calculation

**Returns**: Response with boolean indicating approval status

**Errors**:
- `err-unauthorized`: Caller is not an administrator
- `err-not-found`: Proposal does not exist
- `err-invalid-status`: Proposal is not in voting status
- `err-voting-not-active`: Voting period has not ended
- `err-insufficient-quorum`: Quorum requirement not met

#### mark-implemented
```clarity
(mark-implemented (proposal-id uint))
```
Marks an approved proposal as implemented.

**Access**: Administrators only

**Parameters**:
- `proposal-id`: ID of proposal to mark implemented

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not an administrator
- `err-not-found`: Proposal does not exist
- `err-invalid-status`: Proposal is not in approved status

#### register-land-zone
```clarity
(register-land-zone (zone-id (string-ascii 50)) (zone-name (string-ascii 100)) (current-use (string-ascii 100)) (restrictions (string-utf8 300)))
```
Registers or updates a land-use zone with specifications.

**Access**: Administrators only

**Parameters**:
- `zone-id`: Unique zone identifier (max 50 characters)
- `zone-name`: Descriptive zone name (max 100 characters)
- `current-use`: Current usage classification (max 100 characters)
- `restrictions`: Zone restrictions and regulations (max 300 characters)

**Returns**: Response with success boolean

**Errors**:
- `err-unauthorized`: Caller is not an administrator

#### set-consultation-period
```clarity
(set-consultation-period (blocks uint))
```
Updates the default consultation period duration.

**Access**: Contract owner only

**Parameters**:
- `blocks`: Number of blocks for consultation period

**Returns**: Response with success boolean

**Errors**:
- `err-owner-only`: Caller is not the contract owner

#### set-voting-period
```clarity
(set-voting-period (blocks uint))
```
Updates the default voting period duration.

**Access**: Contract owner only

**Parameters**:
- `blocks`: Number of blocks for voting period

**Returns**: Response with success boolean

**Errors**:
- `err-owner-only`: Caller is not the contract owner

#### set-quorum-percentage
```clarity
(set-quorum-percentage (percentage uint))
```
Updates the quorum requirement percentage.

**Access**: Contract owner only

**Parameters**:
- `percentage`: Quorum percentage (0-100)

**Returns**: Response with success boolean

**Errors**:
- `err-owner-only`: Caller is not the contract owner
- `err-invalid-vote`: Percentage exceeds 100

### Error Codes

- `u100`: Owner-only operation attempted by non-owner
- `u101`: Requested resource not found
- `u102`: Unauthorized access attempt
- `u103`: Resource already exists
- `u104`: Invalid status transition
- `u105`: Consultation phase not active
- `u106`: Duplicate vote attempt
- `u107`: Voting phase not active
- `u108`: Invalid vote value
- `u109`: Insufficient quorum

## Deployment Guide

### Local Development Deployment

1. Start Clarinet console:
```bash
cd DistrictDAO_contract
clarinet console
```

2. Deploy and initialize the contract:
```clarity
(contract-call? .DistrictDAO initialize)
```

3. Verify deployment:
```clarity
(contract-call? .DistrictDAO get-proposal-count)
```

### Testnet Deployment

1. Configure Clarinet for testnet:
```bash
clarinet integrate
```

2. Generate deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

4. Verify contract deployment:
```bash
stacks-cli call-read-only <contract-address> DistrictDAO get-proposal-count
```

### Mainnet Deployment

1. Generate mainnet deployment configuration:
```bash
clarinet deployments generate --mainnet
```

2. Review deployment requirements:
- Ensure sufficient STX for deployment costs
- Verify contract code and parameters
- Complete security audit

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Initialize contract post-deployment:
```bash
stacks-cli call <contract-address> DistrictDAO initialize
```

### Post-Deployment Setup

1. Register initial administrators:
```clarity
(contract-call? .DistrictDAO add-administrator '<admin-address> true)
```

2. Configure governance parameters if different from defaults:
```clarity
(contract-call? .DistrictDAO set-consultation-period u2000)
(contract-call? .DistrictDAO set-voting-period u1000)
(contract-call? .DistrictDAO set-quorum-percentage u60)
```

3. Register initial land zones:
```clarity
(contract-call? .DistrictDAO register-land-zone "ZONE-1" "Central District" "Commercial" "Height limit: 150m")
```

4. Register eligible voters:
```clarity
(contract-call? .DistrictDAO register-voter '<voter-address> u100)
```

## Testing

### Run Unit Tests

Execute the test suite:

```bash
cd DistrictDAO_contract
npm test
```

### Run Tests with Coverage

Generate coverage and cost reports:

```bash
npm run test:report
```

### Watch Mode

Run tests in watch mode during development:

```bash
npm run test:watch
```

## Security Notes

### Access Control

1. **Owner Privileges**: Only the contract owner (deployer) can:
   - Update governance parameters (consultation period, voting period, quorum)
   - These parameters affect all future proposals

2. **Administrator Privileges**: Administrators can:
   - Register new administrators and voters
   - Start consultation and voting phases
   - Finalize proposals and mark them as implemented
   - Register and update land zones

3. **Voter Privileges**: Registered voters can:
   - Create new proposals
   - Submit consultation comments
   - Cast votes on active proposals

### Security Best Practices

1. **Administrator Management**:
   - Carefully vet all administrators before registration
   - Regularly audit administrator list
   - Use multi-signature wallets for high-privilege accounts
   - Consider implementing administrator removal functionality

2. **Voting Integrity**:
   - Contract enforces one-vote-per-address per proposal
   - Voting weight is immutable once cast
   - Votes cannot be changed after submission
   - Vote records are permanently stored on-chain

3. **Proposal Lifecycle**:
   - Status transitions are strictly enforced
   - Time-based restrictions prevent premature phase changes
   - Quorum requirements ensure sufficient participation
   - Failed proposals cannot be directly resubmitted

4. **Parameter Configuration**:
   - Owner-controlled parameters should be set conservatively
   - Changes to parameters do not affect active proposals
   - Document all parameter changes for transparency

5. **Data Validation**:
   - String length limits prevent excessive storage costs
   - Status checks prevent invalid state transitions
   - Principal validation ensures proper authorization
   - Block-height tracking provides temporal verification

### Known Considerations

1. **Irreversible Actions**:
   - Votes cannot be changed once cast
   - Proposal status transitions are one-way
   - Administrator and voter registrations are permanent
   - Consider these design choices in governance setup

2. **Gas Costs**:
   - Proposal creation and voting operations have predictable costs
   - Consultation submissions with maximum-length comments cost more
   - Batch operations may be needed for large-scale voter registration

3. **Quorum Calculation**:
   - Administrators must provide accurate total eligible voter count
   - Incorrect counts can affect proposal finalization
   - Consider implementing on-chain voter count tracking

4. **Time-Based Operations**:
   - Block-height-based timing may vary from wall-clock time
   - Network congestion can affect block production
   - Plan consultation and voting periods with buffer time

### Audit Recommendations

Before mainnet deployment, consider professional security audits focusing on:

1. Access control implementation
2. Integer overflow/underflow protection
3. Reentrancy protection (less critical in Clarity)
4. State machine logic verification
5. Economic attack vectors
6. Governance parameter manipulation risks

## License

ISC

## Contributing

Contributions are welcome. Please submit pull requests with:
- Clear description of changes
- Test coverage for new functionality
- Documentation updates
- Adherence to Clarity best practices

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Version History

- **1.0.0**: Initial release
  - Core governance functionality
  - Multi-phase proposal system
  - Public consultation mechanism
  - Weighted voting system
  - Land zone registry
  - Configurable parameters
