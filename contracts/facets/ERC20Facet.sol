// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "../libraries/LibERC20.sol";

contract ERC20Facet {
    
    function name() external view returns (string memory) {
        return LibERC20.name();
    }

    function symbol() external view returns (string memory) {
        return LibERC20.symbol();
    }

    function decimals() external view returns (uint8) {
        return LibERC20.decimals();
    }

    function totalSupply() external view returns (uint256) {
        return LibERC20.totalSupply();
    }

    function balanceOf(address account) external view returns (uint256) {
        return LibERC20.balanceOf(account);
    }

    function allowance(address owner, address spender) external view returns (uint256) {
        return LibERC20.allowance(owner, spender);
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        LibERC20._transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        LibERC20._approve(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        LibERC20._spendAllowance(from, msg.sender, amount);
        LibERC20._transfer(from, to, amount);
        return true;
    }

    function increaseAllowance(address spender, uint256 addedValue) external returns (bool) {
        LibERC20._approve(msg.sender, spender, LibERC20.allowance(msg.sender, spender) + addedValue);
        return true;
    }

    function decreaseAllowance(address spender, uint256 subtractedValue) external returns (bool) {
        uint256 currentAllowance = LibERC20.allowance(msg.sender, spender);
        require(currentAllowance >= subtractedValue, "ERC20: decreased allowance below zero");
        unchecked {
            LibERC20._approve(msg.sender, spender, currentAllowance - subtractedValue);
        }
        return true;
    }

    /// @notice Public mint function - anyone can mint tokens
    /// @param to The address to mint tokens to
    /// @param amount The amount of tokens to mint
    function mint(address to, uint256 amount) external {
        LibERC20._mint(to, amount);
    }

    /// @notice Burn tokens from the caller's balance
    /// @param amount The amount of tokens to burn
    function burn(uint256 amount) external {
        LibERC20._burn(msg.sender, amount);
    }

    /// @notice Burn tokens from a specific account (requires allowance)
    /// @param from The account to burn tokens from
    /// @param amount The amount of tokens to burn
    function burnFrom(address from, uint256 amount) external {
        LibERC20._spendAllowance(from, msg.sender, amount);
        LibERC20._burn(from, amount);
    }
}