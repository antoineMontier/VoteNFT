// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console} from "forge-std/Script.sol";
import {Voting} from "../src/Voting.sol";

contract VotingScript is Script {
    Voting public votingContract;

    function setUp() public {
        // Optionnel : configuration avant la simulation
    }

    function run() public {
        // Indique à Foundry que les transactions suivantes doivent être envoyées sur la blockchain
        vm.startBroadcast();

        // Déploiement du contrat
        votingContract = new Voting();
        
        console.log("Smart contract 'Voting' deployed here :", address(votingContract));

        // Fin des transactions on-chain
        vm.stopBroadcast();
    }
}