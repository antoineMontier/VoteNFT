// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test, console} from "forge-std/Test.sol";
import {Voting} from "../src/Voting.sol";

contract VotingTest is Test {
    Voting public voteContract;

    // Déclaration de quelques adresses fictives pour simuler nos utilisateurs
    address alice = address(0x1);
    address bob = address(0x2);
    address charlie = address(0x3);

    function setUp() public {
        voteContract = new Voting();
    }

    // --- 1. Tests sur les états et la Whitelist ---

    function testInitialState() public view {
        assertEq(uint(voteContract.state()), uint(Voting.VoteState.Registering));
    }

    function testWhitelistAndVotingState() public {
        voteContract.addToWhitelist(alice);
        assertTrue(voteContract.whitelist(alice));

        assertFalse(voteContract.whitelist(bob));

        voteContract.openVote();
        assertEq(uint(voteContract.state()), uint(Voting.VoteState.Voting));

        vm.prank(bob);
        vm.expectRevert("Not whitelisted");
        voteContract.vote(1);
    }

    // --- 2. Tests sur la logique de Vote et Sybil Resistance ---

    function testDoubleVoteIsPrevented() public {
        voteContract.addToWhitelist(alice);
        voteContract.openVote();

        vm.startPrank(alice);
        voteContract.vote(1);
        
        vm.expectRevert("Already voted");
        voteContract.vote(2);
        vm.stopPrank();
    }

    // --- 3. Test du Coeur du Sujet : Le NFT Dynamique ! ---

    function testDynamicNFTStateChange() public {
        // Phase 1 : Enregistrement
        voteContract.addToWhitelist(alice);
        voteContract.addToWhitelist(bob);
        voteContract.addToWhitelist(charlie);
        
        // Phase 2 : Ouverture et Votes
        voteContract.openVote();

        vm.prank(alice);
        voteContract.vote(1); // Reçoit le Token ID 1

        vm.prank(bob);
        voteContract.vote(1); // Reçoit le Token ID 2

        vm.prank(charlie);
        voteContract.vote(2); // Reçoit le Token ID 3

        // Récupération des métadonnées AVANT la clôture
        string memory aliceUriBefore = voteContract.tokenURI(1);
        string memory charlieUriBefore = voteContract.tokenURI(3);

        console.log("=== AVANT LA CLOTURE ===");
        console.log("URI Alice (Participant) : ", aliceUriBefore);

        // Phase 3 : Clôture du vote
        voteContract.closeVote();

        // Récupération des métadonnées APRES la clôture
        string memory aliceUriAfter = voteContract.tokenURI(1);
        string memory charlieUriAfter = voteContract.tokenURI(3);

        console.log("=== APRES LA CLOTURE ===");
        console.log("URI Alice (Gagnant) : ", aliceUriAfter);
        console.log("URI Charlie (Participant) : ", charlieUriAfter);

        // VÉRIFICATIONS (C'est ici qu'on a enlevé l'ancienne ligne d'erreur) :
        // 1. On vérifie que les métadonnées d'Alice ont bien changé !
        assertTrue(keccak256(abi.encodePacked(aliceUriBefore)) != keccak256(abi.encodePacked(aliceUriAfter)));
        
        // 2. Et que celles de Charlie sont restées identiques (Participant)
        assertEq(charlieUriBefore, charlieUriAfter);
    }
}