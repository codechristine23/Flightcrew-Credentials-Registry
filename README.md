# FlightCrew Credentials Registry

A decentralized blockchain-based registry for managing and verifying pilot and flight attendant credentials on the Stacks blockchain.

## Overview

FlightCrew Credentials Registry provides a transparent, immutable system for aviation professionals to register their credentials, licenses, and certifications. Airlines and regulatory bodies can verify these credentials in real-time without relying on centralized databases.

## Features

- **Credential Registration**: Crew members can register their licenses, certifications, and qualifications
- **Status Management**: Update credential status (active, suspended, expired)
- **Verification System**: Authorized verifiers can check credential validity
- **Expiry Tracking**: Automatic validation of credential expiration dates
- **Decentralized Storage**: All credentials stored on-chain for transparency and immutability

## Smart Contract Functions

### Public Functions

- `register-credential`: Register a new credential with license details
- `update-credential-status`: Update the status of an existing credential
- `authorize-verifier`: Contract owner can authorize verification entities

### Read-Only Functions

- `get-credential`: Retrieve credential details by ID
- `get-crew-member-credentials`: Get all credentials for a specific crew member
- `verify-credential`: Verify if a credential is valid and active
- `is-authorized-verifier`: Check if an address is authorized to verify
- `get-credential-count`: Get total number of registered credentials

## Usage

### Registering a Credential
```clarity
(contract-call? .flightcrew-credentials register-credential 
    "ATP License" 
    "ATP-123456" 
    u100000 
    u200000 
    "FAA")
```

### Verifying a Credential
```clarity
(contract-call? .flightcrew-credentials verify-credential u1 block-height)
```

## Installation

1. Install Clarinet: https://github.com/hirosystems/clarinet
2. Clone this repository
3. Run `clarinet check` to validate the contract
4. Deploy with `clarinet deploy`

## Testing
```bash
clarinet test
```

## Security Considerations

- Only credential owners can update their credential status
- Only contract owner can authorize verifiers
- Expiry dates are validated on registration
- All data is immutable once written to the blockchain

## License

MIT License

