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