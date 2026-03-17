```sh
.
├── README.md
├── ...
├── foundry.toml
├── package.json
├── script  # Fichiers de scripts permettant de déployer avec 'forge script'
│   ├── Counter.s.sol
│   ├── MonNFT.s.sol
│   ├── NFT2.s.sol
│   └── Voting.s.sol
├── src     # Fichiers sources compilable avec 'forge build'
│   ├── Counter.sol
│   ├── MonNFT.sol
│   ├── NFT2.sol
│   └── Voting.sol
└── test    # Fichiers de tests appelable avec 'forge test MonTest.t'
    ├── Counter.t.sol
    ├── NFT2.t.sol
    └── Voting.t.sol
```