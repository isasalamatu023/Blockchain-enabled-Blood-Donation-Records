# 🩸 Blockchain-enabled Blood Donation Records

A comprehensive smart contract system for managing blood donation records on the Stacks blockchain. This contract provides a transparent, secure, and immutable way to track blood donations, manage donor eligibility, maintain blood bank inventories, and handle emergency requests.

## 🌟 Features

### 👥 Donor Management
- **Donor Registration**: Secure registration with blood type validation
- **Eligibility Tracking**: Automated donor eligibility checks based on age and donation intervals
- **Donation History**: Complete donation history for each donor
- **Safety Intervals**: Enforced minimum intervals between donations (5,184,000 blocks ≈ 100 days)

### 🏥 Blood Bank Operations
- **Bank Registration**: Authorized blood bank registration (owner-only)
- **Inventory Management**: Real-time blood inventory tracking by type
- **Donation Recording**: Secure donation recording with automatic inventory updates
- **Blood Usage**: Controlled blood usage with sufficient balance checks

### 🚨 Emergency System
- **Emergency Requests**: Create urgent blood requests with priority levels
- **Request Fulfillment**: Automated fulfillment from available inventory
- **Priority Tracking**: Track request urgency and fulfillment status

### 🔍 Data Integrity
- **Blood Type Validation**: Supports all major blood types (A+, A-, B+, B-, AB+, AB-, O+, O-)
- **Expiration Tracking**: Automatic expiration date calculation (302,400 blocks ≈ 6 weeks)
- **Immutable Records**: All donation records are permanently stored on-chain

## 🚀 Quick Start

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) for running tests
- [Stacks Wallet](https://www.hiro.so/wallet) for interacting with the contract

### Installation

```bash
# Clone the repository
git clone https://github.com/your-username/blockchain-enabled-blood-donation-records.git
cd blockchain-enabled-blood-donation-records

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

## 📖 Usage Guide

### For Donors 🩸

#### 1. Register as a Donor
```clarity
(contract-call? .blood-donation-records register-donor 
  "John Doe" 
  "O+" 
  u25 
  "john.doe@email.com")
```

#### 2. Check Eligibility
```clarity
(contract-call? .blood-donation-records check-donor-eligibility 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

#### 3. View Your Donation History
```clarity
(contract-call? .blood-donation-records get-total-donations-by-donor 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

### For Blood Banks 🏥

#### 1. Register Blood Bank (Owner Only)
```clarity
(contract-call? .blood-donation-records register-blood-bank 
  "City Blood Bank" 
  "123 Main St, City, State" 
  "contact@citybloodbank.org")
```

#### 2. Record a Donation
```clarity
(contract-call? .blood-donation-records record-donation 
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM 
  "O+" 
  u450)
```

#### 3. Check Inventory
```clarity
(contract-call? .blood-donation-records get-blood-inventory 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  "O+")
```

#### 4. Use Blood from Inventory
```clarity
(contract-call? .blood-donation-records use-blood 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG 
  "O+" 
  u300)
```

### For Emergency Requests 🚨

#### 1. Create Emergency Request
```clarity
(contract-call? .blood-donation-records create-emergency-request 
  "O-" 
  u500 
  "critical")
```

#### 2. Fulfill Emergency Request
```clarity
(contract-call? .blood-donation-records fulfill-emergency-request 
  u1 
  'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## 📋 Contract Functions

### Public Functions

| Function | Description | Access |
|----------|-------------|--------|
| `register-donor` | Register a new donor | Anyone |
| `register-blood-bank` | Register a blood bank | Owner only |
| `record-donation` | Record a new donation | Blood banks |
| `use-blood` | Use blood from inventory | Blood banks |
| `create-emergency-request` | Create emergency request | Anyone |
| `fulfill-emergency-request` | Fulfill emergency request | Anyone |

### Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-donor-info` | Get donor information |
| `get-donation-info` | Get donation details |
| `get-blood-bank-info` | Get blood bank information |
| `get-blood-inventory` | Get blood inventory |
| `get-emergency-request` | Get emergency request details |
| `check-donor-eligibility` | Check if donor is eligible |
| `get-total-donations-by-donor` | Get donor's total donations |
| `is-donation-expired` | Check if donation is expired |

## 🔒 Security Features

- **Access Control**: Owner-only functions for sensitive operations
- **Input Validation**: Comprehensive validation for all inputs
- **Eligibility Checks**: Automated donor eligibility verification
- **Balance Verification**: Prevents over-withdrawal from inventory
- **Expiration Tracking**: Automatic blood expiration management

## 🩸 Supported Blood Types

The contract supports all major blood types:
- **A+** (A positive)
- **A-** (A negative) 
- **B+** (B positive)
- **B-** (B negative)
- **AB+** (AB positive)
- **AB-** (AB negative)
- **O+** (O positive)
- **O-** (O negative)

## ⚠️ Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | `err-owner-only` | Function restricted to contract owner |
| u101 | `err-not-found` | Requested resource not found |
| u102 | `err-already-exists` | Resource already exists |
| u103 | `err-invalid-blood-type` | Invalid blood type provided |
| u104 | `err-invalid-quantity` | Invalid quantity (must be > 0) |
| u105 | `err-insufficient-balance` | Insufficient blood inventory |
| u106 | `err-unauthorized` | Unauthorized access attempt |
| u107 | `err-expired` | Resource has expired |
| u108 | `err-ineligible` | Donor is not eligible |

## 🧪 Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test -- --grep "donor registration"

# Check test coverage
npm run coverage
```

## 📊 Contract Statistics

- **Contract Size**: 277 lines
- **Functions**: 14 (6 public, 8 read-only)
- **Data Maps**: 5 
- **Data Variables**: 3
- **Error Codes**: 9

## 📄 License

This project is licensed under the MIT License 

---

