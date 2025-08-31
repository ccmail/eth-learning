// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "../src/ParameterStore.sol";
import "../src/StrategyRouter.sol";

contract StrategyRouterTest {
    function _basePlan(address agg, address tokenIn, address tokenOut) internal view returns (StrategyRouter.SwapPlan memory) {
        StrategyRouter.SwapPlan memory plan = StrategyRouter.SwapPlan({
            aggregator: agg,
            tokenIn: tokenIn,
            tokenOut: tokenOut,
            amountIn: 1 ether,
            minAmountOut: 1,
            to: address(this),
            deadline: block.timestamp + 3600,
            data: ""
        });
        return plan;
    }

    function testExecuteDexSwapHappyPath() external {
        ParameterStore ps = new ParameterStore();
        StrategyRouter r = new StrategyRouter(address(ps));

        // prepare whitelists
        address agg = address(0xA11CE);
        address tokenIn = address(0x1);
        address tokenOut = address(0x2);
        ps.setAggregator(agg, true);
        ps.setPair(tokenIn, tokenOut, true);

        // grant EXECUTOR_ROLE to this test contract
        r.grantRole(keccak256("EXECUTOR_ROLE"), address(this));

        StrategyRouter.SwapPlan memory plan = _basePlan(agg, tokenIn, tokenOut);
        uint256 outAmt = r.executeDexSwap(plan);
        assert(outAmt == 0);
    }

    function testExecuteDexSwapRequiresExecutorRole() external {
        ParameterStore ps = new ParameterStore();
        StrategyRouter r = new StrategyRouter(address(ps));

        // prepare whitelists
        address agg = address(0xA11CE);
        address tokenIn = address(0x1);
        address tokenOut = address(0x2);
        ps.setAggregator(agg, true);
        ps.setPair(tokenIn, tokenOut, true);

        StrategyRouter.SwapPlan memory plan = _basePlan(agg, tokenIn, tokenOut);
        bool reverted = false;
        try r.executeDexSwap(plan) {
            // should not reach
            assert(false);
        } catch {
            reverted = true;
        }
        assert(reverted);
    }

    function testExecuteDexSwapRevertsWhenPaused() external {
        ParameterStore ps = new ParameterStore();
        StrategyRouter r = new StrategyRouter(address(ps));

        address agg = address(0xA11CE);
        address tokenIn = address(0x1);
        address tokenOut = address(0x2);
        ps.setAggregator(agg, true);
        ps.setPair(tokenIn, tokenOut, true);
        r.grantRole(keccak256("EXECUTOR_ROLE"), address(this));

        // pause via ParameterStore
        ps.grantRole(keccak256("PAUSER_ROLE"), address(this));
        ps.pause();

        StrategyRouter.SwapPlan memory plan = _basePlan(agg, tokenIn, tokenOut);
        bool reverted = false;
        try r.executeDexSwap(plan) {
            assert(false);
        } catch {
            reverted = true;
        }
        assert(reverted);
    }
}

