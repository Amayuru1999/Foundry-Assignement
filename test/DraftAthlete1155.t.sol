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