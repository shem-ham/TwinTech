# TwinTech

Industrial metaverse tracker for IoT integration, virtual simulation, and digital replica technology adoption.

## Overview

TwinTech is a blockchain-based smart contract system built on the Stacks blockchain that enables the creation, management, and tracking of digital twins for IoT devices. Digital twins are virtual replicas of physical IoT devices that allow for real-time monitoring, simulation, and analysis in an industrial metaverse environment.

The contract provides a decentralized infrastructure for managing digital representations of industrial IoT devices, tracking real-time sensor data, running virtual simulations, and maintaining the lifecycle of digital twin assets.

## Features

- **Digital Twin Registration**: Create and register digital twins for physical IoT devices with unique identifiers and metadata
- **IoT Data Management**: Update and track real-time sensor data including temperature, humidity, pressure, and device status
- **Virtual Simulations**: Run simulations on digital twins with configurable parameters and result tracking
- **Ownership Management**: Transfer digital twin ownership between principals with secure authorization
- **Metadata Updates**: Modify digital twin metadata URIs for evolving device information
- **Status Control**: Activate or deactivate digital twins to manage device lifecycle
- **Comprehensive Querying**: Read-only functions for retrieving twin data, IoT metrics, simulation results, and ownership verification
- **Audit Trail**: Automatic timestamping of all operations using blockchain block height

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Contract Name**: TwinTech

### Data Structures

#### Digital Twin Registry
Stores comprehensive information about each registered digital twin:
- Owner principal
- Device ID (up to 64 ASCII characters)
- Device type (up to 32 ASCII characters)
- Metadata URI (up to 256 ASCII characters)
- Creation timestamp
- Last updated timestamp
- Active status flag

#### IoT Data Store
Real-time sensor data from physical devices:
- Temperature (signed integer)
- Humidity (unsigned integer)
- Pressure (unsigned integer)
- Device status (up to 32 ASCII characters)
- Data timestamp

#### Simulation Records
Tracks virtual simulations performed on digital twins:
- Associated twin ID
- Simulation type (up to 32 ASCII characters)
- Input parameters (up to 256 ASCII characters)
- Simulation results (up to 256 ASCII characters)
- Start and completion timestamps
- Initiator principal

### Error Codes

- `u100` - Owner only operation
- `u101` - Digital twin not found
- `u102` - Unauthorized access
- `u103` - Resource already exists
- `u104` - Invalid parameters
- `u105` - Digital twin inactive

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet/mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd TwinTech
```

2. Navigate to the contract directory:
```bash
cd TwinTech_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register a Digital Twin

```clarity
(contract-call? .TwinTech register-digital-twin
  "DEVICE-001-SENSOR-A"
  "temperature-sensor"
  "ipfs://QmXx...metadata-uri")
```

Returns: `(ok u1)` - The newly created twin ID

### Update IoT Sensor Data

```clarity
(contract-call? .TwinTech update-iot-data
  u1           ;; twin-id
  23           ;; temperature (23°C)
  u65          ;; humidity (65%)
  u1013        ;; pressure (1013 hPa)
  "operational" ;; status
)
```

Returns: `(ok true)` on success

### Run a Simulation

```clarity
(contract-call? .TwinTech run-simulation
  u1                    ;; twin-id
  "stress-test"         ;; simulation-type
  "load=100,duration=3600" ;; parameters
  "success,uptime=99.9%"   ;; result
)
```

Returns: `(ok u1)` - The simulation ID

### Update Twin Metadata

```clarity
(contract-call? .TwinTech update-twin-metadata
  u1
  "ipfs://QmYy...updated-metadata-uri")
```

Returns: `(ok true)` on success

### Set Twin Status

```clarity
;; Deactivate a twin
(contract-call? .TwinTech set-twin-status u1 false)

;; Reactivate a twin
(contract-call? .TwinTech set-twin-status u1 true)
```

Returns: `(ok true)` on success

### Transfer Twin Ownership

```clarity
(contract-call? .TwinTech transfer-twin
  u1
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

Returns: `(ok true)` on success

### Query Functions

#### Get Digital Twin Information

```clarity
(contract-call? .TwinTech get-digital-twin u1)
```

Returns: `(ok (some {...twin-data...}))` or `(ok none)` if not found

#### Get IoT Data

```clarity
(contract-call? .TwinTech get-iot-data u1)
```

Returns: `(ok (some {...iot-data...}))` or `(ok none)` if no data exists

#### Get Simulation Details

```clarity
(contract-call? .TwinTech get-simulation u1)
```

Returns: `(ok (some {...simulation-data...}))` or `(ok none)` if not found

#### Check Twin Ownership

```clarity
(contract-call? .TwinTech is-twin-owner
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  u1)
```

Returns: `(ok true)` or `(ok false)`

#### Get Total Twins

```clarity
(contract-call? .TwinTech get-total-twins)
```

Returns: `(ok u5)` - Total number of registered twins

#### Get Total Simulations

```clarity
(contract-call? .TwinTech get-total-simulations)
```

Returns: `(ok u12)` - Total number of simulations run

## Contract Functions Documentation

### Public Functions

#### register-digital-twin
Creates a new digital twin registry entry for an IoT device.

**Parameters:**
- `device-id` (string-ascii 64): Unique identifier for the physical device
- `device-type` (string-ascii 32): Type/category of the device
- `metadata-uri` (string-ascii 256): URI pointing to additional metadata (e.g., IPFS)

**Returns:** `(ok uint)` - The newly created twin ID

**Authorization:** Any principal can register a twin (becomes the owner)

**Validation:**
- Device ID must not be empty
- Device type must not be empty

---

#### update-iot-data
Updates real-time sensor data for a registered digital twin.

**Parameters:**
- `twin-id` (uint): ID of the digital twin
- `temperature` (int): Temperature reading (signed integer for negative values)
- `humidity` (uint): Humidity percentage
- `pressure` (uint): Atmospheric pressure
- `status` (string-ascii 32): Current device status

**Returns:** `(ok bool)` - True on success

**Authorization:** Only the twin owner can update data

**Validation:**
- Twin must exist
- Twin must be active
- Caller must be the owner

---

#### run-simulation
Executes and records a virtual simulation on a digital twin.

**Parameters:**
- `twin-id` (uint): ID of the digital twin
- `simulation-type` (string-ascii 32): Type of simulation being run
- `parameters` (string-ascii 256): Simulation input parameters
- `result` (string-ascii 256): Simulation output/results

**Returns:** `(ok uint)` - The newly created simulation ID

**Authorization:** Only the twin owner can run simulations

**Validation:**
- Twin must exist
- Twin must be active
- Simulation type must not be empty
- Caller must be the owner

---

#### update-twin-metadata
Updates the metadata URI for a digital twin.

**Parameters:**
- `twin-id` (uint): ID of the digital twin
- `metadata-uri` (string-ascii 256): New metadata URI

**Returns:** `(ok bool)` - True on success

**Authorization:** Only the twin owner can update metadata

**Validation:**
- Twin must exist
- Caller must be the owner

---

#### set-twin-status
Activates or deactivates a digital twin.

**Parameters:**
- `twin-id` (uint): ID of the digital twin
- `is-active` (bool): True to activate, false to deactivate

**Returns:** `(ok bool)` - True on success

**Authorization:** Only the twin owner can change status

**Validation:**
- Twin must exist
- Caller must be the owner

---

#### transfer-twin
Transfers ownership of a digital twin to a new principal.

**Parameters:**
- `twin-id` (uint): ID of the digital twin
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok bool)` - True on success

**Authorization:** Only the current twin owner can transfer

**Validation:**
- Twin must exist
- New owner must be different from current owner
- Caller must be the current owner

---

### Read-Only Functions

#### get-digital-twin
Retrieves complete information about a digital twin.

**Parameters:**
- `twin-id` (uint): ID of the digital twin

**Returns:** `(ok (optional {...}))` - Twin data or none

---

#### get-iot-data
Retrieves the latest IoT sensor data for a digital twin.

**Parameters:**
- `twin-id` (uint): ID of the digital twin

**Returns:** `(ok (optional {...}))` - IoT data or none

---

#### get-simulation
Retrieves details about a specific simulation.

**Parameters:**
- `simulation-id` (uint): ID of the simulation

**Returns:** `(ok (optional {...}))` - Simulation data or none

---

#### is-twin-owner
Checks if a principal owns a specific digital twin.

**Parameters:**
- `owner` (principal): Address to check
- `twin-id` (uint): ID of the digital twin

**Returns:** `(ok bool)` - True if owner, false otherwise

---

#### get-total-twins
Returns the total number of digital twins registered.

**Returns:** `(ok uint)` - Total twin count

---

#### get-total-simulations
Returns the total number of simulations executed.

**Returns:** `(ok uint)` - Total simulation count

---

#### get-contract-owner
Returns the principal that deployed the contract.

**Returns:** `(ok principal)` - Contract owner address

## Deployment Guide

### Testnet Deployment

1. Configure your testnet wallet in Clarinet:
```bash
clarinet integrate
```

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Note the contract address from the deployment output.

### Mainnet Deployment

1. Review and audit the contract thoroughly before mainnet deployment.

2. Ensure sufficient STX tokens for deployment fees.

3. Deploy using Clarinet:
```bash
clarinet deploy --mainnet
```

4. Verify the contract on a Stacks explorer.

### Post-Deployment

1. Test all public functions with small transactions.
2. Verify read-only functions return expected data.
3. Document the deployed contract address for integration.
4. Set up monitoring for contract events and transactions.

## Security Notes

### Access Control
- All write operations verify ownership before execution
- Only digital twin owners can update data, run simulations, or transfer ownership
- No administrative backdoors or privileged access beyond ownership

### Input Validation
- All public functions validate required parameters before processing
- String length limits prevent excessive storage usage
- Empty strings and invalid data are rejected

### State Management
- Nonces prevent ID collisions for twins and simulations
- Ownership mappings are maintained atomically during transfers
- Twin status controls prevent operations on inactive devices

### Best Practices for Users

1. **Secure Your Keys**: The owner of a digital twin has full control. Protect your private keys.

2. **Validate Device IDs**: Use unique, collision-resistant device identifiers.

3. **IPFS for Metadata**: Store large metadata off-chain (e.g., IPFS) and reference via URI.

4. **Regular Updates**: Keep IoT data current to maintain accurate digital twin representations.

5. **Deactivate Unused Twins**: Set inactive status for decommissioned devices to prevent unauthorized operations.

6. **Monitor Simulations**: Track simulation results to ensure virtual models align with physical behavior.

7. **Careful Transfers**: Verify recipient addresses before transferring twin ownership - transfers are irreversible.

### Known Limitations

- No batch operations for multiple twins
- IoT data storage is limited to predefined fields
- Simulation results stored as strings; complex data requires off-chain storage
- No built-in access control for read operations (all data is publicly readable on-chain)
- Transfer operations cannot be reverted once executed

## Integration Guide

### For IoT Devices

1. Generate unique device identifier
2. Register digital twin via contract call
3. Periodically update IoT data with sensor readings
4. Monitor twin status for lifecycle management

### For Simulation Systems

1. Query digital twin data and IoT readings
2. Perform simulation in your environment
3. Record simulation parameters and results on-chain
4. Track simulation history for analysis

### For Metaverse Applications

1. Query digital twins to populate virtual environments
2. Display real-time IoT data in 3D representations
3. Trigger simulations from user interactions
4. Visualize ownership and device relationships

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

Please refer to the LICENSE file in the repository for license information.

## Support

For issues, questions, or contributions, please open an issue in the repository or contact the development team.

## Roadmap

Future enhancements may include:
- Batch operations for multiple digital twins
- Advanced access control with role-based permissions
- Integration with external oracles for automated IoT data updates
- Enhanced simulation tracking with versioning
- Support for twin hierarchies and relationships
- Event emission for real-time monitoring
- SIP-009 NFT compliance for digital twin assets

---

Built with Clarity on Stacks for a decentralized industrial metaverse.
