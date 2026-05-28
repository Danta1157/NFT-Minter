# NFT Minter
## Overview
The project demonstrates an NFT minting dApp where anyone can mint a unique on-chain token with a custom name.

## Features
### 1. Solidity Smart Contract (BlockBaseNFT.sol)
- Inherits from OpenZeppelin's standard implementation of ERC721.
- Enforces a structural maximum cap on tokens that can be minted.
- Minting requires a small ETH payment per token (0.001 Sepolia ETH by default but modifiable by the owner). Overpayment is refunded through a low-level call function (payable(msg.sender).call).
- The user enters a name, confirms the transaction in MetaMask, and receives a unique NFT with an incremental token ID.
- The name and timestamp are stored on-chain.
- The owner can withdraw accumulated ETH from the contract at any time. To prevent common Reentrancy security flaws and Denial of Service (DoS) exploits, the application completely avoids pushing ETH automatically to addresses upon minting. Instead, funds securely accumulate inside the smart contract's state balance until the owner manually executes the withdraw() function.
  
### 2. Frontend Application (nft-minter.html)
- Displays an interactive dashboard through which users can connect their MetaMask wallet, mint tokens, transfer tokens and view all the tokens held by them
- Only the owner can view a button to withdraw stored funds
- The dApp leverages contract.queryFilter to index past block logs for the Minted event. It parses the chain history, reverses the chronological array to capture fresh activity first, resolves blocks synchronously to convert historical timestamps into human-readable local dates, and displays a live gallery of the 10 recent mints across all addresses.

## Deployment and Setup Guide
### Prerequisites
- Web browser with MetaMask extension installed.
- Some Sepolia Testnet ETH.

### Running the dApp
1. Ensure your MetaMask wallet is connected and toggled to the Sepolia Test Network.
2. Open the nft-minter.html file inside your browser.
3. Click **Connect MetaMask** to authenticate your account and interact with the interface.
