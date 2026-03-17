// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Base64.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract Voting is ERC721, Ownable {
    using Strings for uint256;

    enum VoteState { Registering, Voting, Closed }
    VoteState public state;

    // --- Variables d'état ---
    mapping(address => bool) public whitelist;
    mapping(address => uint256) public votes; 
    mapping(uint256 => uint256) public candidateVotes; 
    mapping(uint256 => uint256) public tokenToCandidate;
    
    uint256 private _nextTokenId;
    uint256 public winningCandidateId;
    uint256 public maxVotes;
    
    /**
     * @dev Initialise le contrat de vote et le token ERC721 associé : VoteBadge
     * Définit le déployeur (msg.sender) comme owner du contrat
     * Initialise l'état du vote sur "Registering" et le premier ID de token à 1
     */
    constructor() ERC721("VoteBadge", "VB") Ownable(msg.sender) {
        state = VoteState.Registering;
        _nextTokenId = 1;
    }

    /**
     * @dev Restreint l'exécution d'une fonction à un état de vote spécifique
     * Revert la transaction avec "State Error" si l'état actuel ne correspond pas à celui attendu.
     * @param requiredState L'état requis (Registering, Voting, ou Closed) pour autoriser l'exécution de la fonction.
     */
    modifier EnsureState(VoteState requiredState) {
        require(state == requiredState, "State Error");
        _;
    }

    // --- Fonctions d'administration ---

    /**
     * @dev Ajoute une adresse à la whitelist
     * Ne peut être appelée que par l'administrateur, uniquement en Registering
     * @param voter L'adresse Ethereum de l'électeur à autoriser
     */
    function addToWhitelist(address voter) EnsureState(VoteState.Registering) external onlyOwner {
        whitelist[voter] = true;
    }

    /**
    * @dev Révoque l'accès pour une liste d'adresses
    * @param users La liste des adresses à retirer de la whitelist
    */
    function clearWhitelist(address[] calldata users) public onlyOwner {
        for (uint i = 0; i < users.length; i++) {
            whitelist[users[i]] = false;
        }
    }

    /**
     * @dev passe l'état du contrat à "Voting"
     * Accessible uniquement à l'administrateur (owner).
     */
    function openVote() EnsureState(VoteState.Registering) external onlyOwner {
        state = VoteState.Voting;
    }

    /**
     * @dev Le contrat passe à "Closed". Le statut des NFTs est figé.
     * Accessible uniquement à l'administrateur (owner).
     */
    function closeVote() EnsureState(VoteState.Voting) external onlyOwner {
        state = VoteState.Closed;
    }

    // --- Fonctions de vote et de mint ---

    /**
     * @dev Permet à un utilisateur inscrit de voter pour un candidat.
     * Si le vote est valide, enregistre le choix, met à jour le candidat en tête, et génère (mint) un NFT unique pour l'électeur
     * Il faut que que le vote soit ouvert (Voting), que l'utilisateur soit sur la whitelist,
     * qu'il n'ait pas déjà voté et que l'ID du candidat soit valide (> 0).
     * @param candidateId L'identifiant numérique du candidat choisi par l'électeur.
     */
    function vote(uint256 candidateId) EnsureState(VoteState.Voting) external {
        require(whitelist[msg.sender], "Not whitelisted");
        require(votes[msg.sender] == 0, "Already voted");
        require(candidateId > 0, "Invalid candidate");

        votes[msg.sender] = candidateId;
        candidateVotes[candidateId]++;

        if (candidateVotes[candidateId] > maxVotes) {
            maxVotes = candidateVotes[candidateId];
            winningCandidateId = candidateId;
        }

        uint256 tokenId = _nextTokenId++;
        tokenToCandidate[tokenId] = candidateId;
        
        _safeMint(msg.sender, tokenId);
    }


    // --- Fonction de generation du NFT (On-Chain) ---
    /**
     * @dev Génère les métadonnées (JSON et SVG) du NFT on-chain.
     * Fonction est dynamique : tant que le vote n'est pas clos, tout le monde 
     * a le statut "Participant" sur son NFT. Une fois le vote clos, les NFTs de ceux qui ont 
     * voté pour le gagnant se transforment pour afficher "Gagnant !".
     * @param tokenId L'identifiant unique du NFT (1, 2...).
     * @return Une chaîne de caractères représentant le Data URI (en Base64) 
     * contenant le JSON et l'image SVG du token.
     */
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        _requireOwned(tokenId); 

        uint256 votedFor = tokenToCandidate[tokenId];
        string memory imageSVG;
        string memory statusText;

        if (state == VoteState.Closed && votedFor == winningCandidateId) {
            imageSVG = "<svg xmlns='http://www.w3.org/2000/svg' width='200' height='200'><rect width='200' height='200' fill='white'/><text x='50%' y='50%' dominant-baseline='middle' text-anchor='middle' font-size='20' fill='black'>Gagnant !</text></svg>";
            statusText = "Gagnant";
        } else {
            imageSVG = "<svg xmlns='http://www.w3.org/2000/svg' width='200' height='200'><rect width='200' height='200' fill='black'/><text x='50%' y='50%' dominant-baseline='middle' text-anchor='middle' font-size='20' fill='white'>Participant</text></svg>";
            statusText = "Participant";
        }

        string memory svgBase64 = Base64.encode(bytes(imageSVG));

        string memory json = string(
            abi.encodePacked(
                '{"name": "Badge de Vote #', tokenId.toString(), '", ',
                '"description": "Un badge dynamique pour le vote etudiant.", ',
                '"attributes": [{"trait_type": "Statut", "value": "', statusText, '"}], ',
                '"image": "data:image/svg+xml;base64,', svgBase64, '"}'
            )
        );

        return string(abi.encodePacked("data:application/json;base64,", Base64.encode(bytes(json))));
    }
}