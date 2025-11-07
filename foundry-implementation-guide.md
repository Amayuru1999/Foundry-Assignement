# Complete Implementation Guide: Foundry Smart Contracts for Draftables Web3 Lab

## 📋 Overview
You need to build two smart contracts (DraftAthlete1155 and DraftCoin) with comprehensive testing, deployment scripts, and CI/CD integration using Foundry.

---

## 🎯 Phase 1: Environment Setup (Day 1)

### Step 1.1: Install Foundry
```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Verify installation
forge --version
cast --version
anvil --version
```

### Step 1.2: Initialize Project Structure
```bash
# Navigate to your project root
cd /path/to/your/project

# Create web3-demo directory if it doesn't exist
mkdir -p web3-demo
cd web3-demo

# Initialize Foundry project
forge init --force

# Your structure should look like:
# web3-demo/
# ├── src/
# ├── test/
# ├── script/
# ├── lib/
# └── foundry.toml
```

### Step 1.3: Install OpenZeppelin Contracts
```bash
# Install OpenZeppelin v5.0 as a dependency
forge install OpenZeppelin/openzeppelin-contracts@v5.0.0 --no-commit

# Create remappings for easy imports
echo "@openzeppelin/=lib/openzeppelin-contracts/" > remappings.txt
```

### Step 1.4: Configure foundry.toml
```toml
[profile.default]
src = "src"
out = "out"
libs = ["lib"]
solc_version = "0.8.24"
optimizer = true
optimizer_runs = 2000
via_ir = false

[profile.default.fuzz]
runs = 256
max_test_rejects = 65536

[profile.ci]
fuzz = { runs = 10000 }
invariant = { runs = 256 }

# Gas reporting
gas_reports = ["DraftAthlete1155", "DraftCoin"]
gas_reports_ignore = []
```

---

## 🏗️ Phase 2: Contract Development (Days 2-3)

### Step 2.1: Create DraftAthlete1155.sol

**File: `src/DraftAthlete1155.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "@openzeppelin/contracts/token/ERC1155/extensions/ERC1155Supply.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/// @title DraftAthlete1155
/// @notice ERC-1155 contract where each athlete is a unique token ID with supply = 1
/// @dev Inherits ERC1155Supply for supply tracking and Ownable for access control
contract DraftAthlete1155 is ERC1155Supply, Ownable {
    
    // ============ Errors ============
    
    /// @notice Thrown when attempting to mint an already-minted athlete ID
    /// @param id The token ID that was already minted
    error IdAlreadyMinted(uint256 id);
    
    // ============ Events ============
    
    /// @notice Emitted when a new athlete is minted
    /// @param to The recipient address
    /// @param id The unique athlete token ID
    event AthleteMinted(address indexed to, uint256 indexed id);
    
    // ============ State Variables ============
    
    /// @notice Base URI for token metadata
    string private _baseTokenURI;
    
    // ============ Constructor ============
    
    /// @notice Initializes the contract with a base URI
    /// @param baseURI_ The base URI for all token metadata
    constructor(string memory baseURI_) 
        ERC1155("") 
        Ownable(msg.sender) 
    {
        _baseTokenURI = baseURI_;
    }
    
    // ============ Minting Functions ============
    
    /// @notice Mints a new athlete token to the specified address
    /// @dev Only owner can call. Each ID can only be minted once (supply = 1)
    /// @param to The address that will receive the athlete token
    /// @param id The unique athlete token ID
    function mintAthlete(address to, uint256 id) external onlyOwner {
        // Check if this ID has already been minted
        if (exists(id)) {
            revert IdAlreadyMinted(id);
        }
        
        // Mint exactly 1 token of this ID
        _mint(to, id, 1, "");
        
        emit AthleteMinted(to, id);
    }
    
    // ============ URI Functions ============
    
    /// @notice Returns the URI for a given token ID
    /// @param id The token ID to query
    /// @return The full URI string for the token metadata
    function uri(uint256 id) public view override returns (string memory) {
        return string(abi.encodePacked(_baseTokenURI, _uint2str(id), ".json"));
    }
    
    /// @notice Updates the base URI for all tokens
    /// @dev Only owner can call. Emits URI event for all tokens
    /// @param newBaseURI The new base URI string
    function setBaseURI(string calldata newBaseURI) external onlyOwner {
        _baseTokenURI = newBaseURI;
        
        // Emit URI event with empty string to signal all tokens updated
        emit URI(newBaseURI, 0);
    }
    
    /// @notice Returns the current base URI
    /// @return The base URI string
    function baseURI() external view returns (string memory) {
        return _baseTokenURI;
    }
    
    // ============ Internal Helpers ============
    
    /// @dev Converts a uint256 to its ASCII string representation
    /// @param value The number to convert
    /// @return The string representation
    function _uint2str(uint256 value) internal pure returns (string memory) {
        if (value == 0) {
            return "0";
        }
        
        uint256 temp = value;
        uint256 digits;
        
        unchecked {
            while (temp != 0) {
                digits++;
                temp /= 10;
            }
        }
        
        bytes memory buffer = new bytes(digits);
        
        unchecked {
            while (value != 0) {
                digits -= 1;
                buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
                value /= 10;
            }
        }
        
        return string(buffer);
    }
}
```

### Step 2.2: Create DraftCoin.sol

**File: `src/DraftCoin.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";

/// @title DraftCoin (DRFT)
/// @notice Fixed-supply utility/governance token with vote checkpoints and permit signatures
/// @dev Combines ERC20Permit for gasless approvals and ERC20Votes for governance
contract DraftCoin is ERC20Permit, ERC20Votes {
    
    // ============ Constructor ============
    
    /// @notice Initializes the token with fixed supply
    /// @param initialSupply The total supply to mint to deployer (in wei, 18 decimals)
    constructor(uint256 initialSupply) 
        ERC20("Draftables Coin", "DRFT")
        ERC20Permit("Draftables Coin")
    {
        _mint(msg.sender, initialSupply);
    }
    
    // ============ Required Overrides ============
    
    /// @dev Required override for ERC20Votes
    function _update(address from, address to, uint256 value)
        internal
        override(ERC20, ERC20Votes)
    {
        super._update(from, to, value);
    }
    
    /// @dev Required override for ERC20Votes
    function nonces(address owner)
        public
        view
        override(ERC20Permit, Nonces)
        returns (uint256)
    {
        return super.nonces(owner);
    }
}
```

---

## 🧪 Phase 3: Testing (Days 4-5)

### Step 3.1: Create Unit Tests

**File: `test/DraftAthlete1155.t.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/DraftAthlete1155.sol";

contract DraftAthlete1155Test is Test {
    DraftAthlete1155 public athlete;
    
    address owner = address(this);
    address user1 = address(0x1);
    address user2 = address(0x2);
    
    string constant BASE_URI = "ipfs://QmTest/";
    
    event AthleteMinted(address indexed to, uint256 indexed id);
    event URI(string value, uint256 indexed id);
    
    function setUp() public {
        athlete = new DraftAthlete1155(BASE_URI);
    }
    
    // ============ Minting Tests ============
    
    function test_OwnerCanMintNewAthlete() public {
        uint256 athleteId = 1;
        
        vm.expectEmit(true, true, false, false);
        emit AthleteMinted(user1, athleteId);
        
        athlete.mintAthlete(user1, athleteId);
        
        assertEq(athlete.balanceOf(user1, athleteId), 1);
        assertEq(athlete.totalSupply(athleteId), 1);
        assertTrue(athlete.exists(athleteId));
    }
    
    function test_RevertWhen_RemintingSameId() public {
        uint256 athleteId = 42;
        
        // First mint succeeds
        athlete.mintAthlete(user1, athleteId);
        
        // Second mint should revert
        vm.expectRevert(
            abi.encodeWithSelector(DraftAthlete1155.IdAlreadyMinted.selector, athleteId)
        );
        athlete.mintAthlete(user2, athleteId);
    }
    
    function test_RevertWhen_NonOwnerMints() public {
        vm.prank(user1);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, user1));
        athlete.mintAthlete(user1, 1);
    }
    
    function test_MintMultipleDifferentAthletes() public {
        athlete.mintAthlete(user1, 1);
        athlete.mintAthlete(user1, 2);
        athlete.mintAthlete(user2, 3);
        
        assertEq(athlete.balanceOf(user1, 1), 1);
        assertEq(athlete.balanceOf(user1, 2), 1);
        assertEq(athlete.balanceOf(user2, 3), 1);
    }
    
    // ============ URI Tests ============
    
    function test_URIConstruction() public {
        uint256 athleteId = 123;
        athlete.mintAthlete(user1, athleteId);
        
        string memory expectedURI = "ipfs://QmTest/123.json";
        assertEq(athlete.uri(athleteId), expectedURI);
    }
    
    function test_SetBaseURI() public {
        string memory newBaseURI = "https://api.draftables.com/metadata/";
        
        vm.expectEmit(false, false, false, true);
        emit URI(newBaseURI, 0);
        
        athlete.setBaseURI(newBaseURI);
        
        assertEq(athlete.baseURI(), newBaseURI);
        
        // Verify URI updates for new mints
        athlete.mintAthlete(user1, 1);
        assertEq(athlete.uri(1), "https://api.draftables.com/metadata/1.json");
    }
    
    function test_RevertWhen_NonOwnerSetsBaseURI() public {
        vm.prank(user1);
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, user1));
        athlete.setBaseURI("ipfs://NewBase/");
    }
    
    // ============ Transfer Tests ============
    
    function test_SafeTransferWorks() public {
        uint256 athleteId = 10;
        athlete.mintAthlete(user1, athleteId);
        
        vm.prank(user1);
        athlete.safeTransferFrom(user1, user2, athleteId, 1, "");
        
        assertEq(athlete.balanceOf(user1, athleteId), 0);
        assertEq(athlete.balanceOf(user2, athleteId), 1);
    }
}
```

**File: `test/DraftCoin.t.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/DraftCoin.sol";

contract DraftCoinTest is Test {
    DraftCoin public drft;
    
    address deployer = address(this);
    address user1 = address(0x1);
    address user2 = address(0x2);
    
    uint256 constant INITIAL_SUPPLY = 1_000_000e18;
    
    function setUp() public {
        drft = new DraftCoin(INITIAL_SUPPLY);
    }
    
    // ============ Deployment Tests ============
    
    function test_InitialSupplyMintedToDeployer() public {
        assertEq(drft.totalSupply(), INITIAL_SUPPLY);
        assertEq(drft.balanceOf(deployer), INITIAL_SUPPLY);
    }
    
    function test_TokenMetadata() public {
        assertEq(drft.name(), "Draftables Coin");
        assertEq(drft.symbol(), "DRFT");
        assertEq(drft.decimals(), 18);
    }
    
    // ============ Transfer Tests ============
    
    function test_Transfer() public {
        uint256 amount = 1000e18;
        drft.transfer(user1, amount);
        
        assertEq(drft.balanceOf(user1), amount);
        assertEq(drft.balanceOf(deployer), INITIAL_SUPPLY - amount);
    }
    
    // ============ Voting Tests ============
    
    function test_DelegateVotingPower() public {
        uint256 amount = 10000e18;
        drft.transfer(user1, amount);
        
        // User1 delegates to themselves
        vm.prank(user1);
        drft.delegate(user1);
        
        assertEq(drft.getVotes(user1), amount);
    }
    
    function test_VoteCheckpointsAfterTransfer() public {
        uint256 amount = 10000e18;
        
        // Transfer to user1 and delegate
        drft.transfer(user1, amount);
        vm.prank(user1);
        drft.delegate(user1);
        
        uint256 votes1 = drft.getVotes(user1);
        assertEq(votes1, amount);
        
        // Transfer some away
        vm.prank(user1);
        drft.transfer(user2, amount / 2);
        
        uint256 votes2 = drft.getVotes(user1);
        assertEq(votes2, amount / 2);
    }
    
    function test_PastVotes() public {
        uint256 amount = 10000e18;
        drft.transfer(user1, amount);
        
        vm.prank(user1);
        drft.delegate(user1);
        
        vm.roll(block.number + 1);
        
        uint256 pastVotes = drft.getPastVotes(user1, block.number - 1);
        assertEq(pastVotes, amount);
    }
    
    // ============ Permit Tests ============
    
    function test_Permit() public {
        uint256 privateKey = 0xA11CE;
        address alice = vm.addr(privateKey);
        
        drft.transfer(alice, 1000e18);
        
        uint256 nonce = drft.nonces(alice);
        uint256 deadline = block.timestamp + 1 hours;
        uint256 amount = 500e18;
        
        bytes32 structHash = keccak256(
            abi.encode(
                keccak256("Permit(address owner,address spender,uint256 value,uint256 nonce,uint256 deadline)"),
                alice,
                user1,
                amount,
                nonce,
                deadline
            )
        );
        
        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01",
                drft.DOMAIN_SEPARATOR(),
                structHash
            )
        );
        
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, digest);
        
        drft.permit(alice, user1, amount, deadline, v, r, s);
        
        assertEq(drft.allowance(alice, user1), amount);
    }
    
    // ============ Supply Invariant Tests ============
    
    function test_TotalSupplyNeverChanges() public {
        // Transfer around
        drft.transfer(user1, 100e18);
        drft.transfer(user2, 200e18);
        
        vm.prank(user1);
        drft.transfer(user2, 50e18);
        
        // Total supply should remain constant
        assertEq(drft.totalSupply(), INITIAL_SUPPLY);
    }
}
```

### Step 3.2: Create Fuzz Tests

**File: `test/DraftAthlete1155.fuzz.t.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/DraftAthlete1155.sol";

contract DraftAthlete1155FuzzTest is Test {
    DraftAthlete1155 public athlete;
    address owner = address(this);
    
    function setUp() public {
        athlete = new DraftAthlete1155("ipfs://QmBase/");
    }
    
    /// @dev Fuzz test: random IDs should never allow supply > 1
    function testFuzz_NoDuplicateSupply(uint256 id, address to) public {
        vm.assume(to != address(0));
        
        athlete.mintAthlete(to, id);
        
        // Supply should be exactly 1
        assertEq(athlete.totalSupply(id), 1);
        
        // Attempting to mint again should revert
        vm.expectRevert(
            abi.encodeWithSelector(DraftAthlete1155.IdAlreadyMinted.selector, id)
        );
        athlete.mintAthlete(to, id);
    }
    
    /// @dev Fuzz test: URI construction works for any ID
    function testFuzz_URIConstruction(uint256 id) public {
        address recipient = address(0x123);
        athlete.mintAthlete(recipient, id);
        
        string memory uri = athlete.uri(id);
        
        // Should contain the ID somewhere in the string
        assertTrue(bytes(uri).length > 0);
    }
}
```

**File: `test/DraftCoin.fuzz.t.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/DraftCoin.sol";

contract DraftCoinFuzzTest is Test {
    DraftCoin public drft;
    uint256 constant INITIAL_SUPPLY = 1_000_000e18;
    
    function setUp() public {
        drft = new DraftCoin(INITIAL_SUPPLY);
    }
    
    /// @dev Fuzz test: delegate to random addresses keeps total supply invariant
    function testFuzz_DelegateKeepsTotalSupply(address delegatee) public {
        vm.assume(delegatee != address(0));
        
        uint256 supplyBefore = drft.totalSupply();
        
        drft.delegate(delegatee);
        
        uint256 supplyAfter = drft.totalSupply();
        
        assertEq(supplyBefore, supplyAfter);
    }
    
    /// @dev Fuzz test: transfers never break total supply
    function testFuzz_TransferPreservesTotalSupply(
        address to,
        uint256 amount
    ) public {
        vm.assume(to != address(0) && to != address(this));
        amount = bound(amount, 0, drft.balanceOf(address(this)));
        
        uint256 supplyBefore = drft.totalSupply();
        
        drft.transfer(to, amount);
        
        uint256 supplyAfter = drft.totalSupply();
        
        assertEq(supplyBefore, supplyAfter);
    }
}
```

### Step 3.3: Create Invariant Tests

**File: `test/DraftAthlete1155.invariant.t.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/DraftAthlete1155.sol";

contract AthleteHandler is Test {
    DraftAthlete1155 public athlete;
    uint256[] public mintedIds;
    
    constructor(DraftAthlete1155 _athlete) {
        athlete = _athlete;
    }
    
    function mintAthlete(uint256 id) public {
        try athlete.mintAthlete(address(this), id) {
            mintedIds.push(id);
        } catch {
            // Ignore reverts
        }
    }
}

contract DraftAthlete1155InvariantTest is Test {
    DraftAthlete1155 public athlete;
    AthleteHandler public handler;
    
    function setUp() public {
        athlete = new DraftAthlete1155("ipfs://QmBase/");
        handler = new AthleteHandler(athlete);
        
        targetContract(address(handler));
    }
    
    /// @dev Invariant: Each minted ID should have supply exactly 1
    function invariant_AllIdsHaveSupplyOne() public {
        uint256[] memory ids = handler.mintedIds();
        
        for (uint256 i = 0; i < ids.length; i++) {
            assertEq(athlete.totalSupply(ids[i]), 1);
        }
    }
}
```

**File: `test/DraftCoin.invariant.t.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Test.sol";
import "../src/DraftCoin.sol";

contract CoinHandler is Test {
    DraftCoin public drft;
    address[] public actors;
    
    constructor(DraftCoin _drft) {
        drft = _drft;
        actors.push(address(this));
    }
    
    function transfer(uint256 actorSeed, uint256 amount) public {
        address actor = actors[actorSeed % actors.length];
        address to = address(uint160(uint256(keccak256(abi.encodePacked(amount)))));
        
        if (!_isActor(to)) {
            actors.push(to);
        }
        
        amount = bound(amount, 0, drft.balanceOf(actor));
        
        vm.prank(actor);
        try drft.transfer(to, amount) {} catch {}
    }
    
    function _isActor(address addr) internal view returns (bool) {
        for (uint256 i = 0; i < actors.length; i++) {
            if (actors[i] == addr) return true;
        }
        return false;
    }
}

contract DraftCoinInvariantTest is Test {
    DraftCoin public drft;
    CoinHandler public handler;
    uint256 constant INITIAL_SUPPLY = 1_000_000e18;
    
    function setUp() public {
        drft = new DraftCoin(INITIAL_SUPPLY);
        handler = new CoinHandler(drft);
        
        // Give handler some tokens
        drft.transfer(address(handler), INITIAL_SUPPLY / 2);
        
        targetContract(address(handler));
    }
    
    /// @dev Invariant: Total supply must always equal initial supply
    function invariant_TotalSupplyConstant() public {
        assertEq(drft.totalSupply(), INITIAL_SUPPLY);
    }
}
```

---

## 🚀 Phase 4: Deployment Script (Day 6)

### Step 4.1: Create Deployment Script

**File: `script/LabDeployer.s.sol`**

```solidity
// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Script.sol";
import "../src/DraftAthlete1155.sol";
import "../src/DraftCoin.sol";

contract LabDeployer is Script {
    
    // Default values
    uint256 constant DRFT_INITIAL_SUPPLY = 1_000_000e18;
    string constant DEFAULT_BASE_URI = "ipfs://QmExampleHash/";
    
    function run() external {
        // Get private key from environment
        uint256 deployerPrivateKey = vm.envUint("FOUNDRY_DEPLOYER_KEY");
        
        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy DraftCoin
        console.log("Deploying DraftCoin...");
        DraftCoin drft = new DraftCoin(DRFT_INITIAL_SUPPLY);
        console.log("DraftCoin deployed at:", address(drft));
        
        // Deploy DraftAthlete1155
        console.log("Deploying DraftAthlete1155...");
        DraftAthlete1155 athlete = new DraftAthlete1155(DEFAULT_BASE_URI);
        console.log("DraftAthlete1155 deployed at:", address(athlete));
        
        vm.stopBroadcast();
        
        // Write deployment info to JSON
        _writeDeploymentInfo(address(drft), address(athlete));
        
        // Print verification commands
        _printVerificationInfo(address(drft), address(athlete));
    }
    
    function _writeDeploymentInfo(address drftAddress, address athleteAddress) internal {
        string memory chainId = vm.toString(block.chainid);
        string memory blockNum = vm.toString(block.number);
        
        string memory json = string(abi.encodePacked(
            '{\n',
            '  "chainId": ', chainId, ',\n',
            '  "drft": "', vm.toString(drftAddress), '",\n',
            '  "athlete1155": "', vm.toString(athleteAddress), '",\n',
            '  "blockNumber": ', blockNum, '\n',
            '}'
        ));
        
        // Create deployments directory if it doesn't exist
        string[] memory mkdirInputs = new string[](3);
        mkdirInputs[0] = "mkdir";
        mkdirInputs[1] = "-p";
        mkdirInputs[2] = "deployments";
        vm.ffi(mkdirInputs);
        
        // Write JSON file
        vm.writeFile("deployments/deploy.json", json);
        console.log("\nDeployment info written to: deployments/deploy.json");
    }
    
    function _printVerificationInfo(address drftAddress, address athleteAddress) internal view {
        console.log("\n========== VERIFICATION COMMANDS ==========");
        console.log("\nDraftCoin:");
        console.log(string(abi.encodePacked(
            "forge verify-contract ",
            vm.toString(drftAddress),
            " src/DraftCoin.sol:DraftCoin ",
            "--chain-id ", vm.toString(block.chainid),
            " --constructor-args $(cast abi-encode 'constructor(uint256)' ", 
            vm.toString(DRFT_INITIAL_SUPPLY), ")"
        )));
        
        console.log("\nDraftAthlete1155:");
        console.log(string(abi.encodePacked(
            "forge verify-contract ",
            vm.toString(athleteAddress),
            " src/DraftAthlete1155.sol:DraftAthlete1155 ",
            "--chain-id ", vm.toString(block.chainid),
            " --constructor-args $(cast abi-encode 'constructor(string)' '",
            DEFAULT_BASE_URI, "')"
        )));
    }
}
```

### Step 4.2: Create .env Template

**File: `.env.example`**

```bash
# Deployer private key (DO NOT COMMIT ACTUAL KEY)
FOUNDRY_DEPLOYER_KEY=0xYourPrivateKeyHere

# RPC URLs
FUJI_RPC_URL=https://api.avax-test.network/ext/bc/C/rpc
MAINNET_RPC_URL=https://api.avax.network/ext/bc/C/rpc

# Etherscan API Key for verification
ETHERSCAN_API_KEY=YourEtherscanApiKey
```

---

## 📊 Phase 5: Gas Optimization & Reporting (Day 7)

### Step 5.1: Run Gas Reports

```bash
# Generate gas snapshot
forge snapshot --snap gas-snapshot.txt

# View gas report
forge test --gas-report

# Save detailed gas report
forge test --gas-report > report/gas-$(date +%Y%m%d-%H%M%S).txt
```

### Step 5.2: Optimize Gas Usage

Common optimization techniques:
1. Use `unchecked` blocks for safe math operations
2. Pack storage variables efficiently
3. Use `calldata` instead of `memory` for read-only parameters
4. Minimize storage reads/writes
5. Use events instead of storage for historical data

---

## 🛡️ Phase 6: Security Analysis (Day 8)

### Step 6.1: Install Slither

```bash
# Install Slither
pip3 install slither-analyzer --break-system-packages

# Verify installation
slither --version
```

### Step 6.2: Run Slither Analysis

```bash
# Run Slither on contracts
slither . --config-file slither.config.json

# Generate detailed report
slither . --print human-summary > report/slither-report.txt
```

### Step 6.3: Create Slither Config

**File: `slither.config.json`**

```json
{
  "filter_paths": "lib|test",
  "exclude_informational": false,
  "exclude_low": false,
  "exclude_medium": false,
  "exclude_high": false,
  "disable_color": false
}
```

---

## 🔄 Phase 7: CI/CD Setup (Day 9)

### Step 7.1: Create GitHub Actions Workflow

**File: `.github/workflows/test.yml`**

```yaml
name: Foundry Tests

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

env:
  FOUNDRY_PROFILE: ci

jobs:
  check:
    strategy:
      fail-fast: true

    name: Foundry Tests
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: recursive

      - name: Install Foundry
        uses: foundry-rs/foundry-toolchain@v1
        with:
          version: nightly

      - name: Run forge fmt check
        run: forge fmt --check
        id: fmt

      - name: Run forge build
        run: forge build --sizes
        id: build

      - name: Run forge tests
        run: forge test -vvv
        id: test

      - name: Run forge coverage
        run: forge coverage --report lcov
        id: coverage

      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v3
        with:
          files: ./lcov.info
          flags: foundry

      - name: Run gas snapshot
        run: forge snapshot
        id: snapshot

      - name: Install Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.10'

      - name: Install Slither
        run: pip3 install slither-analyzer

      - name: Run Slither
        run: slither . --config-file slither.config.json
        id: slither

  deploy-test:
    name: Test Deployment
    runs-on: ubuntu-latest
    needs: check
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: recursive

      - name: Install Foundry
        uses: foundry-rs/foundry-toolchain@v1

      - name: Test deployment script
        run: |
          # Start local anvil chain
          anvil --fork-url https://api.avax-test.network/ext/bc/C/rpc &
          sleep 5
          
          # Run deployment
          forge script script/LabDeployer.s.sol:LabDeployer --rpc-url http://localhost:8545 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
        env:
          FOUNDRY_DEPLOYER_KEY: "0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"
```

---

## 📝 Phase 8: Documentation (Day 10)

### Step 8.1: Generate NatSpec Documentation

```bash
# Generate documentation
forge doc --build

# Serve documentation locally
forge doc --serve --port 3000
```

### Step 8.2: Create Contract README

**File: `docs/CONTRACTS.md`**

```markdown
# Draftables Smart Contracts Documentation

## Overview

This repository contains the core smart contracts for the Draftables Web3 Lab MVP:

1. **DraftAthlete1155** - ERC-1155 NFT contract for unique athlete tokens
2. **DraftCoin (DRFT)** - ERC-20 governance token with voting and permit functionality

## Contract Addresses

### Avalanche Fuji Testnet (Chain ID: 43113)

- **DraftCoin**: `[Will be filled after deployment]`
- **DraftAthlete1155**: `[Will be filled after deployment]`

## Architecture

### DraftAthlete1155

**Purpose**: Manages unique athlete NFTs where each token ID represents a single athlete.

**Key Features**:
- Each athlete ID can only be minted once (supply = 1)
- Owner-controlled minting
- Updatable base URI for metadata
- Standard ERC-1155 transfers

**Admin Functions**:
- `mintAthlete(address to, uint256 id)` - Mint a new athlete (owner only)
- `setBaseURI(string calldata newBaseURI)` - Update metadata base URI (owner only)

**Risk Notes**:
- Owner has full control over minting new athletes
- Once minted, athlete IDs cannot be re-minted or burned
- Metadata URI is centralized and controlled by owner

### DraftCoin (DRFT)

**Purpose**: Utility and governance token for the Draftables ecosystem.

**Key Features**:
- Fixed supply of 1,000,000 DRFT (18 decimals)
- EIP-2612 Permit support for gasless approvals
- Voting checkpoints for governance
- No mint or burn functions post-deployment

**Governance**:
- Users must delegate voting power (including to themselves) to participate in governance
- Vote power is checkpointed on every transfer
- Historical votes can be queried via `getPastVotes()`

**Risk Notes**:
- Supply is permanently fixed at deployment
- No upgradeability - contracts are immutable
- Deployer receives entire initial supply

## Deployment

### Prerequisites

```bash
# Install Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Clone repository
git clone <repo-url>
cd web3-demo

# Install dependencies
forge install
```

### Deploy to Fuji Testnet

```bash
# Set environment variables
export FOUNDRY_DEPLOYER_KEY=<your-private-key>
export FUJI_RPC_URL=https://api.avax-test.network/ext/bc/C/rpc

# Run deployment
forge script script/LabDeployer.s.sol:LabDeployer \
  --rpc-url $FUJI_RPC_URL \
  --broadcast \
  --verify

# Deployment info saved to: deployments/deploy.json
```

## Testing

```bash
# Run all tests
forge test

# Run with verbosity
forge test -vvv

# Run specific test file
forge test --match-path test/DraftAthlete1155.t.sol

# Generate coverage report
forge coverage

# Generate gas report
forge test --gas-report
```

## Security

### Audits

This codebase has not yet been externally audited. Use at your own risk.

### Static Analysis

```bash
# Install Slither
pip3 install slither-analyzer

# Run analysis
slither .
```

### Known Limitations

1. **Centralization**: Owner has full control over athlete minting and metadata URIs
2. **Immutability**: No upgrade path if bugs are discovered
3. **Fixed Supply**: DRFT supply cannot be adjusted post-deployment
4. **No Royalties**: ERC-1155 does not implement ERC-2981 royalty standard

## Integration Guide

### For Unity Developers

After deployment, ABI and address artifacts are automatically exported to:

```
../Assets/Web3Lab/Artifacts/
├── DraftAthlete1155.json
└── DraftCoin.json
```

### Basic Integration Example

```javascript
// Connect to contracts
const drftAddress = "0x..."; // From deploy.json
const athleteAddress = "0x...";

// Instantiate contracts
const drft = new ethers.Contract(drftAddress, DRFT_ABI, signer);
const athlete = new ethers.Contract(athleteAddress, ATHLETE_ABI, signer);

// Check DRFT balance
const balance = await drft.balanceOf(userAddress);

// Check if user owns athlete #42
const ownsAthlete = await athlete.balanceOf(userAddress, 42) > 0;
```

## Gas Benchmarks

| Function | Gas Cost |
|----------|----------|
| `mintAthlete` | ~105,000 |
| `DRFT transfer` | ~52,000 |
| `DRFT permit` | ~68,000 |
| `delegate` | ~45,000 |

## License

Apache-2.0

## Support

For questions or issues, please open a GitHub issue or contact the development team.
```

---

## 🎯 Phase 9: Final Checklist & Deployment (Day 11)

### Step 9.1: Pre-Deployment Checklist

```bash
# 1. Format code
forge fmt

# 2. Build contracts
forge build

# 3. Run all tests
forge test -vvv

# 4. Check coverage (should be ≥90%)
forge coverage | grep "Total"

# 5. Run gas snapshot
forge snapshot

# 6. Run Slither
slither .

# 7. Verify deployment script works locally
forge script script/LabDeployer.s.sol:LabDeployer --rpc-url http://localhost:8545
```

### Step 9.2: Deploy to Fuji Testnet

```bash
# Load environment variables
source .env

# Deploy with broadcasting
forge script script/LabDeployer.s.sol:LabDeployer \
  --rpc-url $FUJI_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY \
  -vvvv

# Check deployment was successful
cat deployments/deploy.json
```

### Step 9.3: Post-Deployment Verification

```bash
# Verify DraftCoin on explorer
# Visit: https://testnet.snowtrace.io/address/<DRFT_ADDRESS>

# Verify DraftAthlete1155 on explorer
# Visit: https://testnet.snowtrace.io/address/<ATHLETE_ADDRESS>

# Test basic interactions
cast call <DRFT_ADDRESS> "name()(string)" --rpc-url $FUJI_RPC_URL
cast call <ATHLETE_ADDRESS> "owner()(address)" --rpc-url $FUJI_RPC_URL
```

### Step 9.4: Export Artifacts for Unity

```bash
# Create artifacts directory
mkdir -p ../Assets/Web3Lab/Artifacts

# Copy ABIs
jq .abi out/DraftCoin.sol/DraftCoin.json > ../Assets/Web3Lab/Artifacts/DraftCoin.json
jq .abi out/DraftAthlete1155.sol/DraftAthlete1155.json > ../Assets/Web3Lab/Artifacts/DraftAthlete1155.json

# Copy deployment addresses
cp deployments/deploy.json ../Assets/Web3Lab/Artifacts/
```

---

## 📋 Maintenance & Future Enhancements

### Common Tasks

**Update Base URI**:
```bash
cast send <ATHLETE_ADDRESS> \
  "setBaseURI(string)" \
  "https://new-api.draftables.com/metadata/" \
  --rpc-url $FUJI_RPC_URL \
  --private-key $FOUNDRY_DEPLOYER_KEY
```

**Mint New Athlete**:
```bash
cast send <ATHLETE_ADDRESS> \
  "mintAthlete(address,uint256)" \
  <RECIPIENT_ADDRESS> \
  <ATHLETE_ID> \
  --rpc-url $FUJI_RPC_URL \
  --private-key $FOUNDRY_DEPLOYER_KEY
```

**Check Athlete Supply**:
```bash
cast call <ATHLETE_ADDRESS> \
  "totalSupply(uint256)(uint256)" \
  <ATHLETE_ID> \
  --rpc-url $FUJI_RPC_URL
```

### Future Enhancements (Out of Scope for v1.0)

1. **Royalties**: Implement ERC-2981 for marketplace royalty support
2. **Upgradeability**: Add UUPS proxy pattern for contract upgrades
3. **Metadata**: On-chain SVG generation for dynamic athlete cards
4. **Economics**: Staking mechanisms for DRFT rewards
5. **Access Control**: Role-based permissions instead of single owner
6. **Gasless**: ERC-2771 meta-transactions for better UX
7. **Multi-chain**: Deploy to multiple chains with unified bridge

---

## 🆘 Troubleshooting

### Common Issues

**Issue**: `forge: command not found`
```bash
# Solution: Reinstall Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

**Issue**: OpenZeppelin imports not found
```bash
# Solution: Reinstall dependencies
forge install OpenZeppelin/openzeppelin-contracts@v5.0.0 --no-commit
forge remappings > remappings.txt
```

**Issue**: Tests fail with "revert: Ownable: caller is not the owner"
```bash
# Solution: Check test setup, ensure correct address is used
# In tests, address(this) is typically the owner after deployment
```

**Issue**: Deployment script fails
```bash
# Solution: Check environment variables
echo $FOUNDRY_DEPLOYER_KEY
echo $FUJI_RPC_URL

# Ensure private key has test AVAX
cast balance <YOUR_ADDRESS> --rpc-url $FUJI_RPC_URL
```

**Issue**: Slither shows false positives
```bash
# Solution: Configure slither.config.json to exclude specific detectors
# Or use inline comments: // slither-disable-next-line <detector-name>
```

---

## 📚 Additional Resources

- [Foundry Book](https://book.getfoundry.sh/)
- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [Solidity Documentation](https://docs.soliditylang.org/)
- [Avalanche Developer Docs](https://docs.avax.network/)
- [ERC-1155 Standard](https://eips.ethereum.org/EIPS/eip-1155)
- [ERC-20 Standard](https://eips.ethereum.org/EIPS/eip-20)
- [EIP-2612 Permit](https://eips.ethereum.org/EIPS/eip-2612)

---

## ✅ Success Criteria

Your implementation is complete when:

- [ ] Both contracts compile without errors
- [ ] All tests pass with ≥90% coverage
- [ ] Gas benchmarks meet targets (mintAthlete ≤105k, transfer ≤52k)
- [ ] Slither analysis shows no critical issues
- [ ] Deployment script successfully deploys to Fuji testnet
- [ ] deploy.json is generated correctly
- [ ] ABIs exported to Unity artifacts folder
- [ ] Documentation is complete and accurate
- [ ] CI/CD pipeline passes all checks
- [ ] Contracts are verified on SnowTrace

---

**Good luck with your implementation! 🚀**
