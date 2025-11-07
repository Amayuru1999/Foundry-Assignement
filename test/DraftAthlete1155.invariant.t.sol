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

    // ✅ ADD THIS GETTER FUNCTION
    function getMintedIds() external view returns (uint256[] memory) {
        return mintedIds;
    }

    // ✅ ADD THIS HELPER TO GET COUNT
    function getMintedIdsLength() external view returns (uint256) {
        return mintedIds.length;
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
        // ✅ FIXED: Use the getter function
        uint256[] memory ids = handler.getMintedIds();

        for (uint256 i = 0; i < ids.length; i++) {
            assertEq(athlete.totalSupply(ids[i]), 1);
        }
    }
}