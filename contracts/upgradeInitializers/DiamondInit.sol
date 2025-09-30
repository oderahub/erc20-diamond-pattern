// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {LibDiamond} from "../libraries/LibDiamond.sol";
import {LibERC20} from "../libraries/LibERC20.sol";
import {IDiamondCut} from "../interfaces/IDiamondCut.sol";

contract DiamondInit {    
    struct Args {
        string name;
        string symbol;
        uint8 decimals;
        uint256 initialSupply;
        address initialSupplyRecipient;
    }

    function init(Args memory _args) external {
        // adding ERC165 data
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        ds.supportedInterfaces[type(IDiamondCut).interfaceId] = true;

        // Initialize ERC20 storage
        LibERC20.ERC20Storage storage es = LibERC20.erc20Storage();
        es.name = _args.name;
        es.symbol = _args.symbol;
        es.decimals = _args.decimals;
        
        // Mint initial supply to the specified recipient
        if (_args.initialSupply > 0) {
            LibERC20._mint(_args.initialSupplyRecipient, _args.initialSupply);
        }
    }
}