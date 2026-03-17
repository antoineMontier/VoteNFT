// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MonNFT {
    address public owner;
    mapping(address => bool   ) public whitelist; // booleen : est-ce que telle adresse est autorisée à voter ?
    mapping(address => uint256) public votes;  // 0 = pas voté
    // mapping(uint256 => uint256) public candidateVotes;


    constructor() {
        owner = msg.sender;
    }

    function vote(uint256 candidateId) external {
        require(whitelist[msg.sender], "Not whitelisted");
        require(votes[msg.sender] == 0, "Already voted");
        require(candidateId > 0, "Invalid candidate");
        
      
        votes[msg.sender] = candidateId;
        // candidateVotes[candidateId]++; // track les scores

    }

    function addToWhitelist(address voter) public {
        require(msg.sender == owner, "You cannot whitelist voters");
        //require(whitelist[voter] != true, "Voter already whitelisted");

        whitelist[voter] = true;
        
    }
    // fonction dans laquelle l'admin a fini
    // fonction pour declencher une proposition de vote
    // fonction pour disable
    // fonction pour déléguer un droit d'admin
    // fonction pour changer l'image d'un NFT
    // chaque candidat a un NFT noir, et celui qui a gagné a un NFT changé en blanc (par ex.)
}