# 🎓 Coin Smart Contract

Coin smart contracts written in Sui Move that demonstrate how to create and manage custom fungible tokens (coins) on the Sui blockchain with basic token model and an advanced, enterprise-grade model with enhanced security and features.

## Smart Contracts

1. **kampus_coin**: A simple, straightforward token implementation. It provides the core functionalities of a standard coin, including creation, minting, and burning, controlled by a single TreasuryCap object.

2. **advanced_kampus_coin**: Robust and feature-rich token that introduces key concepts like access control, Minting Toggle, Total Supply Tracking, Batch Minting, Events, and Coin Operations.

## Information

### V1.0

Package ID: 0xc79b9a540481e63ca8f10d26259ef75507f208bc10bec95370dcb8e68ca5db74
Module Name: kampus_coin
Treasury Cap ID: 0x1ae360b519bc8a8580bc7eaf56d95dd8a02919540a09486cc82147c4ee3ece02
Recipient Address: 0x5ab146a3f6e3c54dadc52dba0bba39434ae21c7791587cbce7c5d516c487a1b0

### V1.1

Package ID: 0x470d6c7b4923e52e07dd7dc7398039b21f9893096ba23161c044c7730d59f592
Module Name: kampus_coin
Treasury Cap ID: 0x6d8cb965eda190bc74ae54fad5e3c1f220ff15ea2c7bd40bcd464532b1506ce5
Recipient Address: 0x5ab146a3f6e3c54dadc52dba0bba39434ae21c7791587cbce7c5d516c487a1b0

## Build

```bash
sui move build
```

## Publish

```bash
sui client publish --gas-budget 20000000
```

## 📝 Usage

```bash
# Cek objects yang dimiliki (termasuk TreasuryCap)
sui client objects

# Mint 1000 KAMPUS token
sui client call \
  --package <PACKAGE_ID> \
  --module kampus_coin \
  --function mint \
  --args <TREASURY_CAP_ID> 1000000000000 <RECIPIENT_ADDRESS> \
  --gas-budget 10000000

# Cek balance recipient
sui client balance <RECIPIENT_ADDRESS>
```

## Query

```bash
sui client call \
 --package 0x470d6c7b4923e52e07dd7dc7398039b21f9893096ba23161c044c7730d59f592 \
 --module kampus_coin \
 --function mint \
 --args 0x6d8cb965eda190bc74ae54fad5e3c1f220ff15ea2c7bd40bcd464532b1506ce5 1000000000000 0x5ab146a3f6e3c54dadc52dba0bba39434ae21c7791587cbce7c5d516c487a1b0 \
 --gas-budget 5000000
```
