// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "forge-std/Script.sol";
import "../src/SimpleVault.sol";

contract Deploy is Script {
    function run() external {
        vm.startBroadcast();
        SimpleVault vault = new SimpleVault();
        vm.stopBroadcast();
        console.log("SimpleVault deployed at:", address(vault));
    }
}
