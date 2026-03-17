# Préface

Notre projet est divisé en deux parties :
- Le *backend* dans lequel se trouve notre *node etherum* et nos *smart contracts* déployés
- Le *frontend* qui est une application web permettant de communiquer avec la *node*.

Les contrats du *backend* sont fait en *Solidity*.
Pour cela, on a utililisé la toolchain *Foundry*.

Pour ce qui est du *frontend*, on a utilisé du HTML + JavaScript pure sans *frameworks*.
La *stylesheet* CSS provient de `jsdeliver.net`.

Ces deux parties sont déployés sur deux instances AWS différentes.

# Toolchain

- `forge` : gestionnaire de projet pour le code `solidity`
- `anvil` : serveur d'écoute pour la blockchain
- `cast`  : client pour caster des requetes sur la blockchain (appels smart contracts, regarder balance etc...)
- `chisel`: JSP
- `foundry-bench` : JSP

# Arborescence

- `./contract` contient notre code `solidity`

# Introduction

1. connexion à testnet
2. création d'un smart contract
3. connexion & activation de ce smart contract

## Expérimentation sur une blockchain en local

### Setup

Possible de telécharger une fausse blockchain en local avec des ETH

Je crée une instance EC2 AWS qui hébergera le serveur de blockchain:

```sh
# 1. Téléchargement de l'installeur
curl -L https://foundry.paradigm.xyz | bash

# 2. Recharger le path (pour que ton terminal reconnaisse la commande foundryup)
source ~/.bashrc

# 3. Installer les outils (Anvil, Forge, Cast...)
foundryup
```

### Connexion & vérification

Je lance le serveur (dans un *tmux*)

```sh
anvil --host 0.0.0.0
```

Je teste ensuite la connexion à la blockchain : 

```sh
$ curl -H "Content-Type: application/json" -X POST --data '{"jsonrpc":"2.0","method":"eth_blockNumber","params":[],"id":1}' http://16.170.138.126:8545 {"jsonrpc":"2.0","id":1,"result":"0x0"} # ça marche
```

Lors de l'exécution de la commande, le serveur affiche cette ligne: `eth_blockNumber`

# Expérimentations

### Faire une transaction

J'ai 10 utilisateurs qui ont chacun 10k ETH.

```
Available Accounts
==================

(0) 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 (10000.000000000000000000 ETH)
(1) 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 (10000.000000000000000000 ETH)
(2) 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC (10000.000000000000000000 ETH)
(3) 0x90F79bf6EB2c4f870365E785982E1f101E93b906 (10000.000000000000000000 ETH)
(4) 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 (10000.000000000000000000 ETH)
(5) 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc (10000.000000000000000000 ETH)
(6) 0x976EA74026E726554dB657fA54763abd0C3a0aa9 (10000.000000000000000000 ETH)
(7) 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 (10000.000000000000000000 ETH)
(8) 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f (10000.000000000000000000 ETH)
(9) 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 (10000.000000000000000000 ETH)
kdnvlkvsnvkl
Private Keys
==================

(0) 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
(1) 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d
(2) 0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a
(3) 0x7c852118294e51e653712a81e05800f419141751be58f605c371e15141b007a6
(4) 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a
(5) 0x8b3a350cf5c34c9194ca85829a2df0ec3153be0318b5e2d3348e872092edffba
(6) 0x92db14e403b83dfe3df233f83dfa3a0d7096f21ca9b0d6d6b8d88b2b4ec1564e
(7) 0x4bbbf85ce3377467afe5d46f804f221813b2bb87f24d81f60f1fcdbf7cbf4356
(8) 0xdbda1821b80551c9d65939329250298aa3472ba22feea921c0cf5d620ea67b97
(9) 0x2a871d0798f97d79848a013d4936a73bf4cc922c825d33c1cf7073dff6d409c6
```

Essayons de réaliser une transaction de 2 ETH de 1 à 0

```sh
cast send --private-key 0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a \
--value 56ether \
0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 \
--rpc-url http://16.170.138.126:8545
```

Observons l'argent sur les wallets

```sh
cast balance 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x90F79bf6EB2c4f870365E785982E1f101E93b906 --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x976EA74026E726554dB657fA54763abd0C3a0aa9 --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 --rpc-url http://16.170.138.126:8545 --ether
cast balance 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f --rpc-url http://16.170.138.126:8545 --ether
cast balance 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 --rpc-url http://16.170.138.126:8545 --ether
```

Inspectons la transaction

```sh
cast tx 0x25c02d5c246fe42102584e0a1ae69bafd2288e313982c4d8262940a12ede4c63 --rpc-url http://16.170.138.126:8545
```

---

# Création d'un smart contract

> **Smart contract**: Code qui tourne sur la blockchain qui est non-modifiable. Aucune validation humaine. On appelle ce code via des fonctions. Checker *OpenZepplin* sur github.

> Un smart contract est **codé en solidity**.

#### Smart contract *hello world*

```sh
$ forge init # cree le projet
$ forge build # compiler les scripts
```

```sh
$ forge script script/Counter.s.sol --rpc-url http://localhost:8545 --private-key <cle privee d un utilisateur> --broadcast # à lancer depuis le serveur
```

Produit ce résultat

```
[⠊] Compiling...
No files changed, compilation skipped
Script ran successfully.

## Setting up 1 EVM.

==========================

Chain 31337
Estimated gas price: 2.000000001 gwei
Estimated total gas used for script: 203856
Estimated amount required: 0.000407712000203856 ETH

==========================

##### anvil-hardhat
✅  [Success] Hash: 0x8e168071b8fbb8282d3d8dd194b66987c57977e33f5a921233a0ebc72db174b6
Contract Address: <adresse contrat>
Block: 2
Paid: 0.000137238817431813 ETH (156813 gas * 0.875175001 gwei)

✅ Sequence #1 on anvil-hardhat | Total Paid: 0.000137238817431813 ETH (156813 gas * avg 0.875175001 gwei)
```

Logs d'*anvil*:

```sh
$ cast call <adresse contrat> "number()" --rpc-url http://16.170.138.126:8545 # get la valeur du nombre, pas besoin de clé
0

$ cast send <adresse contrat> "increment()" --private-key <cle privee d un utilisateur> --rpc-url http://16.170.138.126:8545 # Un utilisateur appelle la fonction increment
blockHash            0x62..54d
blockNumber          3
...
to                   <adresse contrat>

$ cast call <adresse contrat> "number()" --rpc-url http://16.170.138.126:8545 # get a nouveau la valeur du nombre
1

$ cast send <adresse contrat> "setNumber(uint256)" 0x25 --private-key <cle privee d un utilisateur> --rpc-url http://16.170.138.126:8545 # Un utilisateur appelle la fonction setNumber
```

# Smart contract minimal *NFT*

##### Définition d'un NFT

- **Smart contract** : stocke les mappings (id_token -> id_user)
- **Meta données** : c'est ce qu'on va utiliser à terme dans notre système de vote. Stocké sur la blockchain (dans notre cas)
- **Média** : c'est le fichier (son, image, vidéo...) lié au NFT. Son URL est stockée dans les **meta données**. Le fichier en lui-même est souvent stocké de manière décentralisée.

##### Code minimal d'un NFT 

On utilise les fonctions de la bibliothèe *OpenZeppelin*.

```sh
$ forge install OpenZeppelin/openzeppelin-contracts
```

On crée puis push sur la blockchain

```sh
$ forge create src/MonNFT.sol:MonNFT --rpc-url http://localhost:8545 --private-key <adresse de qqn> --broadcast
```

adresse du contrat NFT: `0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512`

```sh
cast send 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512 "vote(uint256 candidateId)" 3 --private-key 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a --rpc-url http://16.170.138.126:8545 # erreur, not whitelisted
```

```sh
cast send 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512 "addToWhitelist(address voter)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --private-key 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a --rpc-url http://16.170.138.126:8545 # OK
```

```sh
cast send 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512 "vote(uint256 candidateId)" 3 --private-key 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a --rpc-url http://16.170.138.126:8545 # ça fonctionne
```

> **Problème**: tout le monde peut ajouter tout le monde dans la whitelist

> **Solution**: Définir une adresse admin OU set l'adresse du owner en tant qu'admin

On ajoute cette ligne de code dans addToWhitelist

```sol
require(msg.sender == owner, "You cannot whitelist voters");
```

On recompile et on retest : 

```sh
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "vote(uint256 candidateId)" 3 --private-key 1 --rpc-url http://16.170.138.126:8545 # erreur, not whitelisted
```

```sh
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "addToWhitelist(address voter)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --private-key 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a --rpc-url http://16.170.138.126:8545 # Ca n'est pas l'adresse du créateur, impossible de whitelist
```

```sh
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "addToWhitelist(address voter)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545 # C'est l'adresse du créateur, il a le droit de whitelist
```

```sh
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "addToWhitelist(address voter)" 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545 # C'est l'adresse du créateur, il a le droit de whitelist
```

```sh
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "vote(uint256 candidateId)" 3 --private-key 1 --rpc-url http://16.170.138.126:8545 # L'utilisateur peut maintenant voter
```

```sh
cast send 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "vote(uint256 candidateId)" 2 --private-key 0x4bbbf85ce3377467afe5d46f804f221813b2bb87f24d81f60f1fcdbf7cbf4356 --rpc-url http://16.170.138.126:8545 # L'utilisateur vote pour une adresse (publique) : 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC
```


##### Utile: Visualiser les variables publiques

```sh
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "owner()" --rpc-url http://16.170.138.126:8545

cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x90F79bf6EB2c4f870365E785982E1f101E93b906 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x976EA74026E726554dB657fA54763abd0C3a0aa9 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "whitelist(address)" 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 --rpc-url http://16.170.138.126:8545

cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x90F79bf6EB2c4f870365E785982E1f101E93b906 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x976EA74026E726554dB657fA54763abd0C3a0aa9 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f --rpc-url http://16.170.138.126:8545
cast call 0x9fE46736679d2D9a65F0992F2272dE9f3c7fa6e0 "votes(address)" 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 --rpc-url http://16.170.138.126:8545
```

#### Integrer Open Zeppelin dans le smart contract

> Open Zeppelin est un standard dans le domaine des smart contracts, on va l'utiliser pour gérer les owners, pouvoir le transférer...

On installe openzeppelin:

```sh
npm install @openzeppelin/contracts
```

Nouveau contrat : `0x5FbDB2315678afecb367f032d93F642f64180aa3`

```sh
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "owner()" --rpc-url http://16.170.138.126:8545 # retourne l'owner

cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x90F79bf6EB2c4f870365E785982E1f101E93b906 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x976EA74026E726554dB657fA54763abd0C3a0aa9 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "whitelist(address)" 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 --rpc-url http://16.170.138.126:8545

cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x90F79bf6EB2c4f870365E785982E1f101E93b906 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x976EA74026E726554dB657fA54763abd0C3a0aa9 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "votes(address)" 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 --rpc-url http://16.170.138.126:8545

cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x70997970C51812dc3A010C7d01b50e0d17dc79C8 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x90F79bf6EB2c4f870365E785982E1f101E93b906 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x9965507D1a55bcC2695C58ba16FB37d819B0A4dc --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x976EA74026E726554dB657fA54763abd0C3a0aa9 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x14dC79964da2C08b23698B3D3cc7Ca32193d9955 --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f --rpc-url http://16.170.138.126:8545
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "candidateVotes(uint256)" 0xa0Ee7A142d267C1f36714E4a8F75612F20a79720 --rpc-url http://16.170.138.126:8545
```

```sh
# Voter pour quelqu'un alors qu'on est pas dans la whitelist : ça ne marche pas StateError
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "vote(uint256 candidateId)" 3 --private-key 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a --rpc-url http://16.170.138.126:8545

# Ajout dans la whitelist depuis quelqu'un qui n'est pas owner : ça ne marche pas
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "addToWhitelist(address voter)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --private-key 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a --rpc-url http://16.170.138.126:8545


# Ajout de 4 personnes dans la whitelist depuis le owner
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "addToWhitelist(address voter)" 0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545

cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "addToWhitelist(address voter)" 0x23618e81E3f5cdF7f54C3d65f7FBc0aBf5B21E8f --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545

cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "addToWhitelist(address voter)" 0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545

cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "addToWhitelist(address voter)" 0x90F79bf6EB2c4f870365E785982E1f101E93b906 --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545


# Fermer le vote : ça ne marche pas
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "closeVote()" --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545

# Ouvrir le Vote : ça marche
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "openVote()" --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545


# Chaque utilisateur vote pour quelqu'un 

cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "vote(uint256 candidateId)" 0 --private-key 0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a --rpc-url http://16.170.138.126:8545

cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "vote(uint256 candidateId)" 1 --private-key 0x7c852118294e51e653712a81e05800f419141751be58f605c371e15141b007a6 --rpc-url http://16.170.138.126:8545

cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "vote(uint256 candidateId)" 2 --private-key 0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a --rpc-url http://16.170.138.126:8545

cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "vote(uint256 candidateId)" 2 --private-key 0xdbda1821b80551c9d65939329250298aa3472ba22feea921c0cf5d620ea67b97 --rpc-url http://16.170.138.126:8545


# Afficher les résultats du vote : ça ne marche pas
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "getWinner()" --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545

# Fermer le vote
cast send 0x5FbDB2315678afecb367f032d93F642f64180aa3 "closeVote()" --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 --rpc-url http://16.170.138.126:8545

# Afficher les résultats du vote
cast call 0x5FbDB2315678afecb367f032d93F642f64180aa3 "getWinner()(uint256,uint256)" --rpc-url http://16.170.138.126:8545
```


# Smart contract Vote + NFT dynamique

### Test en bash

#### Setup des variables d'environnement

```sh
export RPC_URL="http://16.170.138.126:8545"
export CONTRACT="0x5FC8d32690cc91D4c39d9d3abcBD16989F875707"
# adresses

export ADMIN_PUB="0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266"
export ADMIN_PRIV="0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80"

# 4 votants

export PUB_1="0x70997970C51812dc3A010C7d01b50e0d17dc79C8"
export PRIV_1="0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d"

export PUB_2="0x3C44CdDdB6a900fa2b585dd299e03d12FA4293BC"
export PRIV_2="0x5de4111afa1a4b94908f83103eb1f1706367c2e68ca870fc3fb9a804cdab365a"

export PUB_3="0x90F79bf6EB2c4f870365E785982E1f101E93b906"
export PRIV_3="0x7c852118294e51e653712a81e05800f419141751be58f605c371e15141b007a6"

export PUB_4="0x15d34AAf54267DB7D7c367839AAf71A00a2C6A65"
export PRIV_4="0x47e179ec197488593b187f80a00eb0da91f1b9d0b13f8733639f19c30a34926a"
```

#### Logique du vote

Ajout des 4 votants dans la whitelist

```sh
cast send $CONTRACT "addToWhitelist(address)" $PUB_1 --private-key $ADMIN_PRIV --rpc-url $RPC_URL
cast send $CONTRACT "addToWhitelist(address)" $PUB_2 --private-key $ADMIN_PRIV --rpc-url $RPC_URL
cast send $CONTRACT "addToWhitelist(address)" $PUB_3 --private-key $ADMIN_PRIV --rpc-url $RPC_URL
cast send $CONTRACT "addToWhitelist(address)" $PUB_4 --private-key $ADMIN_PRIV --rpc-url $RPC_URL
```

Activer le vote

```sh
cast send $CONTRACT "openVote()" --private-key $ADMIN_PRIV --rpc-url $RPC_URL
```

Votant n°1 vote pour le candidat 1 puis affiche le NFT du candidat n°1

```sh
cast send $CONTRACT "vote(uint256)" 1 --private-key $PRIV_1 --rpc-url $RPC_URL
cast call $CONTRACT "tokenURI(uint256)(string)" 1 --rpc-url $RPC_URL # b64, contient le code du svg
```

Les 3 autres votant votent aussi, le gagnant sera le candidat n°3 avec 2 voix
```sh
cast send $CONTRACT "vote(uint256)" 2 --private-key $PRIV_2 --rpc-url $RPC_URL
cast send $CONTRACT "vote(uint256)" 3 --private-key $PRIV_3 --rpc-url $RPC_URL
cast send $CONTRACT "vote(uint256)" 3 --private-key $PRIV_4 --rpc-url $RPC_URL
```

On récupère les NFT des 4 votants

```sh
cast call $CONTRACT "tokenURI(uint256)(string)" 1 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzEiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIlBhcnRpY2lwYW50In1dLCAiaW1hZ2UiOiAiZGF0YTppbWFnZS9zdmcreG1sO2Jhc2U2NCxQSE4yWnlCNGJXeHVjejBuYUhSMGNEb3ZMM2QzZHk1M015NXZjbWN2TWpBd01DOXpkbWNuSUhkcFpIUm9QU2N5TURBbklHaGxhV2RvZEQwbk1qQXdKejQ4Y21WamRDQjNhV1IwYUQwbk1qQXdKeUJvWldsbmFIUTlKekl3TUNjZ1ptbHNiRDBuWW14aFkyc25MejQ4ZEdWNGRDQjRQU2MxTUNVbklIazlKelV3SlNjZ1pHOXRhVzVoYm5RdFltRnpaV3hwYm1VOUoyMXBaR1JzWlNjZ2RHVjRkQzFoYm1Ob2IzSTlKMjFwWkdSc1pTY2dabTl1ZEMxemFYcGxQU2N5TUNjZ1ptbHNiRDBuZDJocGRHVW5QbEJoY25ScFkybHdZVzUwUEM5MFpYaDBQand2YzNablBnPT0ifQ=="

cast call $CONTRACT "tokenURI(uint256)(string)" 2 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzIiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIlBhcnRpY2lwYW50In1dLCAiaW1hZ2UiOiAiZGF0YTppbWFnZS9zdmcreG1sO2Jhc2U2NCxQSE4yWnlCNGJXeHVjejBuYUhSMGNEb3ZMM2QzZHk1M015NXZjbWN2TWpBd01DOXpkbWNuSUhkcFpIUm9QU2N5TURBbklHaGxhV2RvZEQwbk1qQXdKejQ4Y21WamRDQjNhV1IwYUQwbk1qQXdKeUJvWldsbmFIUTlKekl3TUNjZ1ptbHNiRDBuWW14aFkyc25MejQ4ZEdWNGRDQjRQU2MxTUNVbklIazlKelV3SlNjZ1pHOXRhVzVoYm5RdFltRnpaV3hwYm1VOUoyMXBaR1JzWlNjZ2RHVjRkQzFoYm1Ob2IzSTlKMjFwWkdSc1pTY2dabTl1ZEMxemFYcGxQU2N5TUNjZ1ptbHNiRDBuZDJocGRHVW5QbEJoY25ScFkybHdZVzUwUEM5MFpYaDBQand2YzNablBnPT0ifQ=="

cast call $CONTRACT "tokenURI(uint256)(string)" 3 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzMiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIlBhcnRpY2lwYW50In1dLCAiaW1hZ2UiOiAiZGF0YTppbWFnZS9zdmcreG1sO2Jhc2U2NCxQSE4yWnlCNGJXeHVjejBuYUhSMGNEb3ZMM2QzZHk1M015NXZjbWN2TWpBd01DOXpkbWNuSUhkcFpIUm9QU2N5TURBbklHaGxhV2RvZEQwbk1qQXdKejQ4Y21WamRDQjNhV1IwYUQwbk1qQXdKeUJvWldsbmFIUTlKekl3TUNjZ1ptbHNiRDBuWW14aFkyc25MejQ4ZEdWNGRDQjRQU2MxTUNVbklIazlKelV3SlNjZ1pHOXRhVzVoYm5RdFltRnpaV3hwYm1VOUoyMXBaR1JzWlNjZ2RHVjRkQzFoYm1Ob2IzSTlKMjFwWkdSc1pTY2dabTl1ZEMxemFYcGxQU2N5TUNjZ1ptbHNiRDBuZDJocGRHVW5QbEJoY25ScFkybHdZVzUwUEM5MFpYaDBQand2YzNablBnPT0ifQ=="

cast call $CONTRACT "tokenURI(uint256)(string)" 4 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzQiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIlBhcnRpY2lwYW50In1dLCAiaW1hZ2UiOiAiZGF0YTppbWFnZS9zdmcreG1sO2Jhc2U2NCxQSE4yWnlCNGJXeHVjejBuYUhSMGNEb3ZMM2QzZHk1M015NXZjbWN2TWpBd01DOXpkbWNuSUhkcFpIUm9QU2N5TURBbklHaGxhV2RvZEQwbk1qQXdKejQ4Y21WamRDQjNhV1IwYUQwbk1qQXdKeUJvWldsbmFIUTlKekl3TUNjZ1ptbHNiRDBuWW14aFkyc25MejQ4ZEdWNGRDQjRQU2MxTUNVbklIazlKelV3SlNjZ1pHOXRhVzVoYm5RdFltRnpaV3hwYm1VOUoyMXBaR1JzWlNjZ2RHVjRkQzFoYm1Ob2IzSTlKMjFwWkdSc1pTY2dabTl1ZEMxemFYcGxQU2N5TUNjZ1ptbHNiRDBuZDJocGRHVW5QbEJoY25ScFkybHdZVzUwUEM5MFpYaDBQand2YzNablBnPT0ifQ=="
```

On ferme ensuite le vote

```sh
cast send $CONTRACT "closeVote()" --private-key $ADMIN_PRIV --rpc-url $RPC_URL
```

On récupère à nouveau les 3 NFTs:

```sh
cast call $CONTRACT "tokenURI(uint256)(string)" 1 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzEiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIlBhcnRpY2lwYW50In1dLCAiaW1hZ2UiOiAiZGF0YTppbWFnZS9zdmcreG1sO2Jhc2U2NCxQSE4yWnlCNGJXeHVjejBuYUhSMGNEb3ZMM2QzZHk1M015NXZjbWN2TWpBd01DOXpkbWNuSUhkcFpIUm9QU2N5TURBbklHaGxhV2RvZEQwbk1qQXdKejQ4Y21WamRDQjNhV1IwYUQwbk1qQXdKeUJvWldsbmFIUTlKekl3TUNjZ1ptbHNiRDBuWW14aFkyc25MejQ4ZEdWNGRDQjRQU2MxTUNVbklIazlKelV3SlNjZ1pHOXRhVzVoYm5RdFltRnpaV3hwYm1VOUoyMXBaR1JzWlNjZ2RHVjRkQzFoYm1Ob2IzSTlKMjFwWkdSc1pTY2dabTl1ZEMxemFYcGxQU2N5TUNjZ1ptbHNiRDBuZDJocGRHVW5QbEJoY25ScFkybHdZVzUwUEM5MFpYaDBQand2YzNablBnPT0ifQ=="

cast call $CONTRACT "tokenURI(uint256)(string)" 2 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzIiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIlBhcnRpY2lwYW50In1dLCAiaW1hZ2UiOiAiZGF0YTppbWFnZS9zdmcreG1sO2Jhc2U2NCxQSE4yWnlCNGJXeHVjejBuYUhSMGNEb3ZMM2QzZHk1M015NXZjbWN2TWpBd01DOXpkbWNuSUhkcFpIUm9QU2N5TURBbklHaGxhV2RvZEQwbk1qQXdKejQ4Y21WamRDQjNhV1IwYUQwbk1qQXdKeUJvWldsbmFIUTlKekl3TUNjZ1ptbHNiRDBuWW14aFkyc25MejQ4ZEdWNGRDQjRQU2MxTUNVbklIazlKelV3SlNjZ1pHOXRhVzVoYm5RdFltRnpaV3hwYm1VOUoyMXBaR1JzWlNjZ2RHVjRkQzFoYm1Ob2IzSTlKMjFwWkdSc1pTY2dabTl1ZEMxemFYcGxQU2N5TUNjZ1ptbHNiRDBuZDJocGRHVW5QbEJoY25ScFkybHdZVzUwUEM5MFpYaDBQand2YzNablBnPT0ifQ=="

cast call $CONTRACT "tokenURI(uint256)(string)" 3 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzMiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIkdhZ25hbnQifV0sICJpbWFnZSI6ICJkYXRhOmltYWdlL3N2Zyt4bWw7YmFzZTY0LFBITjJaeUI0Yld4dWN6MG5hSFIwY0RvdkwzZDNkeTUzTXk1dmNtY3ZNakF3TUM5emRtY25JSGRwWkhSb1BTY3lNREFuSUdobGFXZG9kRDBuTWpBd0p6NDhjbVZqZENCM2FXUjBhRDBuTWpBd0p5Qm9aV2xuYUhROUp6SXdNQ2NnWm1sc2JEMG5kMmhwZEdVbkx6NDhkR1Y0ZENCNFBTYzFNQ1VuSUhrOUp6VXdKU2NnWkc5dGFXNWhiblF0WW1GelpXeHBibVU5SjIxcFpHUnNaU2NnZEdWNGRDMWhibU5vYjNJOUoyMXBaR1JzWlNjZ1ptOXVkQzF6YVhwbFBTY3lNQ2NnWm1sc2JEMG5ZbXhoWTJzblBrZGhaMjVoYm5RZ0lUd3ZkR1Y0ZEQ0OEwzTjJaejQ9In0="

cast call $CONTRACT "tokenURI(uint256)(string)" 4 --rpc-url $RPC_URL
"data:application/json;base64,eyJuYW1lIjogIkJhZGdlIGRlIFZvdGUgIzQiLCAiZGVzY3JpcHRpb24iOiAiVW4gYmFkZ2UgZHluYW1pcXVlIHBvdXIgbGUgdm90ZSBldHVkaWFudC4iLCAiYXR0cmlidXRlcyI6IFt7InRyYWl0X3R5cGUiOiAiU3RhdHV0IiwgInZhbHVlIjogIkdhZ25hbnQifV0sICJpbWFnZSI6ICJkYXRhOmltYWdlL3N2Zyt4bWw7YmFzZTY0LFBITjJaeUI0Yld4dWN6MG5hSFIwY0RvdkwzZDNkeTUzTXk1dmNtY3ZNakF3TUM5emRtY25JSGRwWkhSb1BTY3lNREFuSUdobGFXZG9kRDBuTWpBd0p6NDhjbVZqZENCM2FXUjBhRDBuTWpBd0p5Qm9aV2xuYUhROUp6SXdNQ2NnWm1sc2JEMG5kMmhwZEdVbkx6NDhkR1Y0ZENCNFBTYzFNQ1VuSUhrOUp6VXdKU2NnWkc5dGFXNWhiblF0WW1GelpXeHBibVU5SjIxcFpHUnNaU2NnZEdWNGRDMWhibU5vYjNJOUoyMXBaR1JzWlNjZ1ptOXVkQzF6YVhwbFBTY3lNQ2NnWm1sc2JEMG5ZbXhoWTJzblBrZGhaMjVoYm5RZ0lUd3ZkR1Y0ZEQ0OEwzTjJaejQ9In0="
```

> On remarque que le NFT des votants 3 et 4 a été modifié (il finit par `0` alors qu'il finissait par `Q` auparavant). C'est parce qu'ils ont votés pour le gagnant du vote. Les deux autres NFTs n'ont pas été modifiés.

# Développement de l'application web3

## Ajouter les wallets

### Upgrade vers HTTPS

Connexion du wallet à l'application, il faut utiliser HTTPS. On va donc mettre en place un système de certificat

Création du certificat

```sh
openssl req -x509 -newkey rsa:4096 -keyout key.pem -out cert.pem -sha256 -days 365 -nodes -subj "/CN=ec2-13-62-193-0.eu-north-1.compute.amazonaws.com"
```

On ajoute le réseau blockchain sur les paramètres du wallet brave

![alt text](image.png)

Cependant l'url du réseau doit être en https. Alors je crée un tunnel entre l'instance AWS et mon ordinateur afin de pouvoir utiliser une adresse localhost (considéré comme safe par brave wallet):

```sh
ssh -i /home/pc/Prog/cloud/keypairs/keypair-blockchain.pem -L 8545:127.0.0.1:8545 ubuntu@16.170.138.126
```

Ca fonctionne, le wallet est bien reconnu !

### Ajouter le wallet de l'admin

On importe simplement à partir de la clé privée de l'administrateur

![alt text](image-1.png)