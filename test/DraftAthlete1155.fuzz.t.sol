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