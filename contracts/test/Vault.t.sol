// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.20;

import "../src/Vault.sol";
import "../src/interfaces/IERC20.sol";
import "./mocks/MockERC20.sol";

contract VaultCaller {
    function tryWithdrawERC20(address payable vault, address token, address to, uint256 amount) external returns (bool ok) {
        try Vault(vault).withdrawERC20(token, to, amount) {
            return true;
        } catch {
            return false;
        }
    }
}

contract VaultTest {
    function testDepositWithdrawERC20() external {
        Vault v = new Vault();
        MockERC20 t = new MockERC20("Mock", "M", 18);

        // mint to this test contract and approve vault
        t.mint(address(this), 1_000 ether);
        t.approve(address(v), 100 ether);

        // deposit 100
        v.depositERC20(address(t), 100 ether);
        assert(t.balanceOf(address(v)) == 100 ether);

        // withdraw by owner to recipient
        address recipient = address(0xBEEF);
        v.withdrawERC20(address(t), recipient, 40 ether);
        assert(t.balanceOf(recipient) == 40 ether);
        assert(t.balanceOf(address(v)) == 60 ether);
    }

    function testOnlyOwnerCanWithdrawERC20() external {
        Vault v = new Vault();
        MockERC20 t = new MockERC20("Mock", "M", 18);
        t.mint(address(this), 1_000 ether);
        t.approve(address(v), 100 ether);
        v.depositERC20(address(t), 100 ether);

        VaultCaller c = new VaultCaller();
        bool ok = c.tryWithdrawERC20(payable(address(v)), address(t), address(this), 10 ether);
        // should fail because caller does not have OWNER_ROLE
        assert(!ok);
        assert(t.balanceOf(address(v)) == 100 ether);
    }
}