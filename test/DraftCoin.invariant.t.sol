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