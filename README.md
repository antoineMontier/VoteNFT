# Projet Blockchain

Voici une description des différents fichiers et dossiers de notre projet blockchain.

## Fichiers

- [Threat model](threat_model.md)
- [Vidéo de démonstration](https://youtu.be/Vhnsc6JkcdA) ([fichier contenant le lien](link_video_ytb.txt))
- [Whitepaper](whitepaper.pdf)
- [Fichier détaillant nos recherches et notre manière de travailler](workflow/README.md)

## Dossiers

1. [Fichier détaillant l'aborescence de l'EC2 contenant le noeud `anvil` (*backend*)](./EC2_back/arborescence.md)

2. [Fichier détaillant l'aborescence de l'EC2 contenant le *frontend*](./EC2_front/arborescence.md)










# Systeme de Vote Etudiant Decentralise (DApp)

Projet de systeme de vote securise reposant sur la blockchain Ethereum, incluant la gestion d'une liste blanche (Whitelist) et l'emission de NFTs dynamiques 100% On-Chain.

## Vue d'ensemble

Cette application permet d'organiser des elections transparentes et inviolables. L'architecture est repartie sur deux instances AWS (EC2) pour isoler le serveur web du noeud de calcul blockchain.

### Stack Technique

  - Smart Contracts : Solidity (^0.8.20) avec la bibliotheque OpenZeppelin.
  - Backend : Noeud Ethereum local via Anvil (Foundry) heberge sur AWS EC2.
  - Frontend : HTML/JavaScript pur (Vanille), sans framework, pour une empreinte minimale.
  - Securite : Tunneling SSH chiffre pour l'acces RPC et analyse des menaces via le modele STRIDE.

-----

## Organisation du Projet

### Documentation Principale

  - [Threat Model](threat_model.md) : Analyse exhaustive des vecteurs d'attaque et des mesures de remediation (STRIDE).
  - [Workflow & Methodologie](workflow/README.md) : Details sur nos recherches, les tests unitaires (Forge) et le processus de developpement.
  - [Video de Demonstration](https://youtu.be/Vhnsc6JkcdA) : Presentation complete de l'application en fonctionnement.

### Architecture Infrastructure

L'infrastructure est divisee en deux environnements isoles sur AWS :

1.  [Backend (Blockchain)](./EC2_back/arborescence.md) : Details de l'arborescence de l'instance hebergeant le noeud Anvil et les scripts de deploiement Foundry.
2.  [Frontend (Serveur Web)](./EC2_front/arborescence.md) : Details de l'instance hebergeant le serveur Python (HTTPS) et les fichiers statiques.

-----

## Caracteristiques de Securite

  - NFTs Dynamiques : Les metadonnees et l'image SVG sont generees directement par le Smart Contract. Le visuel evolue automatiquement de "Participant" a "Gagnant" a la cloture du vote sans intervention humaine.
  - Defense en Profondeur : Le port RPC de la blockchain est masque derriere un pare-feu AWS et n'est accessible que via un tunnel SSH.
  - Gestion des Droits : Utilisation du standard Ownable d'OpenZeppelin pour une administration securisee de la Whitelist.

-----

## Installation rapide (Apercu)

1.  Demarrage du noeud : `anvil --host 0.0.0.0`
2.  Deploiement : `forge script script/Voting.s.sol --rpc-url $RPC_URL --broadcast`
3.  Acces client : Creation du tunnel SSH `-L 8545:127.0.0.1:8545` pour connexion via Brave Wallet.# VoteNFT
