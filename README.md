# 🛡️ Anti-Spam Tip Contract (Base Network)

## 🎯 Project Motivation

This contract is designed to **prevent spam** and prove **real user activity** in the **Base Builder Quest**.
Instead of deploying meaningless contracts, this project demonstrates a **useful application (anti-spam + tipping)** that adds value.

---

## 📜 Contract Address
Two contracts deployed: the first one creat post cost: 0.00005 ETH and the second one creat post cost: 0.000005 ETH

* **Contract Address: 0x49FC7B8f9Df928E4ac94D535102b003a17C66Cc0
* **BaseScan Link:https://basescan.org/address/0x49fc7b8f9df928e4ac94d535102b003a17c66cc0#code
* creat post cost: 0.00005 ETH

* **Contract Address: 0x22Eac1C67C2652b6BA8e500fDfa7e8305b7F4De6
* **BaseScan Link: https://basescan.org/address/0x22eac1c67c2652b6ba8e500fdfa7e8305b7f4de6#writeContract
* creat post cost: 0.000005 ETH

---

## ⚙️ How It Works

### 🔹 1. createPost

Users can create a new post by paying a **minimum fee (minPostFee)**.

* Anti-spam: Users must wait at least `rateLimitSeconds` before creating another post.

### 🔹 2. tip

Other users can **tip a post** by sending ETH.

* Tips are stored for the post creator.

### 🔹 3. withdrawTips

Post creators can **withdraw their earned tips** at any time.

---

## 🛠️ Parameters

* **minPostFee:** The minimum ETH required to create a post (e.g., 0.001 ETH).
* **rateLimitSeconds:** Minimum time between two posts from the same user (e.g., 60 seconds).

---

## 📡 Events

For transparency and tracking, the contract emits these events:

* `PostCreated(address indexed user, uint256 indexed postId, string content)`
* `Tipped(address indexed from, uint256 indexed postId, uint256 amount)`
* `Withdrawn(address indexed user, uint256 amount)`

---

