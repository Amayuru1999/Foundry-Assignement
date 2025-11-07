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