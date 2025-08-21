// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * BaseBoard — Onchain message board with tipping (ETH on Base).
 * Category: Social / Tipping
 * Single-file, no imports → easy Remix deploy + BaseScan verify (no flattening).
 *
 * Features:
 * - Create short text posts (anti-spam: minFee + per-address rate limit)
 * - Others can tip a post (ETH); author can withdraw tips
 * - Owner can set minFee, rateLimit, pause; fees go to owner
 * - Events for transparency
 *
 * NOTE: Demo-quality. Audit before production.
 */
contract BaseBoard {
    struct Post {
        address author;
        string  content;     // short text (e.g., up to 280 bytes)
        uint64  createdAt;
        uint256 tips;        // accumulated tips (ETH) awaiting author withdrawal
        bool    deleted_;
    }

    // ---- Admin / Params ----
    address public owner;
    bool    public paused;
    uint256 public minPostFee;       // wei required to create a post
    uint64  public rateLimitSeconds; // min seconds between posts per address
    uint256 public feesCollected;    // fees accumulated for owner

    // ---- Storage ----
    uint256 public nextId = 1;
    mapping(uint256 => Post) public posts;
    mapping(address => uint64) public lastPostAt;

    // ---- Events ----
    event OwnerChanged(address indexed oldOwner, address indexed newOwner);
    event Paused(bool status);
    event ParamsUpdated(uint256 minPostFee, uint64 rateLimitSeconds);

    event PostCreated(uint256 indexed id, address indexed author, string content);
    event PostEdited(uint256 indexed id, string newContent);
    event PostDeleted(uint256 indexed id);

    event Tipped(uint256 indexed id, address indexed from, uint256 amount);
    event TipsWithdrawn(uint256 indexed id, address indexed author, uint256 amount);
    event FeesWithdrawn(address indexed owner, uint256 amount);

    // ---- Modifiers ----
    modifier onlyOwner() {
        require(msg.sender == owner, "NOT_OWNER");
        _;
    }

    modifier notPaused() {
        require(!paused, "PAUSED");
        _;
    }

    constructor(uint256 _minPostFee, uint64 _rateLimitSeconds) {
        owner = msg.sender;
        minPostFee = _minPostFee;
        rateLimitSeconds = _rateLimitSeconds;
        emit OwnerChanged(address(0), msg.sender);
        emit ParamsUpdated(_minPostFee, _rateLimitSeconds);
    }

    // ---- Admin ----
    function setOwner(address newOwner) external onlyOwner {
        require(newOwner != address(0), "ZERO_ADDR");
        emit OwnerChanged(owner, newOwner);
        owner = newOwner;
    }

    function setPaused(bool s) external onlyOwner {
        paused = s;
        emit Paused(s);
    }

    function setParams(uint256 _minPostFee, uint64 _rateLimitSeconds) external onlyOwner {
        minPostFee = _minPostFee;
        rateLimitSeconds = _rateLimitSeconds;
        emit ParamsUpdated(_minPostFee, _rateLimitSeconds);
    }

    function withdrawFees() external onlyOwner {
        uint256 amt = feesCollected;
        require(amt > 0, "NO_FEES");
        feesCollected = 0;
        _safeSend(payable(owner), amt);
        emit FeesWithdrawn(owner, amt);
    }

    // ---- Core ----
    function createPost(string calldata content) external payable notPaused returns (uint256 id) {
        // basic anti-spam: fee + rateLimit + content length
        require(msg.value >= minPostFee, "LOW_FEE");
        uint64 nowTs = uint64(block.timestamp);
        require(nowTs - lastPostAt[msg.sender] >= rateLimitSeconds, "RATE_LIMIT");
        uint256 len = bytes(content).length;
        require(len > 0 && len <= 280, "BAD_LENGTH");

        lastPostAt[msg.sender] = nowTs;
        feesCollected += msg.value;

        id = nextId++;
        posts[id] = Post({
            author: msg.sender,
            content: content,
            createdAt: nowTs,
            tips: 0,
            deleted_: false
        });

        emit PostCreated(id, msg.sender, content);
    }

    function tip(uint256 id) external payable notPaused {
        Post storage p = posts[id];
        require(p.author != address(0), "NO_POST");
        require(!p.deleted_, "DELETED");
        require(msg.value > 0, "NO_TIP");
        p.tips += msg.value;
        emit Tipped(id, msg.sender, msg.value);
    }

    function withdrawTips(uint256 id) external {
        Post storage p = posts[id];
        require(p.author == msg.sender, "NOT_AUTHOR");
        uint256 amt = p.tips;
        require(amt > 0, "NO_TIPS");
        p.tips = 0;
        _safeSend(payable(msg.sender), amt);
        emit TipsWithdrawn(id, msg.sender, amt);
    }

    function editPost(uint256 id, string calldata newContent) external notPaused {
        Post storage p = posts[id];
        require(p.author == msg.sender, "NOT_AUTHOR");
        require(!p.deleted_, "DELETED");
        uint256 len = bytes(newContent).length;
        require(len > 0 && len <= 280, "BAD_LENGTH");
        p.content = newContent;
        emit PostEdited(id, newContent);
    }

    function deletePost(uint256 id) external notPaused {
        Post storage p = posts[id];
        require(p.author == msg.sender, "NOT_AUTHOR");
        require(!p.deleted_, "ALREADY");
        p.deleted_ = true;
        emit PostDeleted(id);
    }

    // ---- Views ----
    function postInfo(uint256 id) external view returns (
        address author,
        string memory content,
        uint64 createdAt,
        uint256 tips,
        bool deleted_
    ) {
        Post storage p = posts[id];
        require(p.author != address(0), "NO_POST");
        return (p.author, p.content, p.createdAt, p.tips, p.deleted_);
    }

    // ---- Utils ----
    function _safeSend(address payable to, uint256 value) internal {
        (bool ok, ) = to.call{value: value}("");
        require(ok, "ETH_SEND_FAIL");
    }

    receive() external payable {
        // unexpected ETH → treat as fees
        feesCollected += msg.value;
    }
}
