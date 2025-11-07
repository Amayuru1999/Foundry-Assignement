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