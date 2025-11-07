// SPDX-License-Identifier: Apache-2.0
pragma solidity 0.8.24;

import "forge-std/Script.sol";
import "../src/DraftAthlete1155.sol";
import "../src/DraftCoin.sol";

contract LabDeployer is Script {

    // Default values
    uint256 constant DRFT_INITIAL_SUPPLY = 1_000_000e18;
    string constant DEFAULT_BASE_URI = "ipfs://QmExampleHash/";

    function run() external {
        // Get private key from environment
        uint256 deployerPrivateKey = vm.envUint("FOUNDRY_DEPLOYER_KEY");

        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);

        // Deploy DraftCoin
        console.log("Deploying DraftCoin...");
        DraftCoin drft = new DraftCoin(DRFT_INITIAL_SUPPLY);
        console.log("DraftCoin deployed at:", address(drft));

        // Deploy DraftAthlete1155
        console.log("Deploying DraftAthlete1155...");
        DraftAthlete1155 athlete = new DraftAthlete1155(DEFAULT_BASE_URI);
        console.log("DraftAthlete1155 deployed at:", address(athlete));

        vm.stopBroadcast();

        // Write deployment info to JSON
        _writeDeploymentInfo(address(drft), address(athlete));

        // Print verification commands
        _printVerificationInfo(address(drft), address(athlete));
    }

    function _writeDeploymentInfo(address drftAddress, address athleteAddress) internal {
        string memory chainId = vm.toString(block.chainid);
        string memory blockNum = vm.toString(block.number);

        string memory json = string(abi.encodePacked(
            '{\n',
            '  "chainId": ', chainId, ',\n',
            '  "drft": "', vm.toString(drftAddress), '",\n',
            '  "athlete1155": "', vm.toString(athleteAddress), '",\n',
            '  "blockNumber": ', blockNum, '\n',
            '}'
        ));

        // Create deployments directory if it doesn't exist
        string[] memory mkdirInputs = new string[](3);
        mkdirInputs[0] = "mkdir";
        mkdirInputs[1] = "-p";
        mkdirInputs[2] = "deployments";
        vm.ffi(mkdirInputs);

        // Write JSON file
        vm.writeFile("deployments/deploy.json", json);
        console.log("\nDeployment info written to: deployments/deploy.json");
    }

    function _printVerificationInfo(address drftAddress, address athleteAddress) internal view {
        console.log("\n========== VERIFICATION COMMANDS ==========");
        console.log("\nDraftCoin:");
        console.log(string(abi.encodePacked(
            "forge verify-contract ",
            vm.toString(drftAddress),
            " src/DraftCoin.sol:DraftCoin ",
            "--chain-id ", vm.toString(block.chainid),
            " --constructor-args $(cast abi-encode 'constructor(uint256)' ",
            vm.toString(DRFT_INITIAL_SUPPLY), ")"
        )));

        console.log("\nDraftAthlete1155:");
        console.log(string(abi.encodePacked(
            "forge verify-contract ",
            vm.toString(athleteAddress),
            " src/DraftAthlete1155.sol:DraftAthlete1155 ",
            "--chain-id ", vm.toString(block.chainid),
            " --constructor-args $(cast abi-encode 'constructor(string)' '",
            DEFAULT_BASE_URI, "')"
        )));
    }
}