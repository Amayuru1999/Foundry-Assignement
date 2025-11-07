# DraftAthlete1155
**Inherits:**
ERC1155Supply, Ownable

ERC-1155 contract where each athlete is a unique token ID with supply = 1

Inherits ERC1155Supply for supply tracking and Ownable for access control


## State Variables
### _baseTokenURI
Base URI for token metadata


```solidity
string private _baseTokenURI
```


## Functions
### constructor

Initializes the contract with a base URI


```solidity
constructor(string memory baseURI_) ERC1155("") Ownable(msg.sender);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`baseURI_`|`string`|The base URI for all token metadata|


### mintAthlete

Mints a new athlete token to the specified address

Only owner can call. Each ID can only be minted once (supply = 1)


```solidity
function mintAthlete(address to, uint256 id) external onlyOwner;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`to`|`address`|The address that will receive the athlete token|
|`id`|`uint256`|The unique athlete token ID|


### uri

Returns the URI for a given token ID


```solidity
function uri(uint256 id) public view override returns (string memory);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`id`|`uint256`|The token ID to query|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`string`|The full URI string for the token metadata|


### setBaseURI

Updates the base URI for all tokens

Only owner can call. Emits URI event for all tokens


```solidity
function setBaseURI(string calldata newBaseURI) external onlyOwner;
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`newBaseURI`|`string`|The new base URI string|


### baseURI

Returns the current base URI


```solidity
function baseURI() external view returns (string memory);
```
**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`string`|The base URI string|


### _uint2str

Converts a uint256 to its ASCII string representation


```solidity
function _uint2str(uint256 value) internal pure returns (string memory);
```
**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`value`|`uint256`|The number to convert|

**Returns**

|Name|Type|Description|
|----|----|-----------|
|`<none>`|`string`|The string representation|


## Events
### AthleteMinted
Emitted when a new athlete is minted


```solidity
event AthleteMinted(address indexed to, uint256 indexed id)
```

**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`to`|`address`|The recipient address|
|`id`|`uint256`|The unique athlete token ID|

## Errors
### IdAlreadyMinted
Thrown when attempting to mint an already-minted athlete ID


```solidity
error IdAlreadyMinted(uint256 id)
```

**Parameters**

|Name|Type|Description|
|----|----|-----------|
|`id`|`uint256`|The token ID that was already minted|

