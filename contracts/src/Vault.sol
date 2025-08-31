pragma solidity ^0.8.20;

import {AccessRoles} from "./AccessRoles.sol";
import {IERC20} from "./interfaces/IERC20.sol";

contract Vault is AccessRoles {
    event DepositERC20(address indexed token, address indexed from, uint256 amount);
    event WithdrawERC20(address indexed token, address indexed to, uint256 amount);
    event DepositETH(address indexed from, uint256 amount);
    event WithdrawETH(address indexed to, uint256 amount);

    receive() external payable {
        emit DepositETH(msg.sender, msg.value);
    }

    function depositETH() external payable {
        require(msg.value > 0, "ZERO_ETH");
        emit DepositETH(msg.sender, msg.value);
    }

    function withdrawETH(address payable to, uint256 amount) external onlyRole(OWNER_ROLE) {
        require(to != address(0), "ZERO_TO");
        require(address(this).balance >= amount, "INSUFFICIENT_ETH");
        (bool ok, ) = to.call{value: amount}("");
        require(ok, "ETH_SEND_FAIL");
        emit WithdrawETH(to, amount);
    }

    function depositERC20(address token, uint256 amount) external {
        require(amount > 0, "ZERO_AMOUNT");
        require(token != address(0), "ZERO_TOKEN");
        require(IERC20(token).transferFrom(msg.sender, address(this), amount), "TRANSFER_FROM_FAIL");
        emit DepositERC20(token, msg.sender, amount);
    }

    function withdrawERC20(address token, address to, uint256 amount) external onlyRole(OWNER_ROLE) {
        require(to != address(0), "ZERO_TO");
        require(IERC20(token).transfer(to, amount), "TRANSFER_FAIL");
        emit WithdrawERC20(token, to, amount);
    }
}

