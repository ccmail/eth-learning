pragma solidity ^0.8.20;

import {AccessRoles} from "./AccessRoles.sol";
import {ParameterStore} from "./ParameterStore.sol";

contract StrategyRouter is AccessRoles {
    ParameterStore public params;

    event SwapExecuted(
        address indexed executor,
        address indexed aggregator,
        address indexed tokenIn,
        address tokenOut,
        uint256 amountIn,
        uint256 minAmountOut,
        address to
    );

    struct SwapPlan {
        address aggregator; // e.g., 0x/1inch adapter
        address tokenIn;
        address tokenOut;
        uint256 amountIn;
        uint256 minAmountOut; // slippage-protected minimum
        address to;           // recipient
        uint256 deadline;     // unix ts
        bytes   data;         // aggregator call data (if used in future)
    }

    constructor(address paramStore) {
        require(paramStore != address(0), "PARAMS_ZERO");
        params = ParameterStore(paramStore);
    }

    function setParameterStore(address paramStore) external onlyRole(OWNER_ROLE) {
        require(paramStore != address(0), "PARAMS_ZERO");
        params = ParameterStore(paramStore);
    }

    // Skeleton: validates bounds/whitelists and emits event. No real swap logic yet.
    function executeDexSwap(SwapPlan calldata plan) external onlyRole(EXECUTOR_ROLE) returns (uint256 amountOut) {
        require(block.timestamp <= plan.deadline, "DEADLINE");
        require(plan.amountIn > 0 && plan.minAmountOut > 0, "AMOUNTS");
        require(!params.paused(), "PAUSED");
        require(params.aggregatorWhitelist(plan.aggregator), "AGG_NOT_ALLOWED");
        require(params.pairWhitelist(params.pairKey(plan.tokenIn, plan.tokenOut)), "PAIR_NOT_ALLOWED");

        // Future: perform aggregator call with strict slippage checks and transfer flows.
        // For skeleton, we only emit an event as a traceable placeholder.
        emit SwapExecuted(msg.sender, plan.aggregator, plan.tokenIn, plan.tokenOut, plan.amountIn, plan.minAmountOut, plan.to);
        return 0;
    }
}

