## Overview

This PR introduces a decentralized oracle relay system built with Clarity smart contracts. The implementation provides secure off-chain data integration with consensus mechanisms and reputation scoring.

## Changes

### Smart Contracts

#### Relay Oracle (`relay-oracle.clar`)
A comprehensive oracle network system featuring:

**Core Functionality:**
- **Oracle Registration**: Admin-controlled oracle node onboarding
- **Data Feed Management**: Create and manage multiple data feeds
- **Data Submission**: Oracle nodes submit off-chain data with cryptographic proofs
- **Aggregation System**: Combine multiple oracle submissions for consensus
- **Reputation Tracking**: Monitor oracle reliability and accuracy
- **Freshness Validation**: Ensure data recency with time-based checks

**Key Features:**
- 267 lines of production-ready Clarity code
- Multi-oracle consensus mechanisms
- Reputation-based oracle scoring
- Cryptographic data verification (buff 32 hashes)
- Time-based data freshness validation
- Configurable consensus thresholds

**Data Structures:**
- Oracle registry with activation and reputation tracking
- Data feed records with aggregation metadata
- Individual oracle submissions with timestamps
- Feed-by-name lookup for easy access
- Submission history tracking

**Security Measures:**
- Owner-only oracle registration and feed creation
- Active status enforcement for oracle submissions
- Data freshness thresholds (24-hour blocks)
- Cryptographic hash validation
- Reputation scoring for oracle accountability
- Input validation for all parameters

**Oracle Network Features:**
1. Decentralized oracle registration
2. Multiple data feed support
3. Submission tracking per oracle
4. Reputation score adjustments
5. Consensus threshold configuration
6. Data staleness detection

**Read-Only Functions:**
- Oracle information retrieval
- Feed data queries (by ID or name)
- Latest value with freshness indicator
- Oracle submission history
- System statistics (feeds, submissions)
- Authorization status checks

## Technical Details

**Language:** Clarity  
**Lines of Code:** 267  
**Contract Count:** 1  
**External Dependencies:** None  

## Testing

The contract passes `clarinet check` with only informational warnings about user input fields (expected behavior for oracle names and data hashes).

## Benefits

- **Decentralization**: Multiple oracles ensure no single point of failure
- **Transparency**: All submissions recorded immutably on-chain
- **Security**: Cryptographic validation and reputation tracking
- **Reliability**: Consensus mechanisms improve data accuracy
- **Flexibility**: Support for multiple feed types and aggregation methods
- **Accountability**: Reputation scores track oracle performance

## Use Cases

- Real-time price feeds for DeFi applications
- Cross-chain bridge data verification
- External API data integration
- IoT sensor data relay
- Sports and events outcome reporting
- Weather data for parametric insurance

## Architecture

**Oracle Network:**
- Multiple registered oracle nodes
- Admin-controlled registration
- Reputation-based reliability scoring
- Active/inactive status management

**Data Flow:**
1. Owner creates data feed
2. Oracles submit data with proofs
3. Contract records submissions
4. Aggregation provides consensus value
5. Freshness checks ensure recency

## Future Enhancements

- Advanced aggregation algorithms (weighted median)
- Automated slashing for malicious oracles
- Multi-signature feed creation
- Cross-contract oracle data sharing
- Time-weighted average calculations
- Dispute resolution mechanisms
