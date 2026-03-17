# Threat Model - Vote + NFT Dynamique

## Présentation du système

Notre système repose sur `Voting.sol`, un smart contract ERC-721 déployé sur un noeud Anvil hébergé sur une instance EC2 AWS. Il gère la whitelist, les états du vote (`Registering`, `Voting`, `Closed`) et la génération on-chain de NFTs dynamiques selon les résultats. Toute la logique de sécurité est dans le contrat. L'interface (frontend) est servie par un second EC2 et sert uniquement à faciliter l'interaction utilisateur.

---

## 1. Ce qui est géré et bien protégé

### Double vote

Un utilisateur pourrait essayer de voter plusieurs fois. Le contrat s'en protège en vérifiant `votes[msg.sender] == 0` avant d'enregistrer le vote. Si l'adresse a déjà voté, la transaction est rejetée.

### Vote hors période

Pour éviter qu'un utilisateur vote avant l'ouverture ou après la fermeture, le contrat utilise une machine à états stricte (`Registering`, `Voting`, `Closed`) avec le modifier `EnsureState`. La fonction `vote()` n'est accessible que si l'état est `Voting`. Les états ne peuvent pas revenir en arrière.

### Modification de la whitelist par un non-admin

N'importe qui pourrait essayer d'appeler `addToWhitelist()`. On s'en protège via le modifier `onlyOwner` d'OpenZeppelin. De plus, la whitelist ne peut être modifiée que pendant la phase `Registering`. Même l'admin ne peut plus rajouter de votants une fois le vote ouvert.

### Accès direct au noeud Anvil (Infrastructure)

Par défaut, Anvil écoute sur `0.0.0.0`, ce qui exposerait le port RPC 8545 à tout internet. Pour sécuriser ça, on a fermé le port 8545 dans les règles du *Security Group AWS*. La communication avec la blockchain se fait désormais via un tunnel SSH (port 22) avec un bind local (`-L`). Le trafic est donc chiffré et le noeud est invisible de l'extérieur. Notons que communiquer via un tunnel ssh est peu pratique. Alors, il est possible d'ouvrir le traffic en supprimant la règle du *Security Group AWS*.

### Répudiation des votes

L'émission du NFT dynamique (100% on-chain) et l'événement `Transfer` généré lors du vote font office de reçu cryptographique. Un électeur ne peut pas nier avoir voté, et le système ne peut pas nier avoir pris en compte sa voix.

---

## 2. Failles connues et risques assumés (Contexte MVP)

> Le contexte du projet nous a orienté vers un MVP qui répond au besoin mais qui n'est pas infaillible. Nous avons repértorié ci-dessous les points faibles de notre application.

### Le résultat est visible en temps réel

Dans `Voting.sol`, les variables `winningCandidateId` et `candidateVotes` se mettent à jour à chaque vote et sont publiques. N'importe qui peut voir le score en direct, ce qui peut influencer les derniers votants (vote utile, abstention). Le contrat ne s'en protège pas. Pour un système en production, il faudrait masquer ces scores jusqu'à la clôture via un mécanisme de *Commit-Reveal* ou des preuves ZK (Zero-Knowledge).

### Confidentialité des votes

Le mapping `votes` est public. N'importe qui peut interroger la blockchain et savoir pour qui une adresse a voté. Même sans ça, l'historique des transactions est lisible en clair. Le secret du vote n'est donc pas garanti, ce qui expose à des risques de coercition. C'est un choix assumé, les adresses Ethereum étant de toute façon considérées comme pseudonymes.

### Vote pour un candidat fantôme

Un utilisateur peut envoyer un `candidateId` arbitrairement grand qui n'existe pas. Le contrat vérifie que l'ID est supérieur à 0, mais ne fixe pas de borne maximum. En soit, un votant qui fait ça ne peut s'en prendre qu'à lui-même : sa voix ne comptera pas pour les vrais candidats. De plus, le frontend empêche déjà cette manipulation. C'est une piste d'amélioration pour le contrat.

### Déni de service (DoS) sur la whitelist

La fonction `clearWhitelist(address[] users)` utilise une boucle `for`. Si l'admin envoie un tableau trop grand, la transaction dépassera la Block Gas Limit et échouera. C'est un risque accepté car seul l'admin a le droit d'appeler cette fonction, et le frontend affiche un avertissement clair avant la suppression.

### Sybil attack & Compromission de l'Admin

L'administrateur est un *Single Point of Failure* (SPOF). Si sa clé privée fuite, un attaquant peut manipuler la whitelist. De plus, une même personne pourrait créer plusieurs wallets et demander à être whitelistée plusieurs fois. Le contrat bloque le double vote par adresse, mais le fait qu'un utilisateur ne dispose pas de plusieurs wallets whitelistés repose entièrement sur la vigilance de l'admin.

### Certificat auto-signé (Man-in-the-Middle)

Pour que Brave Wallet accepte d'injecter `window.ethereum`, il faut du HTTPS. Faute de nom de domaine officiel pour ce MVP, le frontend utilise un certificat auto-signé. Cela affiche une alerte de sécurité sur le navigateur et expose potentiellement à une interception (MitM). C'est assumé car on fait avec les moyens du bord pour le prototype. En production, on utiliserait un vrai domaine.