# Calendar-Polite-Decliner

Auto-finds 'mutually convenient times' that don't exist

## Overview

Calendar-Polite-Decliner is a decentralized smart contract system built on the Stacks blockchain using Clarity. This project provides automated calendar management solutions that humorously tackle the age-old problem of scheduling meetings across different timezones and managing attendee expectations.

## Features

The system consists of two main smart contracts:

### 1. Timezone Chaos Normalizer
Explains why 3am is 'flexible' for someone by analyzing timezone differences and suggesting "optimal" meeting times that may not be optimal for everyone.

**Key Capabilities:**
- Timezone offset tracking and management
- Flexible time slot recommendations
- Participant timezone registration
- Meeting time proposals with timezone justifications

### 2. Optional Attendee Maximizer
Marks everyone optional except the organizer, streamlining meeting logistics by reducing the burden of required attendance.

**Key Capabilities:**
- Attendee status management (required/optional)
- Meeting creation with automatic organizer privileges
- Attendee list management
- Optional attendee conversion utilities

## Architecture

Both contracts are designed to work independently without cross-contract calls or trait implementations, ensuring simplicity and gas efficiency.

### Contract Structure
```
contracts/
├── timezone-chaos-normalizer.clar
└── optional-attendee-maximizer.clar
```

## Technical Stack

- **Blockchain:** Stacks
- **Smart Contract Language:** Clarity
- **Development Framework:** Clarinet
- **Testing:** Clarinet testing framework

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Stacks wallet for deployment

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yaqubabdul66-dotcom/Calendar-Polite-Decliner.git
cd Calendar-Polite-Decliner
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
npm test
```

## Usage

### Timezone Chaos Normalizer

Register timezones and propose meeting times:

```clarity
;; Register a participant's timezone
(contract-call? .timezone-chaos-normalizer register-timezone tx-sender 5)

;; Propose a meeting time
(contract-call? .timezone-chaos-normalizer propose-meeting-time u1234567890 5)
```

### Optional Attendee Maximizer

Create meetings and manage attendees:

```clarity
;; Create a new meeting
(contract-call? .optional-attendee-maximizer create-meeting u1 "Sprint Planning")

;; Add optional attendee
(contract-call? .optional-attendee-maximizer add-attendee u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Smart Contract Functions

### Timezone Chaos Normalizer
- `register-timezone`: Register participant timezone offset
- `propose-meeting-time`: Suggest meeting times with timezone context
- `get-participant-timezone`: Retrieve timezone for a participant
- `calculate-local-time`: Convert meeting time to participant's local time

### Optional Attendee Maximizer
- `create-meeting`: Initialize a new meeting with organizer
- `add-attendee`: Add optional attendee to meeting
- `remove-attendee`: Remove attendee from meeting
- `get-meeting-info`: Retrieve meeting details
- `is-organizer`: Check if address is meeting organizer
- `convert-all-to-optional`: Mark all attendees as optional

## Development

### Project Structure

```
Calendar-Polite-Decliner/
├── contracts/          # Smart contract files
├── tests/             # Contract test files
├── settings/          # Network configuration
├── Clarinet.toml      # Clarinet configuration
├── package.json       # Node dependencies
└── README.md          # Project documentation
```

### Running Tests

```bash
clarinet test
```

### Checking Contracts

```bash
clarinet check
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## Security Considerations

- All contract functions include proper authorization checks
- No cross-contract calls minimize attack surface
- Input validation on all public functions
- Safe arithmetic operations to prevent overflow/underflow

## License

This project is open source and available under the MIT License.

## Acknowledgments

- Built with Clarinet by Hiro Systems
- Powered by Stacks blockchain
- Inspired by the universal struggle of scheduling meetings

## Contact

Project Link: [https://github.com/yaqubabdul66-dotcom/Calendar-Polite-Decliner](https://github.com/yaqubabdul66-dotcom/Calendar-Polite-Decliner)

## Roadmap

- [ ] Enhanced timezone database integration
- [ ] Recurring meeting support
- [ ] Calendar conflict detection
- [ ] Integration with popular calendar APIs
- [ ] Mobile-friendly interface

---

*"Making scheduling conflicts a thing of the blockchain past, one optional attendee at a time."*
