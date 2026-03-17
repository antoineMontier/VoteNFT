// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;
import {Test} from "forge-std/Test.sol";
import {NFT2} from "../src/NFT2.sol";

contract NFT2StateTest is Test {
    
    address alice = address(1);

    NFT2 internal vote;

    function setUp() public {
        vote = new NFT2();
    }

    function testRegisteringState() public {
        /* Registering */
        assert(NFT2.VoteState.Registering == vote.state());
        
        vm.expectRevert("State Error");
        vote.closeVote();

        vm.prank(alice);
        vm.expectRevert("State Error");
        vote.vote(3);

        vm.expectRevert("State Error");
        vote.getWinner();
    }

    function testVotingState() public {
        vote.openVote();
        
        /* Voting */
        assert(NFT2.VoteState.Voting == vote.state());

        vm.expectRevert("State Error");
        vote.addToWhitelist(alice);

        vm.expectRevert("State Error");
        vote.openVote();

        vm.expectRevert("State Error");
        vote.getWinner();
    }

    function testClosedState() public {
        vote.openVote();
        vote.closeVote();

        /* Closed */
        vm.expectRevert("State Error");
        vote.addToWhitelist(alice);

        vm.expectRevert("State Error");
        vote.openVote();

        vm.prank(alice);
        vm.expectRevert("State Error");
        vote.vote(3);

        vm.expectRevert("State Error");
        vote.closeVote();
    }
}

contract NFT2VoteTest is Test {
    address alice = address(1);
    address bob = address(2);
    address charlie = address(3);
    NFT2 internal vote;

    function setUp() public {
        vote = new NFT2();
        vote.addToWhitelist(alice);
        vote.openVote();
    }

    function testValidCandidate() public {
        vm.startPrank(alice);
        vm.expectRevert("Invalid candidate");
        vote.vote(0);
        vm.stopPrank();

        vm.startPrank(alice);
        vote.vote(1);
        assert(vote.votes(alice) == 1);
        vm.stopPrank();
    }

    function testWhitelist() public {
        vm.prank(bob);
        vm.expectRevert("Not whitelisted");
        vote.vote(type(uint256).max);

        vm.prank(alice);
        vote.vote(type(uint256).max);
    }

    function testAlreadyVoted() public {
        vm.prank(alice);
        vote.vote(type(uint256).max - 1);

        vm.prank(alice);
        vm.expectRevert("Already voted");
        vote.vote(type(uint256).max);
    }
}