// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

library LibERC20 {
    bytes32 constant ERC20_STORAGE_POSITION = keccak256("erc20.standard.diamond.storage");

    struct ERC20Storage {
        mapping(address => uint256) balances;
        mapping(address => mapping(address => uint256)) allowances;
        
        uint256 totalSupply;
        string name;
        string symbol;
        uint8 decimals;
    }

    function erc20Storage() internal pure returns (ERC20Storage storage es) {
        bytes32 position = ERC20_STORAGE_POSITION;
        assembly {
            es.slot := position
        }
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(from != address(0), "ERC20: transfer from the zero address");
        require(to != address(0), "ERC20: transfer to the zero address");

        ERC20Storage storage es = erc20Storage();
        
        uint256 fromBalance = es.balances[from];
        require(fromBalance >= amount, "ERC20: transfer amount exceeds balance");
        
        unchecked {
            es.balances[from] = fromBalance - amount;
        }
        es.balances[to] += amount;

        emit Transfer(from, to, amount);
    }

    function _mint(address to, uint256 amount) internal {
        require(to != address(0), "ERC20: mint to the zero address");

        ERC20Storage storage es = erc20Storage();
        
        es.totalSupply += amount;
        es.balances[to] += amount;
        
        emit Transfer(address(0), to, amount);
    }

    function _burn(address from, uint256 amount) internal {
        require(from != address(0), "ERC20: burn from the zero address");

        ERC20Storage storage es = erc20Storage();
        
        uint256 accountBalance = es.balances[from];
        require(accountBalance >= amount, "ERC20: burn amount exceeds balance");
        
        unchecked {
            es.balances[from] = accountBalance - amount;
        }
        es.totalSupply -= amount;

        emit Transfer(from, address(0), amount);
    }

    function _approve(address owner, address spender, uint256 amount) internal {
        require(owner != address(0), "ERC20: approve from the zero address");
        require(spender != address(0), "ERC20: approve to the zero address");

        ERC20Storage storage es = erc20Storage();
        es.allowances[owner][spender] = amount;
        
        emit Approval(owner, spender, amount);
    }

    function _spendAllowance(address owner, address spender, uint256 amount) internal {
        uint256 currentAllowance = allowance(owner, spender);
        if (currentAllowance != type(uint256).max) {
            require(currentAllowance >= amount, "ERC20: insufficient allowance");
            unchecked {
                _approve(owner, spender, currentAllowance - amount);
            }
        }
    }

    function balanceOf(address account) internal view returns (uint256) {
        return erc20Storage().balances[account];
    }

    function allowance(address owner, address spender) internal view returns (uint256) {
        return erc20Storage().allowances[owner][spender];
    }

    function totalSupply() internal view returns (uint256) {
        return erc20Storage().totalSupply;
    }

    function name() internal view returns (string memory) {
        return erc20Storage().name;
    }

    function symbol() internal view returns (string memory) {
        return erc20Storage().symbol;
    }

    function decimals() internal view returns (uint8) {
        return erc20Storage().decimals;
    }

    // Events
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}