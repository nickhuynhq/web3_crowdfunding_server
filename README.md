## Getting Started

Requires Node 22. The contract is `contracts/CrowdFunding.sol`.

```bash
npm install
npm run compile   # compile with Hardhat
npm test          # run the Solidity tests in contracts/CrowdFunding.t.sol
```

To deploy with Hardhat, set `SEPOLIA_RPC_URL` and `SEPOLIA_PRIVATE_KEY` as environment variables or with `npx hardhat keystore set`. Never commit a private key.

## Building the project

After any changes to the contract, run:

```bash
npm run build
# or
yarn build
```

to compile your contracts. This will also detect the [Contracts Extensions Docs](https://portal.thirdweb.com/contractkit) detected on your contract.

## Deploying Contracts

When you're ready to deploy your contracts, just run one of the following command to deploy you're contracts:

```bash
npm run deploy
# or
yarn deploy
```

## Releasing Contracts

If you want to release a version of your contracts publicly, you can use one of the followings command:

```bash
npm run release
# or
yarn release
```

## Join our Discord!

For any questions, suggestions, join our discord at [https://discord.gg/thirdweb](https://discord.gg/thirdweb).
