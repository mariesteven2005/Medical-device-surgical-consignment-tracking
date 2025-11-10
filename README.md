# Medical Device Surgical Consignment Tracking

## Overview

The Medical Device Surgical Consignment Tracking system is an operating room inventory platform built on the Stacks blockchain using Clarity smart contracts. This decentralized solution manages loaned surgical instruments, tracks implant usage, coordinates vendor billing, monitors sterilization status, and ensures surgical availability.

## Problem Statement

Operating rooms deal with complex inventory management challenges involving consigned medical devices and implants from multiple vendors. Traditional systems struggle with:

- Tracking loaned instruments across multiple procedures
- Managing implant usage and ensuring accurate billing
- Coordinating sterilization cycles and instrument availability
- Preventing billing discrepancies between hospitals and vendors
- Maintaining real-time visibility of instrument locations and status

## Solution

This blockchain-based platform provides transparent, immutable tracking of consigned surgical instruments and implants throughout their lifecycle—from delivery to the operating room, through surgical procedures, sterilization cycles, and vendor billing reconciliation.

## Key Features

### Instrument Management
- Register consigned instrument sets with detailed metadata
- Track instrument check-in and check-out from storage
- Monitor instrument location and custody chain
- Manage instrument set completeness and missing items

### Implant Tracking
- Record implant usage during surgical procedures
- Link implants to specific patient cases (without PHI)
- Track implant lot numbers and expiration dates
- Generate usage reports for billing purposes

### Vendor Coordination
- Register approved vendors and their consignment catalogs
- Track consignment agreements and terms
- Generate accurate billing records based on actual usage
- Maintain vendor performance metrics

### Sterilization Management
- Schedule and track sterilization cycles
- Monitor instrument sterility status and expiration
- Ensure compliance with sterilization protocols
- Alert when instruments require re-sterilization

### Surgical Availability
- Real-time visibility of available instrument sets
- Schedule instrument allocation for upcoming procedures
- Prevent double-booking of limited inventory
- Track instrument utilization rates

## Smart Contracts

### consignment-tracker
The primary smart contract that handles all consignment tracking operations including:
- Instrument and implant registration
- Usage tracking and billing coordination
- Sterilization monitoring
- Vendor management
- Availability reporting

## Technical Architecture

### Built With
- **Blockchain**: Stacks blockchain
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet

### Data Structures
- Instrument sets with unique identifiers
- Implant records with traceability information
- Vendor profiles and agreements
- Sterilization cycle logs
- Usage and billing records

## Benefits

### For Hospitals
- Accurate billing based on actual usage
- Reduced inventory carrying costs
- Improved instrument availability
- Enhanced compliance documentation
- Transparent vendor relationships

### For Vendors
- Automated billing based on verified usage
- Better inventory visibility across hospital network
- Reduced billing disputes
- Data-driven inventory optimization

### For Operating Room Staff
- Real-time instrument availability
- Simplified check-in/check-out processes
- Automated sterility tracking
- Reduced administrative burden

## Security & Privacy

- No Protected Health Information (PHI) stored on-chain
- Case references use anonymized identifiers
- Vendor-specific data isolated by access controls
- Immutable audit trail for compliance

## Compliance

The system supports compliance with:
- FDA medical device tracking requirements
- Joint Commission sterilization standards
- Hospital billing and documentation requirements
- Vendor consignment agreement terms

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet for contract deployment
- Node.js and npm for testing

### Installation

```bash
# Clone the repository
git clone https://github.com/mariesteven2005/Medical-device-surgical-consignment-tracking.git

# Navigate to project directory
cd Medical-device-surgical-consignment-tracking

# Install dependencies
npm install

# Run contract checks
clarinet check

# Run tests
npm test
```

### Contract Deployment

```bash
# Deploy to devnet
clarinet integrate

# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Usage Examples

### Register a Consigned Instrument Set
```clarity
(contract-call? .consignment-tracker register-instrument-set
  "vendor-id-001"
  "orthopedic-set-basic"
  u50
  "Complete basic orthopedic instrument set")
```

### Track Implant Usage
```clarity
(contract-call? .consignment-tracker record-implant-usage
  "implant-id-123"
  "case-ref-456"
  u789
  "Successful implant placement")
```

### Update Sterilization Status
```clarity
(contract-call? .consignment-tracker update-sterilization-status
  "instrument-set-001"
  u1234567890
  u1235000000
  "autoclave-cycle-789")
```

## Development

### Project Structure
```
Medical-device-surgical-consignment-tracking/
├── contracts/
│   └── consignment-tracker.clar
├── tests/
│   └── consignment-tracker.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

### Running Tests
```bash
# Run all tests
npm test

# Run specific test file
npm test -- consignment-tracker.test.ts

# Run with coverage
npm run test:coverage
```

### Code Quality
```bash
# Check contract syntax
clarinet check

# Run linter
npm run lint

# Format code
npm run format
```

## Roadmap

- [ ] Integration with hospital ERP systems
- [ ] Mobile application for OR staff
- [ ] Advanced analytics and reporting dashboard
- [ ] Multi-facility support for hospital networks
- [ ] Automated reordering based on usage patterns
- [ ] Integration with sterilization equipment IoT sensors

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

Project Link: [https://github.com/mariesteven2005/Medical-device-surgical-consignment-tracking](https://github.com/mariesteven2005/Medical-device-surgical-consignment-tracking)

## Acknowledgments

- Stacks blockchain community
- Clarity language developers
- Healthcare IT professionals providing domain expertise
- Operating room staff for workflow insights
