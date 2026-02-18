# Config File Format Religious War Simulator

A satirical yet functional Clarity smart contract system that simulates the eternal developer debate about configuration file formats. This project converts between YAML, TOML, JSON5, HCL, and .env formats while tracking the inevitable disagreements about which format is most "readable."

## 🎯 Project Overview

This blockchain-based system immortalizes the age-old debate about configuration file formats by providing two core contracts:

1. **Indentation Error Rage Meter** - Tracks developer blood pressure spikes from invisible whitespace parsing failures
2. **Config Format Migration Regret Log** - Documents the endless cycle of format migrations and the regret that follows

## 🏗️ Architecture

The system consists of two independent Clarity smart contracts:

### Contract 1: `indentation-error-rage-meter.clar`
Monitors and records developer frustration levels when dealing with whitespace-sensitive configuration formats. Each rage event is timestamped and quantified, creating an immutable record of YAML-induced suffering.

**Key Features:**
- Record rage incidents with intensity levels
- Track cumulative frustration scores per developer
- Query historical rage patterns
- Calculate average rage levels across the community

### Contract 2: `config-format-migration-regret-log.clar`
Chronicles the predictable cycle of configuration format migrations, from JSON to YAML ("more human-readable!"), to TOML ("actually readable!"), and inevitably back to JSON ("what were we thinking?").

**Key Features:**
- Log format migration decisions with reasoning
- Track migration history per project
- Record regret levels and time-to-regret metrics
- Query migration patterns and outcomes

## 📋 Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Node.js](https://nodejs.org/) (v14 or higher)
- Git

## 🚀 Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/anucjzmxuat-del/Config-File-Format-Religious-War-Simulator.git
cd Config-File-Format-Religious-War-Simulator
```

2. Install dependencies:
```bash
npm install
```

### Running Tests

Execute the test suite:
```bash
npm test
```

### Contract Validation

Check contract syntax:
```bash
clarinet check
```

### Deploy to Devnet

```bash
clarinet integrate
```

## 🎮 Usage Examples

### Recording a Rage Event
```clarity
(contract-call? .indentation-error-rage-meter record-rage-event u85 "YAML indentation nightmare")
```

### Logging a Migration Decision
```clarity
(contract-call? .config-format-migration-regret-log log-migration 
  "JSON" 
  "YAML" 
  "Team voted for human readability")
```

### Querying Rage Levels
```clarity
(contract-call? .indentation-error-rage-meter get-developer-rage tx-sender)
```

## 📊 Data Structures

### Rage Event
- `developer`: Principal address
- `rage-level`: uint (0-100)
- `timestamp`: uint (block height)
- `reason`: string-ascii

### Migration Record
- `project-id`: uint
- `from-format`: string-ascii
- `to-format`: string-ascii
- `decision-maker`: principal
- `reasoning`: string-ascii
- `regret-level`: uint (0-100, set later)
- `timestamp`: uint (block height)

## 🧪 Testing

The project includes comprehensive unit tests for both contracts:

```bash
npm test
```

Tests cover:
- Rage event recording and retrieval
- Migration logging and history tracking
- Authorization and access control
- Edge cases and error handling

## 🛠️ Development

### Adding New Features

1. Create a new branch:
```bash
git checkout -b feature/your-feature-name
```

2. Make your changes and test:
```bash
clarinet check
npm test
```

3. Commit and push:
```bash
git add .
git commit -m "feat: your feature description"
git push origin feature/your-feature-name
```

## 📜 Smart Contract Details

### Contract Principles
- **No cross-contract calls**: Each contract operates independently
- **No trait usage**: Simple, straightforward implementations
- **Immutable records**: All events are permanently recorded on-chain
- **Principal-based ownership**: Actions are tied to transaction senders

### Security Considerations
- All state-changing functions validate sender authorization
- Input validation prevents malformed data
- Read-only functions for safe data querying
- No admin privileges or centralized control

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🎭 Humor Disclaimer

This project is a humorous take on the real (and often heated) debates about configuration file formats in the developer community. While the contracts are fully functional, the primary goal is to bring a smile while demonstrating Clarity smart contract development.

## 🔗 Links

- [Clarity Language Documentation](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)
- [Stacks Blockchain](https://www.stacks.co/)

## 👥 Authors

- **anucjzmxuat-del** - Initial work

## 🙏 Acknowledgments

- To all developers who have suffered through YAML indentation errors
- To those brave souls who migrated to TOML only to miss JSON
- To the eternal optimists who believe the next config format will be "the one"

---

*"In the beginning, there was JSON. And developers said, 'Let there be YAML.' And there was YAML. And developers saw the whitespace errors, and it was... confusing."* - Configuration Genesis 1:1
