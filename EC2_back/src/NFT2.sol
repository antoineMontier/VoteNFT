// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

contract NFT2 is Ownable(msg.sender) {
    
    enum VoteState {
        Registering,    // Phase d'enregistrement des voteurs
        Voting,         // Phase de vote
        Closed          // Phase de dépouillement
    }
    VoteState public state;


    mapping(address => bool   ) public whitelist; // booleen : est-ce que telle adresse est autorisée à voter ?
    mapping(address => uint256) public votes;  // 0 = pas voté // on peut voter pour un identifiant / une adresse (TODO: si c'est une adresse, il faudrait changer le type vers address)
    mapping(uint256 => uint256) public candidateVotes; // votes par candidat

    // mapping(uint256 => uint256) public candidateVotes;

    // constructor(address msg.sender) Ownable(msg.sender) {}

    constructor() {
        state = VoteState.Registering;
    }

    function vote(uint256 candidateId) EnsureState(VoteState.Voting) external {
        require(whitelist[msg.sender], "Not whitelisted");
        require(votes[msg.sender] == 0, "Already voted");
        require(candidateId > 0, "Invalid candidate");
      
        votes[msg.sender] = candidateId; // pas forcément nécessaire de savoir pour qui chacun vote, on laisse quand même pour débug
        candidateVotes[candidateId]++; // track les scores

    }

    function addToWhitelist(address voter) EnsureState(VoteState.Registering) public onlyOwner {
        // require(msg.sender == owner, "You cannot whitelist voters");
        // require(whitelist[voter] != true, "Voter already whitelisted");
        whitelist[voter] = true;
    }

    function openVote() EnsureState(VoteState.Registering) public onlyOwner {
        state = VoteState.Voting;
    }

    function closeVote() EnsureState(VoteState.Voting) public onlyOwner {
        state = VoteState.Closed;
    }

    // Optionnel : EnsureState(VoteState.Closed) 
    function getCandidateVotes(uint256 candidateId) external view returns (uint256) {
        return candidateVotes[candidateId];
    }

    function getWinner() EnsureState(VoteState.Closed) external view returns (uint256 winner, uint256 maxVotes) {
        winner = 0;
        maxVotes = candidateVotes[0];
        
        for (uint256 i = 0; i < 10; i++) { // 10 utilisateurs dans notre cas
            if (candidateVotes[i] > maxVotes) {
                maxVotes = candidateVotes[i];
                winner = i;
            }
        }
    }

    /* 
    function getWinner2() EnsureState(VoteState.Closed) external view returns (uint256 winner, uint256 maxVotes) {
        winner = 0;
        maxVotes = candidateVotes[0];
        

        for (uint256 i = 0; i < candidateVotes.length; i++) { // 10 utilisateurs dans notre cas
            if (candidateVotes[i] > maxVotes) {
                maxVotes = candidateVotes[i];
                winner = i;
            }
        }
    } */

    modifier EnsureState(VoteState requiredState) {
        require(state == requiredState, "State Error");
        _;
    }


    // fonction dans laquelle l'admin a fini
    // fonction pour declencher une proposition de vote
    // fonction pour disable
    // fonction pour déléguer un droit d'admin
    // fonction pour changer l'image d'un NFT
    // chaque candidat a un NFT noir, et celui qui a gagné a un NFT changé en blanc (par ex.)
}