// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "../src/ParameterStore.sol";

contract ParameterStoreTest {
    function testOwnerSetParamsAndWhitelistAndPause() external {
        ParameterStore ps = new ParameterStore();

        // owner set params
        ps.setMaxSlippageBps(50);
        ps.setPerTxLimit(10_000);
        ps.setDailyLimit(100_000);

        assert(ps.maxSlippageBps() == 50);
        assert(ps.perTxLimit() == 10_000);
        assert(ps.dailyLimit() == 100_000);

        // whitelist aggregator and pair
        address agg = address(0xA11CE);
        address tokenIn = address(0x1);
        address tokenOut = address(0x2);
        ps.setAggregator(agg, true);
        ps.setPair(tokenIn, tokenOut, true);

        assert(ps.aggregatorWhitelist(agg));
        bytes32 key = ps.pairKey(tokenIn, tokenOut);
        assert(ps.pairWhitelist(key));

        // pause / unpause by PAUSER_ROLE
        ps.grantRole(keccak256("PAUSER_ROLE"), address(this));
        ps.pause();
        assert(ps.paused());
        ps.unpause();
        assert(!ps.paused());
    }

    function testSetMaxSlippageBpsRevertsOnInvalid() external {
        ParameterStore ps = new ParameterStore();
        bool reverted = false;
        try ps.setMaxSlippageBps(20_000) {
            // should not reach
            assert(false);
        } catch {
            reverted = true;
        }
        assert(reverted);
    }
}

