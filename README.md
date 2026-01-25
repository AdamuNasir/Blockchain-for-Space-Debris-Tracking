A decentralized blockchain registry for tracking space debris positions, verified by authorized telescopes with tokenized incentives for cleanup missions.

## ✨ Features

- 🔒 **Immutable debris orbit registry** - Permanent record of space debris positions
- 🔭 **Telescope verification** - Only authorized telescopes can register/update debris
- 🚨 **AI-enhanced alerts** - Automatic high-threat debris notifications
- 💰 **Tokenized cleanup incentives** - Reward system for debris cleanup missions
- 📊 **Real-time tracking** - Live position updates from verified sources
- 📅 **Debris age calculator** - Get age of debris in block heights for temporal analysis
- 📊 **Real-time tracking** - Live position updates from verified sources

## 🚀 Contract Functions

### 👥 Admin Functions
- `authorize-telescope` - Authorize telescope to register debris
- `revoke-telescope` - Remove telescope authorization

### 🛸 Debris Management
- `register-debris` - Register new debris object with position and velocity
- `get-debris-info` - Get detailed debris information
- `get-debris-age` - Get age of debris since registration
- `update-debris-position` - Update debris coordinates and velocity
- `get-debris-info` - Get detailed debris information

### 🧹 Cleanup Missions
- `create-cleanup-mission` - Create new cleanup mission with rewards
- `complete-cleanup-mission` - Mark debris as cleaned and claim rewards
- `get-mission-info` - Get cleanup mission details

### 🔔 Alert System
- `subscribe-to-alerts` - Subscribe to high-threat debris notifications
- `get-debris-alerts` - Get list of subscribers for debris alerts
- `get-high-threat-debris` - Get all debris with threat level ≥ 7

### 💎 Reward System
- `withdraw-telescope-rewards` - Claim telescope verification rewards
- `withdraw-cleanup-rewards` - Claim cleanup mission rewards
- `get-telescope-rewards` - Check telescope reward balance
- `get-cleanup-rewards` - Check cleanup reward balance

## 📋 Usage Instructions

### 1️⃣ Deploy Contract
```bash
clarinet deploy
```

### 2️⃣ Authorize Telescopes
```clarity
(contract-call? .debris-tracker authorize-telescope 'ST1TELESCOPE123...)
```

### 3️⃣ Register Debris
```clarity
(contract-call? .debris-tracker register-debris 
  "DEBRIS-001" 
  12000 8000 5000     ;; x, y, z coordinates
  -500 200 -100      ;; velocity components
  u3 u8)             ;; size category, threat level
```

### 4️⃣ Create Cleanup Mission
```clarity
(contract-call? .debris-tracker create-cleanup-mission u1 u1000)
```

### 5️⃣ Complete Mission
```clarity
(contract-call? .debris-tracker complete-cleanup-mission u1)
```

## 🏗️ Data Structures

### Debris Object
- `id` - Unique debris identifier
- `object-name` - Debris object name
- `x/y/z-coordinate` - 3D position
- `velocity-x/y/z` - 3D velocity vector
- `size-category` - Size classification (1-5)
- `threat-level` - Threat assessment (1-10)
- `verified-by` - Telescope that verified the data
- `timestamp` - Registration block height
- `is-cleaned` - Cleanup status
- `last-updated` - Last update block height

### Cleanup Mission
- `mission-id` - Unique mission identifier
- `debris-id` - Target debris ID
- `operator` - Mission operator address
- `reward-amount` - STX reward amount
- `status` - Mission status (1=active, 2=completed)
- `created-at` - Creation block height
- `completed-at` - Completion block height

## 🔧 Error Codes

- `u1` - Unauthorized access
- `u2` - Debris not found
- `u3` - Invalid coordinates/parameters
- `u4` - Telescope not authorized
- `u5` - Cleanup mission exists
- `u6` - Insufficient rewards
- `u7` - Debris already cleaned

## 🏆 Reward System

- 📡 **Telescope Registration**: 10 STX per debris registered
- 🔄 **Position Updates**: 5 STX per update
- 🧹 **Cleanup Completion**: Custom reward amount set by mission creator

## 🛡️ Security Features

- ✅ Only authorized telescopes can register/update debris
- ✅ Mission operators must complete their own missions
- ✅ Debris cannot be cleaned multiple times
- ✅ Reward withdrawals are authenticated
- ✅ Input validation for coordinates and parameters

- `get-total-reward-pool` - Available reward pool
- `get-debris-age` - Age of specific debris in blocks
## 📈 Statistics

- `get-debris-count` - Total registered debris objects
- `get-mission-count` - Total cleanup missions
- `get-total-reward-pool` - Available reward pool
- `is-telescope-authorized` - Check telescope authorization status
- `calculate-collision-risk` - Calculate collision risk between two debris objects

## ✨ New Features

- 🔗 **Debris Fragmentation Tracking** - Track parent-child relationships for debris fragments, enabling genealogy and evolution monitoring.

### 🛸 Debris Management (Additions)

- `register-debris-fragment` - Register a new debris fragment linked to an existing parent debris
- `get-debris-parent` - Retrieve the parent ID of a given debris
- `get-debris-fragments` - Get list of fragment IDs for a given debris

### 🏗️ Data Structures (Additions)

### Debris Relationships

- `parent-id` - Optional parent debris ID
- `fragments` - List of fragment debris IDs (max 10)

### Usage Instructions (Additions)

### 7️⃣ Register Debris Fragment

```clarity
(contract-call? .debris-tracker register-debris-fragment
  u1                    ;; parent debris ID
  "FRAGMENT-001"        ;; fragment name
  12000 8000 5000       ;; x, y, z coordinates
  -500 200 -100        ;; velocity components
  u2 u6)               ;; size category, threat level
```

### 8️⃣ Query Debris Relationships

```clarity
;; Get parent of a debris
(contract-call? .debris-tracker get-debris-parent u2)

;; Get fragments of a debris
(contract-call? .debris-tracker get-debris-fragments u1)
```

A decentralized blockchain registry for tracking space debris positions, verified by authorized telescopes with tokenized incentives for cleanup missions.

## ✨ Features

- 🔒 **Immutable debris orbit registry** - Permanent record of space debris positions
- 🔭 **Telescope verification** - Only authorized telescopes can register/update debris
- 🚨 **AI-enhanced alerts** - Automatic high-threat debris notifications
- 💰 **Tokenized cleanup incentives** - Reward system for debris cleanup missions
- 📊 **Real-time tracking** - Live position updates from verified sources
- 📅 **Debris age calculator** - Get age of debris in block heights for temporal analysis
- 🔄 **Debris ownership transfer** - Enable seamless transfer of debris verification rights between telescopes
- ⚠️ **Collision risk assessment** - Advanced algorithm to quantify potential collision risks between debris objects
- 📊 **Real-time tracking** - Live position updates from verified sources

## 🚀 Contract Functions

### 👥 Admin Functions
- `authorize-telescope` - Authorize telescope to register debris
- `revoke-telescope` - Remove telescope authorization

### 🛸 Debris Management
- `register-debris` - Register new debris object with position and velocity
- `get-debris-info` - Get detailed debris information
- `get-debris-age` - Get age of debris since registration
- `update-debris-position` - Update debris coordinates and velocity
- `transfer-debris-ownership` - Transfer debris verification rights to another telescope
- `calculate-collision-risk` - Compute collision risk metric between two debris objects
- `get-debris-info` - Get detailed debris information

### 🧹 Cleanup Missions
- `create-cleanup-mission` - Create new cleanup mission with rewards
- `complete-cleanup-mission` - Mark debris as cleaned and claim rewards
- `get-mission-info` - Get cleanup mission details

### 🔔 Alert System
- `subscribe-to-alerts` - Subscribe to high-threat debris notifications
- `get-debris-alerts` - Get list of subscribers for debris alerts
- `get-high-threat-debris` - Get all debris with threat level ≥ 7

### 💎 Reward System
- `withdraw-telescope-rewards` - Claim telescope verification rewards
- `withdraw-cleanup-rewards` - Claim cleanup mission rewards
- `get-telescope-rewards` - Check telescope reward balance
- `get-cleanup-rewards` - Check cleanup reward balance

## 📋 Usage Instructions

### 1️⃣ Deploy Contract
```bash
clarinet deploy
```

### 2️⃣ Authorize Telescopes
```clarity
(contract-call? .debris-tracker authorize-telescope 'ST1TELESCOPE123...)
```

### 3️⃣ Register Debris
```clarity
(contract-call? .debris-tracker register-debris
  "DEBRIS-001"
  12000 8000 5000     ;; x, y, z coordinates
  -500 200 -100      ;; velocity components
  u3 u8)             ;; size category, threat level
```

### 4️⃣ Create Cleanup Mission
```clarity
(contract-call? .debris-tracker create-cleanup-mission u1 u1000)
```

### 5️⃣ Complete Mission
```clarity
(contract-call? .debris-tracker complete-cleanup-mission u1)
```

### 6️⃣ Transfer Debris Ownership
```clarity
(contract-call? .debris-tracker transfer-debris-ownership u1 'ST1NEWOWNER123...)
```

## 🏗️ Data Structures

### Debris Object
- `id` - Unique debris identifier
- `object-name` - Debris object name
- `x/y/z-coordinate` - 3D position
- `velocity-x/y/z` - 3D velocity vector
- `size-category` - Size classification (1-5)
- `threat-level` - Threat assessment (1-10)
- `verified-by` - Telescope that verified the data
- `timestamp` - Registration block height
- `is-cleaned` - Cleanup status
- `last-updated` - Last update block height

### Cleanup Mission
- `mission-id` - Unique mission identifier
- `debris-id` - Target debris ID
- `operator` - Mission operator address
- `reward-amount` - STX reward amount
- `status` - Mission status (1=active, 2=completed)
- `created-at` - Creation block height
- `completed-at` - Completion block height

## 🔧 Error Codes

- `u1` - Unauthorized access
- `u2` - Debris not found
- `u3` - Invalid coordinates/parameters
- `u4` - Telescope not authorized
- `u5` - Cleanup mission exists
- `u6` - Insufficient rewards
- `u7` - Debris already cleaned

## 🏆 Reward System

- 📡 **Telescope Registration**: 10 STX per debris registered
- 🔄 **Position Updates**: 5 STX per update
- 🧹 **Cleanup Completion**: Custom reward amount set by mission creator

## 🛡️ Security Features

- ✅ Only authorized telescopes can register/update debris
- ✅ Mission operators must complete their own missions
- ✅ Debris cannot be cleaned multiple times
- ✅ Reward withdrawals are authenticated
- ✅ Input validation for coordinates and parameters
- ✅ Debris ownership transfers require current owner authorization

- `get-total-reward-pool` - Available reward pool
- `get-debris-age` - Age of specific debris in blocks
## 📈 Statistics

- `get-debris-count` - Total registered debris objects
- `get-mission-count` - Total cleanup missions
- `get-total-reward-pool` - Available reward pool
- `is-telescope-authorized` - Check telescope authorization status
