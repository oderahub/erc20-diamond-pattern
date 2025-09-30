// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import "../contracts/Diamond.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/ERC20Facet.sol";
import "../contracts/upgradeInitializers/DiamondInit.sol";
import "../contracts/interfaces/IDiamondCut.sol";

contract DeployDiamond is Script {
    function run() external {
        vm.startBroadcast();

        // Get the deployer address from msg.sender (which will be the address corresponding to the private key)
        address deployer = msg.sender;

        // Deploy facets
        DiamondCutFacet diamondCutFacet = new DiamondCutFacet();
        ERC20Facet erc20Facet = new ERC20Facet();
        DiamondInit diamondInit = new DiamondInit();

        // Deploy Diamond
        Diamond diamond = new Diamond(deployer, address(diamondCutFacet));

        // Prepare function selectors for ERC20Facet
        bytes4[] memory erc20Selectors = new bytes4[](12);
        erc20Selectors[0] = ERC20Facet.name.selector;
        erc20Selectors[1] = ERC20Facet.symbol.selector;
        erc20Selectors[2] = ERC20Facet.decimals.selector;
        erc20Selectors[3] = ERC20Facet.totalSupply.selector;
        erc20Selectors[4] = ERC20Facet.balanceOf.selector;
        erc20Selectors[5] = ERC20Facet.allowance.selector;
        erc20Selectors[6] = ERC20Facet.transfer.selector;
        erc20Selectors[7] = ERC20Facet.approve.selector;
        erc20Selectors[8] = ERC20Facet.transferFrom.selector;
        erc20Selectors[9] = ERC20Facet.increaseAllowance.selector;
        erc20Selectors[10] = ERC20Facet.decreaseAllowance.selector;
        erc20Selectors[11] = ERC20Facet.mint.selector;

        // Prepare diamond cut
        IDiamondCut.FacetCut[] memory cut = new IDiamondCut.FacetCut[](1);
        cut[0] = IDiamondCut.FacetCut({
            facetAddress: address(erc20Facet),
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: erc20Selectors
        });

        // Prepare initialization data
        DiamondInit.Args memory initArgs = DiamondInit.Args({
            name: "Diamond ERC20",
            symbol: "DERC20",
            decimals: 18,
            initialSupply: 1000000 * 10**18, // 1 million tokens
            initialSupplyRecipient: deployer
        });

        bytes memory initData = abi.encodeWithSelector(
            DiamondInit.init.selector,
            initArgs
        );

        // Execute diamond cut to add ERC20 facet
        IDiamondCut(address(diamond)).diamondCut(
            cut,
            address(diamondInit),
            initData
        );

        vm.stopBroadcast();

        console.log("Diamond deployed at:", address(diamond));
        console.log("DiamondCutFacet deployed at:", address(diamondCutFacet));
        console.log("ERC20Facet deployed at:", address(erc20Facet));
        console.log("DiamondInit deployed at:", address(diamondInit));
        console.log("Token name:", "Diamond ERC20");
        console.log("Token symbol:", "DERC20");
        console.log("Initial supply minted to:", deployer);
    }
}