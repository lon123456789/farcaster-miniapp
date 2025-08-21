# 🛡️ Anti-Spam Tip Contract (Base Network)

## 🎯 Project Motivation

This contract is designed to **prevent spam** and prove **real user activity** in the **Base Builder Quest**.
Instead of deploying meaningless contracts, this project demonstrates a **useful application (anti-spam + tipping)** that adds value.

---

## 📜 Contract Address

* **Contract Address:
* **BaseScan Link:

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

