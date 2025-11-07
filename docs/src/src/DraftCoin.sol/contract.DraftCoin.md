# DraftCoin
**Inherits:**
ERC20Permit, ERC20Votes

Fixed-supply utility/governance token with vote checkpoints and permit signatures

Combines ERC20Permit for gasless approvals and ERC20Votes for governance


## Functions
### constructor

Initializes the token with fixed supply


```solidity
constructor(uint256 initialSupply) ERC20("Draftables Coin", "DRFT") ERC20Permit("Draftables Coin");
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`initialSupply`|`uint256`|The total supply to mint to deployer (in wei, 18 decimals)|


### _update

Required override for ERC20Votes


```solidity
function _update(address from, address to, uint256 value) internal override(ERC20, ERC20Votes);
```

### nonces

Required override for ERC20Votes


```solidity
function nonces(address owner) public view override(ERC20Permit, Nonces) returns (uint256);
```

