# 🖼️ NFT Collection (Foundry + OpenZeppelin)
## 📌 Overview

This repository contains two **ERC721 NFT implementations** built with **Solidity** and **Foundry**:

1. **BasicNft** – a minimal ERC721 contract with manually assigned token URIs
2. **MoodNft** – a fully on-chain dynamic NFT whose metadata and image change based on an internal **mood state**

The project also includes:

* **Unit tests**
* **Integration tests**
* **Deployment & interaction scripts**

All contracts are built on top of **OpenZeppelin** standards.

---

## 🧱 Tech Stack

* Solidity `^0.8.30`
* Foundry (Forge, Anvil)
* OpenZeppelin ERC721
* Base64-encoded on-chain metadata
* SVG-based NFT images

---

## 📂 Project Structure

```
.
├── script/
│   ├── DeployBasicNft.s.sol
│   ├── DeployMoodNft.s.sol
│   └── Interactions.s.sol
│
├── src/
│   ├── BasicNft.sol
│   └── MoodNft.sol
│
├── test/
│   ├── unit/
│   │   └── MoodNftTest.t.sol
│   └── integration/
│       ├── BasicNftTest.t.sol
│       └── MoodNftIntegrationTest.t.sol
│
└── README.md
```

---

## 🐶 Contract: `BasicNft.sol`

### 🎯 Purpose

`BasicNft` is a **minimal ERC721 implementation** designed to demonstrate:

* NFT minting
* Token ID management
* Manual token URI storage

It is ideal as a **learning example** or a foundation for more advanced NFTs.

---

### 🔑 Key Characteristics

* Inherits from `ERC721`
* Uses an internal token counter
* Stores token URIs in a mapping

```solidity
mapping(uint256 => string) private sTokenIdToUri;
```

---

### 🧩 Minting

```solidity
function mintNft(string memory _tokenUri) public
```

Behavior:

1. Assigns a URI to the current token ID
2. Safely mints the NFT to `msg.sender`
3. Increments the token counter

---

### 🌐 Metadata

```solidity
function tokenURI(uint256 tokenId) public view override returns (string memory)
```

* Returns the stored URI for each token
* Metadata is **off-chain** (e.g., IPFS / Arweave)

---

## 😊 Contract: `MoodNft.sol`

### 🎯 Purpose

`MoodNft` is a **dynamic, fully on-chain NFT** whose metadata and image change depending on the NFT’s **mood**.

This contract demonstrates:

* Dynamic NFTs
* On-chain Base64-encoded metadata
* SVG-based images stored as URIs

---

### 🔐 Mood System

```solidity
enum Mood {
    HAPPY,
    SAD
}
```

Each token has a mood stored in:

```solidity
mapping(uint256 => Mood) private sTokenIdToMood;
```

---

### 🧩 Minting

```solidity
function mintNft() public
```

* Mints a new NFT to the caller
* Sets the initial mood to `HAPPY`

---

### 🔄 Flipping Mood

```solidity
function flipMood(uint256 tokenId) public
```

Rules:

* Only the **owner** of the NFT can flip its mood
* Reverts with a custom error if called by a non-owner

```solidity
error MoodNft__CantFlipMoodIfNotOwner();
```

Mood logic:

* `HAPPY → SAD`
* `SAD → HAPPY`

---

### 🖼️ On-Chain Metadata (`tokenURI`)

The metadata is generated **entirely on-chain** and Base64-encoded:

```solidity
data:application/json;base64,...
```

Includes:

* Name
* Description
* Attributes
* SVG image (happy or sad)

The image changes dynamically depending on the token’s mood.

---

### 🧠 Base URI Override

```solidity
function _baseURI() internal pure override returns (string memory)
```

Returns:

```
data:application/json;base64,
```

This enables fully on-chain metadata without relying on external storage.

---

## 🧪 Testing Strategy

### Unit Tests

* Focused on **MoodNft internal logic**
* Mood initialization
* Mood flipping
* Access control

📁 `test/unit/MoodNftTest.t.sol`

---

### Integration Tests

* NFT minting
* Token ownership
* Metadata correctness
* End-to-end flows

📁 `test/integration/`

* `BasicNftTest.t.sol`
* `MoodNftIntegrationTest.t.sol`

---

## 📜 Scripts

### 🚀 Deployment Scripts

* `DeployBasicNft.s.sol`
* `DeployMoodNft.s.sol`

Used to deploy contracts on:

* Local Anvil
* Testnets
* Mainnet (with proper configuration)

---

### 🔁 Interaction Script

* `Interactions.s.sol`

Used for:

* Minting NFTs
* Flipping moods
* Manual contract interaction

---

## ▶️ Running the Project

### Install dependencies

```bash
forge install
```

### Run all tests

```bash
forge test
```

### Run verbose tests

```bash
forge test -vvv
```

### Deploy locally

```bash
anvil
forge script script/DeployBasicNft.s.sol --rpc-url http://localhost:8545 --broadcast
```

---

## 🔐 Security & Best Practices

* Uses OpenZeppelin ERC721 standard
* Custom errors for gas efficiency
* Safe minting with `_safeMint`
* Clear separation between unit and integration tests
