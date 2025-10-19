# ResearchGrant

A multi-signature wallet smart contract for managing academic research grants on the Stacks blockchain. This contract requires approval from both the institution and the researcher before grant funds can be withdrawn, ensuring accountability and proper authorization in the research funding process.

## Overview

ResearchGrant provides a trustless, decentralized solution for managing research grants where both the funding institution and the researcher must approve the grant before funds can be accessed. The contract owner creates grants, funds them with STX tokens, and the researcher can withdraw the funds only after obtaining approvals from both parties.

## Features

- **Multi-signature Approval System**: Requires explicit approval from both researcher and institution before fund withdrawal
- **Grant Management**: Create, track, and manage multiple research grants with unique identifiers
- **STX Token Support**: Native integration with Stacks blockchain STX tokens for grant funding
- **Access Control**: Role-based permissions for contract owner, researchers, and institutions
- **Transparency**: All grant details, approval status, and transactions are recorded on-chain
- **Grant Tracking**: Separate tracking of grants by researcher and institution for easy querying
- **Withdrawal Protection**: Prevents double-withdrawal and unauthorized access to funds
- **Read-Only Queries**: Comprehensive query functions for grant status and approval information

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (version 3)
- **Epoch**: Latest
- **Token**: STX (native Stacks token)
- **Maximum Grants per Entity**: 100 grants per researcher/institution
- **Description Length**: Up to 256 ASCII characters

### Contract Architecture

The contract uses three primary data structures:

1. **grants map**: Stores all grant details including parties, amounts, approvals, and status
2. **researcher-grants map**: Tracks grant IDs associated with each researcher
3. **institution-grants map**: Tracks grant IDs associated with each institution

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-grant-not-found | Grant ID does not exist |
| u102 | err-not-authorized | Caller not authorized for this action |
| u103 | err-already-approved | Party has already approved this grant |
| u104 | err-insufficient-funds | Insufficient funds for operation |
| u105 | err-not-fully-approved | Both parties have not approved the grant |
| u106 | err-grant-already-exists | Grant ID already exists |
| u107 | err-invalid-amount | Grant amount must be greater than zero |
| u108 | err-already-withdrawn | Grant funds have already been withdrawn |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v18 or higher)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd ResearchGrant
```

2. Navigate to the contract directory:
```bash
cd ResearchGrant_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the installation:
```bash
clarinet --version
```

## Usage Examples

### Running Tests

Execute the test suite:
```bash
npm test
```

Run tests with coverage and cost analysis:
```bash
npm run test:report
```

Watch mode for continuous testing during development:
```bash
npm run test:watch
```

### Interacting with the Contract

#### 1. Create a Grant

Only the contract owner can create grants:

```clarity
(contract-call? .ResearchGrant create-grant
    'ST1RESEARCHER-ADDRESS
    'ST1INSTITUTION-ADDRESS
    u1000000  ;; Amount in microSTX (1 STX = 1,000,000 microSTX)
    "Cancer research project 2024"
)
```

Returns: `(ok u0)` where `u0` is the grant ID

#### 2. Fund a Grant

The contract owner must fund the grant by transferring STX to the contract:

```clarity
(contract-call? .ResearchGrant fund-grant u0)
```

#### 3. Approve as Researcher

The researcher approves the grant:

```clarity
(contract-call? .ResearchGrant approve-as-researcher u0)
```

#### 4. Approve as Institution

The institution approves the grant:

```clarity
(contract-call? .ResearchGrant approve-as-institution u0)
```

#### 5. Withdraw Grant Funds

After both parties approve, the researcher can withdraw:

```clarity
(contract-call? .ResearchGrant withdraw-grant u0)
```

### Read-Only Functions

#### Get Grant Details

```clarity
(contract-call? .ResearchGrant get-grant u0)
```

Returns complete grant information including parties, amount, description, approval status, and withdrawal status.

#### Check Approval Status

```clarity
(contract-call? .ResearchGrant get-approval-status u0)
```

Returns:
```clarity
{
    researcher-approved: bool,
    institution-approved: bool,
    fully-approved: bool,
    withdrawn: bool
}
```

#### Get Researcher Grants

```clarity
(contract-call? .ResearchGrant get-researcher-grants 'ST1RESEARCHER-ADDRESS)
```

Returns a list of grant IDs associated with the researcher.

#### Get Institution Grants

```clarity
(contract-call? .ResearchGrant get-institution-grants 'ST1INSTITUTION-ADDRESS)
```

Returns a list of grant IDs associated with the institution.

#### Check Contract Balance

```clarity
(contract-call? .ResearchGrant get-contract-balance)
```

Returns the total STX balance held by the contract.

#### Get Current Grant Nonce

```clarity
(contract-call? .ResearchGrant get-grant-nonce)
```

Returns the next grant ID that will be assigned.

## Contract Functions Documentation

### Public Functions

#### create-grant
```clarity
(define-public (create-grant
    (researcher principal)
    (institution principal)
    (amount uint)
    (description (string-ascii 256)))
)
```
Creates a new research grant with specified parameters. Only callable by contract owner.

**Parameters:**
- `researcher`: Principal address of the researcher
- `institution`: Principal address of the institution
- `amount`: Grant amount in microSTX
- `description`: Text description of the research project (max 256 chars)

**Returns:** `(ok grant-id)` or error

---

#### approve-as-researcher
```clarity
(define-public (approve-as-researcher (grant-id uint)))
```
Researcher approves the grant. Only the designated researcher can call this.

**Parameters:**
- `grant-id`: The unique identifier of the grant

**Returns:** `(ok true)` or error

---

#### approve-as-institution
```clarity
(define-public (approve-as-institution (grant-id uint)))
```
Institution approves the grant. Only the designated institution can call this.

**Parameters:**
- `grant-id`: The unique identifier of the grant

**Returns:** `(ok true)` or error

---

#### fund-grant
```clarity
(define-public (fund-grant (grant-id uint)))
```
Contract owner deposits STX into the contract for the specified grant. Only callable by contract owner.

**Parameters:**
- `grant-id`: The unique identifier of the grant to fund

**Returns:** `(ok true)` or error

---

#### withdraw-grant
```clarity
(define-public (withdraw-grant (grant-id uint)))
```
Researcher withdraws grant funds after both parties have approved. Only callable by the researcher and only when fully approved.

**Parameters:**
- `grant-id`: The unique identifier of the grant

**Returns:** `(ok true)` or error

---

### Read-Only Functions

#### get-grant
Returns complete grant information for a given grant ID.

#### is-fully-approved
Checks if both researcher and institution have approved the grant.

#### get-researcher-grants
Returns list of all grant IDs associated with a researcher.

#### get-institution-grants
Returns list of all grant IDs associated with an institution.

#### get-grant-nonce
Returns the current grant counter (next grant ID to be assigned).

#### get-contract-balance
Returns the total STX balance held by the contract.

#### get-approval-status
Returns detailed approval status including individual and combined approval states.

## Deployment Guide

### Local Development (Clarinet Console)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract (automatically deployed in console)

3. Test contract functions interactively

### Testnet Deployment

1. Configure your testnet settings in `Clarinet.toml`

2. Check the deployment plan:
```bash
clarinet deployments generate --testnet
```

3. Deploy to testnet:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Update deployment configuration for mainnet:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

**Warning**: Mainnet deployments are permanent and irreversible. Ensure all testing is complete.

## Security Notes

### Access Control

- **Contract Owner Privileges**: Only the contract owner can create grants and fund them. This creates a centralized point of control for grant creation.
- **Researcher Rights**: Only the designated researcher can approve as researcher and withdraw funds.
- **Institution Rights**: Only the designated institution can approve as institution.

### Important Security Considerations

1. **Immutable Contract**: Once deployed, the contract code cannot be modified. Ensure thorough testing before mainnet deployment.

2. **Contract Owner Trust**: The system requires trust in the contract owner for grant creation and funding. Consider multi-signature ownership for production use.

3. **No Emergency Withdrawal**: There is no emergency withdrawal mechanism. Funds are locked until both parties approve.

4. **Approval Permanence**: Approvals cannot be revoked once given. Parties should carefully verify grant details before approving.

5. **Double-Spend Protection**: The contract prevents double-withdrawal through the `withdrawn` flag, but ensure the contract is properly funded before researcher attempts withdrawal.

6. **List Limits**: Maximum of 100 grants per researcher/institution. Attempting to exceed this limit will cause transaction failures.

7. **Fund Availability**: The contract does not verify sufficient balance before allowing approvals. The contract owner must ensure proper funding before both parties approve.

### Best Practices

- **Verify Grant Details**: All parties should verify grant parameters before approval
- **Test on Testnet**: Always test the complete grant lifecycle on testnet before mainnet use
- **Monitor Contract Balance**: Regularly check contract balance to ensure sufficient funds
- **Document Grants**: Maintain off-chain records of grant purposes and milestones
- **Coordinate Approvals**: Ensure contract is funded before both parties approve
- **Use Multisig for Owner**: Consider using a multi-signature wallet as the contract owner for production deployments

## Grant Lifecycle

The typical lifecycle of a research grant follows these steps:

1. **Creation**: Contract owner creates grant with researcher, institution, amount, and description
2. **Funding**: Contract owner transfers STX to the contract for the grant
3. **Researcher Approval**: Researcher reviews and approves the grant terms
4. **Institution Approval**: Institution reviews and approves the grant terms
5. **Withdrawal**: Researcher withdraws the approved funds
6. **Completion**: Grant marked as withdrawn, funds transferred to researcher

## Development

### Project Structure

```
ResearchGrant/
├── ResearchGrant_contract/
│   ├── contracts/
│   │   └── ResearchGrant.clar      # Main contract file
│   ├── tests/                       # Test files
│   ├── settings/                    # Clarinet settings
│   ├── Clarinet.toml               # Clarinet configuration
│   ├── package.json                # Node.js dependencies
│   ├── tsconfig.json               # TypeScript configuration
│   └── vitest.config.js            # Test configuration
└── README.md                        # This file
```

### Testing Strategy

The contract should be tested for:
- Grant creation with various parameters
- Proper access control enforcement
- Approval workflow from both parties
- Withdrawal conditions and restrictions
- Double-withdrawal prevention
- Error handling for all edge cases
- Balance tracking and fund transfers

### Contributing

When contributing to this project:
1. Write tests for new features
2. Ensure all tests pass before submitting
3. Follow Clarity best practices and style guidelines
4. Document new functions and features
5. Test on testnet before proposing mainnet changes

## License

[Specify your license here]

## Support

For questions, issues, or contributions, please [specify contact method or issue tracker].

## Version

Current Version: 1.0.0

## Acknowledgments

Built with Clarity for the Stacks blockchain, enabling transparent and secure research grant management.
