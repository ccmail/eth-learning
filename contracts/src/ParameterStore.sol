pragma solidity ^0.8.20;

import {AccessRoles} from "./AccessRoles.sol";

contract ParameterStore is AccessRoles {
    // Risk parameters
    uint256 public maxSlippageBps; // e.g., 50 = 0.50%
    uint256 public perTxLimit;     // per-transaction notional limit (quote currency units)
    uint256 public dailyLimit;     // daily notional limit

    bool public paused;

    // Whitelists
    mapping(address => bool) public aggregatorWhitelist;
    // token pair whitelist (tokenIn, tokenOut) => allowed
    mapping(bytes32 => bool) public pairWhitelist;

    event MaxSlippageUpdated(uint256 bps);
    event PerTxLimitUpdated(uint256 limit);
    event DailyLimitUpdated(uint256 limit);
    event Paused(address indexed account);
    event Unpaused(address indexed account);
    event AggregatorWhitelistUpdated(address indexed agg, bool allowed);
    event PairWhitelistUpdated(address indexed tokenIn, address indexed tokenOut, bool allowed);

    modifier notPaused() {
        require(!paused, "PAUSED");
        _;
    }

    function setMaxSlippageBps(uint256 bps) external onlyRole(OWNER_ROLE) {
        require(bps <= 10_000, "BPS_OOB");
        maxSlippageBps = bps;
        emit MaxSlippageUpdated(bps);
    }

    function setPerTxLimit(uint256 limit) external onlyRole(OWNER_ROLE) {
        perTxLimit = limit;
        emit PerTxLimitUpdated(limit);
    }

    function setDailyLimit(uint256 limit) external onlyRole(OWNER_ROLE) {
        dailyLimit = limit;
        emit DailyLimitUpdated(limit);
    }

    function pause() external onlyRole(PAUSER_ROLE) {
        paused = true;
        emit Paused(msg.sender);
    }

    function unpause() external onlyRole(PAUSER_ROLE) {
        paused = false;
        emit Unpaused(msg.sender);
    }

    function setAggregator(address agg, bool allowed) external onlyRole(OWNER_ROLE) {
        aggregatorWhitelist[agg] = allowed;
        emit AggregatorWhitelistUpdated(agg, allowed);
    }

    function setPair(address tokenIn, address tokenOut, bool allowed) external onlyRole(OWNER_ROLE) {
        bytes32 key = pairKey(tokenIn, tokenOut);
        pairWhitelist[key] = allowed;
        emit PairWhitelistUpdated(tokenIn, tokenOut, allowed);
    }

    function pairKey(address tokenIn, address tokenOut) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(tokenIn, tokenOut));
    }
}

