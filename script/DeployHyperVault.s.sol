// SPDX-License-Identifier: MIT
pragma solidity ^0.8.22;

import {Script, console2} from "lib/forge-std/src/Script.sol";
import {HyperVault} from "../src/HyperVault.sol";
import {ERC20} from "solmate/tokens/ERC20.sol";

contract DeployHyperVault is Script {
    function run() external {

        address vault;
        ERC20 depositToken;

        string memory network = vm.envString("NETWORK");

        address depositVault = vm.envAddress("RANDOM_VAULT_TESTNET");
        address usdcTestnet = vm.envAddress("USDC_TESTNET");

        vault = depositVault;
        depositToken = ERC20(usdcTestnet);

        console2.log("VAULT: ", vault);
        console2.log("DEPOSIT TOKEN: ", address(depositToken));
        
        vm.createSelectFork(network);

        vm.startBroadcast();

        // deploy read contract
        HyperVault hyperVault = new HyperVault(vault, depositToken, "hypervaultUSDC", "hvUSDC");
        console2.log("HyperVault contract deployed on HyperEVM Testnet to: ", address(hyperVault));

        vm.stopBroadcast();
    }
}
