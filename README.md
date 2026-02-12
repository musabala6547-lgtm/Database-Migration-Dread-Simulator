# Database Migration Dread Simulator

A Clarity smart contract system that quantifies and tracks the anxiety levels associated with database migrations, backup confidence, and the inevitable moments when developers abandon ORMs for raw SQL queries.

## Overview

The Database Migration Dread Simulator is a blockchain-based system designed to predict and track the emotional journey of database migrations. From the initial optimism of "just run the migration" to the 3 AM rollback with the CEO on Zoom, this system captures the full spectrum of database administration anxiety.

## Project Description

This project simulates and tracks the confidence levels and anxiety metrics associated with database operations through two primary smart contracts:

1. **Production Backup Optimism Score** - Rates confidence in backups you've never tested versus the panic when DROP TABLE actually runs
2. **ORM Raw SQL Defeat Metric** - Tracks the moment a developer abandons Prisma's type safety for "fuck it, just use raw queries"

## Architecture

The system consists of two independent smart contracts that work together to provide comprehensive migration anxiety tracking:

### Smart Contracts

#### production-backup-optimism-score.clar
This contract manages the confidence scoring system for production backups:
- Tracks user backup confidence levels
- Records panic events when critical operations execute
- Maintains historical anxiety scores
- Provides confidence rating calculations
- Stores timestamp data for anxiety pattern analysis

#### orm-raw-sql-defeat-metric.clar
This contract monitors ORM abandonment patterns:
- Records when developers switch from ORM to raw SQL
- Tracks frustration accumulation over time
- Maintains defeat moment timestamps
- Calculates type-safety abandonment rates
- Provides statistical analysis of ORM usage patterns

## Features

### Core Functionality
- **Anxiety Level Tracking**: Real-time monitoring of migration-related stress
- **Confidence Scoring**: Quantifiable metrics for backup reliability perception
- **Defeat Detection**: Automatic recognition of ORM abandonment events
- **Historical Analysis**: Time-series data of anxiety patterns
- **Panic Metrics**: Measurement of critical operation fear responses

### Smart Contract Capabilities
- Immutable anxiety records stored on-chain
- Transparent confidence calculations
- User-specific tracking and historical data
- Secure data storage using Stacks blockchain
- Query capabilities for statistical analysis

## Technical Stack

- **Language**: Clarity (Smart Contract Language for Stacks Blockchain)
- **Development Tool**: Clarinet
- **Blockchain**: Stacks
- **Testing Framework**: Clarinet Test Suite

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts
- Node.js (for testing)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Database-Migration-Dread-Simulator
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

### Development

To create a new contract:
```bash
clarinet contract new <contract-name>
```

To check all contracts:
```bash
clarinet check
```

## Contract Interactions

### Production Backup Optimism Score

**Recording Confidence Levels:**
```clarity
;; Record initial backup confidence
(contract-call? .production-backup-optimism-score record-confidence u80)

;; Record panic event
(contract-call? .production-backup-optimism-score record-panic-event)
```

**Querying Data:**
```clarity
;; Get current confidence score
(contract-call? .production-backup-optimism-score get-confidence-score tx-sender)

;; Get panic history
(contract-call? .production-backup-optimism-score get-panic-history tx-sender)
```

### ORM Raw SQL Defeat Metric

**Recording ORM Events:**
```clarity
;; Record ORM usage attempt
(contract-call? .orm-raw-sql-defeat-metric record-orm-attempt)

;; Record raw SQL defeat moment
(contract-call? .orm-raw-sql-defeat-metric record-raw-sql-defeat)
```

**Querying Metrics:**
```clarity
;; Get defeat count
(contract-call? .orm-raw-sql-defeat-metric get-defeat-count tx-sender)

;; Get frustration level
(contract-call? .orm-raw-sql-defeat-metric get-frustration-level tx-sender)
```

## Use Cases

1. **Migration Planning**: Assess team anxiety levels before major database changes
2. **Backup Validation**: Track confidence patterns to identify untested backup scenarios
3. **Developer Experience**: Monitor ORM frustration to improve tooling
4. **Team Analytics**: Generate reports on database operation stress levels
5. **Process Improvement**: Identify patterns leading to 3 AM rollback scenarios

## Data Privacy

All anxiety metrics are stored on the blockchain with user consent. Each user controls their own anxiety data through their Stacks wallet address.

## Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
clarinet test

# Check contract syntax
clarinet check

# Interactive console
clarinet console
```

## Contributing

Contributions are welcome! Please ensure:
- All contracts pass `clarinet check`
- Tests are included for new features
- Code follows Clarity best practices
- Documentation is updated

## License

MIT License

## Disclaimer

This project is a humorous take on the very real anxiety associated with database migrations. While the metrics are tracked on-chain, please ensure you actually test your backups in real life. Your 3 AM self will thank you.

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

## Acknowledgments

Built with Clarity and Clarinet for the Stacks blockchain ecosystem. Special thanks to all developers who have experienced the unique terror of database migrations in production.

---

**Remember**: Always test your backups before you need them. Always.
