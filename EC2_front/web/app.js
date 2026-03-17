// --- CONFIGURATION ---
// Remplacer par l'adressed du smart contract
const CONTRACT_ADDRESS = "0x99bbA657f2BbC93c02D617f8bA121cB8Fc104Acf"; 

// ABI généré par Foundry (dans out/Voting.sol/Voting.json)
const CONTRACT_ABI = [
  "constructor()",
  "error ERC721IncorrectOwner(address sender, uint256 tokenId, address owner)",
  "error ERC721InsufficientApproval(address operator, uint256 tokenId)",
  "error ERC721InvalidApprover(address approver)",
  "error ERC721InvalidOperator(address operator)",
  "error ERC721InvalidOwner(address owner)",
  "error ERC721InvalidReceiver(address receiver)",
  "error ERC721InvalidSender(address sender)",
  "error ERC721NonexistentToken(uint256 tokenId)",
  "error OwnableInvalidOwner(address owner)",
  "error OwnableUnauthorizedAccount(address account)",
  "event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId)",
  "event ApprovalForAll(address indexed owner, address indexed operator, bool approved)",
  "event OwnershipTransferred(address indexed previousOwner, address indexed newOwner)",
  "event Transfer(address indexed from, address indexed to, uint256 indexed tokenId)",
  "function addToWhitelist(address voter)",
  "function clearWhitelist(address[] calldata users)",
  "function approve(address to, uint256 tokenId)",
  "function balanceOf(address owner) view returns (uint256)",
  "function candidateVotes(uint256) view returns (uint256)",
  "function closeVote()",
  "function getApproved(uint256 tokenId) view returns (address)",
  "function isApprovedForAll(address owner, address operator) view returns (bool)",
  "function maxVotes() view returns (uint256)",
  "function name() view returns (string)",
  "function openVote()",
  "function owner() view returns (address)",
  "function ownerOf(uint256 tokenId) view returns (address)",
  "function renounceOwnership()",
  "function safeTransferFrom(address from, address to, uint256 tokenId)",
  "function safeTransferFrom(address from, address to, uint256 tokenId, bytes data)",
  "function setApprovalForAll(address operator, bool approved)",
  "function state() view returns (uint8)",
  "function supportsInterface(bytes4 interfaceId) view returns (bool)",
  "function symbol() view returns (string)",
  "function tokenToCandidate(uint256) view returns (uint256)",
  "function tokenURI(uint256 tokenId) view returns (string)",
  "function transferFrom(address from, address to, uint256 tokenId)",
  "function transferOwnership(address newOwner)",
  "function vote(uint256 candidateId)",
  "function votes(address) view returns (uint256)",
  "function whitelist(address) view returns (bool)",
  "function winningCandidateId() view returns (uint256)"
];

let provider, signer, contract, userAddress;

// Constantes d'états
const STATES = { 0: "Enregistrement", 1: "Vote Ouvert", 2: "Vote Clos" };

// On charge l'historique de la whitelist stocké dans le navigateur de l'admin
let localWhitelist = JSON.parse(localStorage.getItem('dapp_whitelist')) || [];

// --- INITIALISATION ---
document.getElementById('connectBtn').addEventListener('click', async () => {
    if (window.ethereum) {
        try {
            // Connexion au wallet (Brave injecte window.ethereum)
            provider = new ethers.BrowserProvider(window.ethereum);
            await provider.send("eth_requestAccounts", []);
            signer = await provider.getSigner();
            userAddress = await signer.getAddress();
            
            // Initialisation du contrat
            contract = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, signer);
            
            // Mise à jour de l'UI
            document.getElementById('connectBtn').innerText = `Connecté: ${userAddress.substring(0,6)}...`;
            document.getElementById('appContent').style.display = 'block';
            
            await loadAppData();
        } catch (error) {
            console.error("Erreur de connexion :", error);
            alert("Erreur lors de la connexion au wallet.");
        }
    } else {
        alert("Brave Wallet ou MetaMask n'est pas détecté !");
    }
});

// --- CHARGEMENT DES DONNÉES ---
async function loadAppData() {
    // 1. Récupérer l'état actuel du vote (On le convertit en Number pour faciliter les comparaisons)
    const stateCode = Number(await contract.state());
    document.getElementById('voteStateDisplay').innerText = STATES[stateCode];

    // 2. Gérer le panneau Admin et l'état des boutons
    const owner = await contract.owner();
    if (userAddress.toLowerCase() === owner.toLowerCase()) {
        document.getElementById('adminPanel').style.display = 'block';
        updateWhitelistDisplay();
        
        // On cible les boutons
        const openBtn = document.getElementById('openVoteBtn');
        const closeBtn = document.getElementById('closeVoteBtn');
        const whitelistBtn = document.getElementById('addWhitelistBtn');
        const whitelistInput = document.getElementById('whitelistAddress');

        // Logique de grisage (disabled) selon l'état
        if (stateCode === 0) { // Enregistrement
            openBtn.disabled = false;
            whitelistBtn.disabled = false;
            whitelistInput.disabled = false;
            closeBtn.disabled = true; // On grise Clôturer
        } else if (stateCode === 1) { // Vote Ouvert
            openBtn.disabled = true; // On grise Ouvrir
            whitelistBtn.disabled = true; // On grise Whitelist (trop tard pour s'inscrire)
            whitelistInput.disabled = true;
            closeBtn.disabled = false;
        } else { // Vote Clos (stateCode === 2)
            openBtn.disabled = true;
            whitelistBtn.disabled = true;
            whitelistInput.disabled = true;
            closeBtn.disabled = true;
        }
    }

    // 3. Charger les candidats depuis le JSON
    const response = await fetch('candidates.json');
    const candidates = await response.json();
    
    // 4. Vérifier si l'utilisateur a déjà voté
    const votedFor = await contract.votes(userAddress);
    
    if (votedFor > 0) {
        // A déjà voté : on cherche son NFT
        await loadUserNFT();
    } else if (stateCode === 1) { 
        // N'a pas voté et vote ouvert : on affiche les boutons de vote
        renderCandidates(candidates);
    } else if (stateCode === 0) {
        document.getElementById('candidatesRow').innerHTML = "<p class='text-center text-muted'>Le vote n'est pas encore ouvert.</p>";
    } else {
        document.getElementById('candidatesRow').innerHTML = "<p class='text-center text-danger'>Le vote est terminé.</p>";
    }
}

// --- AFFICHAGE DES CANDIDATS ---
function renderCandidates(candidates) {
    const row = document.getElementById('candidatesRow');
    row.innerHTML = '';
    
    candidates.forEach(c => {
        const col = document.createElement('div');
        col.className = 'col-md-4 mb-3';
        col.innerHTML = `
            <div class="card h-100 shadow-sm">
                <div class="card-body text-center">
                    <h5 class="card-title">${c.name}</h5>
                    <p class="card-text text-muted">${c.description}</p>
                    <button class="btn btn-primary w-100" onclick="castVote(${c.id})">Voter</button>
                </div>
            </div>
        `;
        row.appendChild(col);
    });
}

// --- ACTIONS UTILISATEUR ET ADMIN ---

// L'utilisateur vote
window.castVote = async (id) => {
    try {
        const tx = await contract.vote(id);
        alert("Transaction envoyée. En attente de validation...");
        await tx.wait(); // Attend que la blockchain valide
        alert("Vote confirmé ! Votre NFT est généré.");
        location.reload(); // On rafraîchit la page pour voir le NFT
    } catch (error) {
        if (error.code === "ACTION_REJECTED") {
            console.log("Transaction annulée par l'utilisateur.");
        } else {
            console.error(error);
            alert("Erreur: Vérifiez que vous êtes sur la whitelist et que vous n'avez pas déjà voté.");
        }
    }
};

// Récupérer et afficher le NFT on-chain
async function loadUserNFT() {
    document.getElementById('candidatesRow').style.display = 'none';
    document.getElementById('nftSection').style.display = 'block';

    // Astuce: On cherche l'événement "Transfer" qui a envoyé un NFT à l'utilisateur pour trouver son Token ID
    const filter = contract.filters.Transfer(null, userAddress);
    const events = await contract.queryFilter(filter);
    
    if (events.length > 0) {
        const tokenId = events[0].args[2]; // Le 3eme argument est le tokenId
        const tokenURI = await contract.tokenURI(tokenId);
        
        // Le tokenURI est en Base64. On récupère la partie après la virgule et on décode le JSON
        const jsonBase64 = tokenURI.split(',')[1];
        const metadata = JSON.parse(atob(jsonBase64));
        
        // L'image dans le JSON est aussi en Base64, on peut l'injecter directement dans la balise img !
        document.getElementById('nftImage').src = metadata.image;
    }
}

// Mettre à jour l'affichage de la whitelist pour l'Admin
async function updateWhitelistDisplay() {
    const list = document.getElementById('whitelistDisplay');
    list.innerHTML = ''; // On vide la liste

    if (localWhitelist.length === 0) {
        list.innerHTML = "<li class='list-group-item text-muted text-center'>Aucune adresse mémorisée.</li>";
        return;
    }

    // On boucle sur toutes les adresses sauvegardées
    for (let addr of localWhitelist) {
        // On demande à la blockchain si cette adresse a voté (> 0)
        const votedFor = await contract.votes(addr);
        const hasVoted = votedFor > 0;

        // On génère le voyant (badge Bootstrap)
        const statusBadge = hasVoted 
            ? `<span class="badge bg-success rounded-pill">🟢 A voté</span>` 
            : `<span class="badge bg-warning text-dark rounded-pill">🟡 En attente</span>`;

        // On ajoute la ligne à l'HTML
        list.innerHTML += `
            <li class="list-group-item d-flex justify-content-between align-items-center">
                <span class="font-monospace">${addr.substring(0,6)}...${addr.substring(38)}</span>
                ${statusBadge}
            </li>
        `;
    }
}

// Fonction pour nettoyer la mémoire locale si besoin
window.clearLocalWhitelist = () => {
    if(confirm("Effacer l'historique d'affichage local ? (Ça ne retire pas les droits sur la blockchain)")) {
        localWhitelist = [];
        localStorage.removeItem('dapp_whitelist');
        updateWhitelistDisplay();
    }
};

// Admin: Ajouter à la Whitelist
document.getElementById('addWhitelistBtn').addEventListener('click', async () => {
    const addr = document.getElementById('whitelistAddress').value.trim(); // .trim() enlève les espaces inutiles

    // 1. Vérification que l'adresse est valide
    if (!addr || !ethers.isAddress(addr)) {
        alert("Veuillez entrer une adresse Ethereum valide (ex: 0x...).");
        return; // On arrête tout, on n'envoie pas à la blockchain
    }

    try {
        const tx = await contract.addToWhitelist(addr);
        await tx.wait();
        alert("Adresse ajoutée à la whitelist avec succès !");
        // --- Ajout dans la whitelist locale ---
        if (!localWhitelist.includes(addr)) {
            localWhitelist.push(addr);
            localStorage.setItem('dapp_whitelist', JSON.stringify(localWhitelist));
            updateWhitelistDisplay(); // On met à jour l'affichage
        }
        // --------------------
        document.getElementById('whitelistAddress').value = ""; // On vide le champ proprement
    } catch (error) {
        if (error.code === "ACTION_REJECTED") {
            console.log("Ajout annulé par l'administrateur.");
        } else {
            console.error("Erreur lors de l'ajout :", error);
            alert("Erreur : L'adresse est peut-être déjà whitelistée.");
        }
    }
});

// Admin: Ouvrir le vote
document.getElementById('openVoteBtn').addEventListener('click', async () => {
    try {
        const tx = await contract.openVote();
        await tx.wait();
        location.reload();
    } catch (error) {
        if (error.code === "ACTION_REJECTED") {
            console.log("Ouverture annulée par l'administrateur.");
        } else {
            console.error("Erreur lors de l'ouverture :", error);
        }
    }
});

// Admin: Fermer le vote
document.getElementById('closeVoteBtn').addEventListener('click', async () => {
    try {
        const tx = await contract.closeVote();
        await tx.wait();
        location.reload();
    } catch (error) {
        if (error.code === "ACTION_REJECTED") {
            console.log("Clôture annulée par l'administrateur.");
        } else {
            console.error("Erreur lors de la clôture :", error);
        }
    }
});


// Admin: Vider la Whitelist
document.getElementById('clearWhitelistBtn').addEventListener('click', async () => {
    if (localWhitelist.length === 0) {
        alert("La liste locale est vide, rien à synchroniser.");
        return;
    }

    if (confirm("Voulez-vous révoquer les droits de ces " + localWhitelist.length + " adresses sur la blockchain ? Une trop grande supression, peut dépasser la limite de Gas.")) {
        try {
            const tx = await contract.clearWhitelist(localWhitelist);
            alert("Transaction envoyée... en attente de validation.");
            await tx.wait();
            
            // Une fois validé on-chain, on vide aussi le local
            localWhitelist = [];
            localStorage.removeItem('dapp_whitelist');
            updateWhitelistDisplay();
            alert("Whitelist vidée avec succès !");
        } catch (error) {
            console.error(error);
            alert("Erreur lors de la révocation.");
        }
    }
});

// Admin: Transférer l'Admin (Fonction native de Ownable.sol)
document.getElementById('transferOwnershipBtn').addEventListener('click', async () => {
    const newOwner = document.getElementById('newOwnerAddress').value.trim();
    
    if (!ethers.isAddress(newOwner)) {
        alert("Veuillez entrer une adresse valide.");
        return;
    }

    if (confirm("⚠️ ATTENTION : Vous allez perdre définitivement vos droits d'administrateur au profit de " + newOwner + ". Continuer ?")) {
        try {
            const tx = await contract.transferOwnership(newOwner);
            await tx.wait();
            alert("Propriété transférée ! La page va se recharger.");
            location.reload();
        } catch (error) {
            console.error(error);
            alert("Erreur : Seul l'owner actuel peut transférer la propriété.");
        }
    }
});