🌐 Cross-Chain Rebase Token — Overview
1️⃣ Protocol Design

A system that allows users to deposit assets into a vault and receive rebase tokens that dynamically represent their underlying balance.
As time passes, the token supply adjusts to reflect accrued yield.

2️⃣ Rebase Token Mechanics

The balanceOf() value is dynamic, automatically increasing over time.

Key characteristics:

📈 Balance increases linearly with interest accrual

🔄 Rebasing occurs whenever the user interacts with the protocol, such as:

Minting

Burning

Transferring

Bridging cross-chain ✨

3️⃣ Interest Rate Model

Each user receives a personalized interest rate at the time they deposit

The protocol maintains a global interest rate

✅ Can decrease over time

❌ Cannot increase

This design rewards early adopters and encourages token growth and participation

🚧 Deployment Limitation (Arbitrum Sepolia)

Deployment to Arbitrum Sepolia was blocked because:

The Arbitrum Sepolia faucet requires mainnet ETH for bridging to acquire testnet ETH.

This restricted direct deployment on Arbitrum Sepolia during initial development.

✅ As a solution, fully simulated cross-chain behavior using local environment & Foundry tests
→ Implemented in CrossChain.t.sol

This test suite successfully simulates:

Deposits on Sepolia

Bridging to Arbitrum Sepolia

Rebasing and interest accrual across both chains

Bridging back while maintaining correct balances