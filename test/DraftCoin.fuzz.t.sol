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