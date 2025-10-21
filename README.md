# 🏗️ Post-Disaster Reconstruction Smart Contract

A comprehensive Clarity smart contract for managing post-disaster reconstruction efforts on the Stacks blockchain. This contract enables transparent project management, resource allocation, funding distribution, and contractor coordination for disaster recovery operations.

## 🚀 Features

- **Project Management** 📋: Create, approve, and track reconstruction projects
- **Resource Allocation** 📦: Manage materials, labor, equipment, and transport resources
- **Funding Distribution** 💰: Secure STX-based funding and withdrawal mechanisms
- **Contractor Registry** 👷: Register and manage certified contractors
- **Disaster Zone Mapping** 🗺️: Define and prioritize affected areas
- **Progress Tracking** 📊: Monitor project completion and deadlines
- **Multi-role Authorization** 🔐: Owner, contractor, and supplier permissions

## 📁 Project Structure

```
post-disaster-reconstruction/
├── contracts/
│   └── reconstruction.clar    # Main smart contract
├── tests/
│   └── reconstruction.test.ts # TypeScript tests
├── Clarinet.toml             # Project configuration
└── README.md                 # This file
```

## 🛠️ Installation & Setup

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- [Node.js](https://nodejs.org/) (for testing)

### Quick Start
```bash
# Clone the repository
git clone <your-repo-url>
cd post-disaster-reconstruction

# Check contract syntax
clarinet check

# Run tests
npm install
npm test

# Start local development network
clarinet integrate
```

## 📖 Contract Functions

### Public Functions

#### Project Management
- `create-project` - Create a new reconstruction project
- `approve-project` - Approve pending projects (owner only)
- `start-project` - Begin approved projects
- `update-project-progress` - Update completion percentage

#### Resource Management
- `add-resource` - Add resources to projects
- `allocate-resource` - Allocate resources within budget
- `mark-resource-delivered` - Confirm resource delivery

#### Financial Operations
- `fund-project` - Add STX funding to projects
- `withdraw-funds` - Withdraw allocated funds (contractors)

#### Administration
- `register-contractor` - Register certified contractors
- `create-disaster-zone` - Define affected areas

### Read-Only Functions
- `get-project` - Retrieve project details
- `get-resource` - Get resource information
- `get-contractor` - View contractor profile
- `get-project-funding` - Check funding status
- `get-total-funding` - Total platform funding
- `is-project-overdue` - Check if project exceeded deadline

## 🎯 Usage Examples

### Creating a Project
```clarity
(contract-call? .reconstruction create-project
  "Bridge Reconstruction"
  "Rebuild damaged bridge over River ABC"
  'SP1234567890ABCDEF
  u1000000  ;; 1,000,000 microSTX
  u1000     ;; Deadline in blocks
  u5        ;; High priority
)
```

### Adding Resources
```clarity
(contract-call? .reconstruction add-resource
  "Steel Beams"
  u0        ;; RESOURCE_MATERIALS
  u100      ;; Quantity
  u5000     ;; Unit cost in microSTX
  'SP-SUPPLIER-ADDRESS
  u1        ;; Project ID
)
```

### Funding a Project
```clarity
(contract-call? .reconstruction fund-project
  u1         ;; Project ID
  u500000    ;; Amount in microSTX
)
```

## 📊 Project Status Flow

```
PENDING (0) → APPROVED (1) → IN_PROGRESS (2) → COMPLETED (3)
                    ↓
               CANCELLED (4)
```

## 🏷️ Resource Types

| Type | Value | Description |
|------|-------|-------------|
| Materials | 0 | Construction materials |
| Labor | 1 | Workforce and services |
| Equipment | 2 | Machinery and tools |
| Transport | 3 | Logistics and delivery |

## 🔒 Security Features

- **Role-based Access Control**: Owner, contractor, and supplier permissions
- **Budget Validation**: Prevents over-allocation of resources
- **Deadline Enforcement**: Tracks project timelines
- **Fund Security**: STX transfers through contract escrow
- **Status Validation**: Enforces proper project state transitions

## 🧪 Testing

Run the test suite to verify contract functionality:

```bash
npm install
npm test
```

Tests cover:
- Project lifecycle management
- Resource allocation and delivery
- Funding operations
- Access control mechanisms
- Error handling scenarios

## 🚦 Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 401 | ERR_UNAUTHORIZED | Access denied |
| 402 | ERR_INVALID_PROJECT | Invalid project parameters |
| 403 | ERR_INVALID_RESOURCE | Invalid resource data |
| 404 | ERR_INSUFFICIENT_FUNDS | Not enough funds |
| 405 | ERR_PROJECT_COMPLETE | Project already completed |
| 406 | ERR_PROJECT_NOT_FOUND | Project doesn't exist |
| 407 | ERR_INVALID_STATUS | Invalid status transition |
| 408 | ERR_DEADLINE_PASSED | Deadline has passed |

## 🌟 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Run `clarinet check` to validate
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License.

## 🤝 Support

For questions or support:
- Create an issue on GitHub
- Check the [Stacks documentation](https://docs.stacks.co/)
- Visit the [Clarinet documentation](https://docs.hiro.so/stacks/clarinet-js-sdk)

---

Built with ❤️ for disaster recovery efforts using Stacks blockchain technology.