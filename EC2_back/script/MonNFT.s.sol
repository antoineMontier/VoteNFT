// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script} from "forge-std/Script.sol";
import {MonNFT} from "../src/MonNFT.sol";

contract MonNFTScript is Script {
    MonNFT public nft;

    function setUp() public {}

    function run() public {
        vm.startBroadcast();

        nft = new MonNFT();

        vm.stopBroadcast();
    }
}
