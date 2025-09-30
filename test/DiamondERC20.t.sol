// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "../contracts/Diamond.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/ERC20Facet.sol";
import "../contracts/upgradeInitializers/DiamondInit.sol";
import "../contracts/interfaces/IDiamondCut.sol";

contract DiamondERC20Test is Test {
    Diamond diamond;
    DiamondCutFacet diamondCutFacet;
    ERC20Facet erc20Facet;
    DiamondInit diamondInit;

    address owner = address(0x1);
    address alice = address(0x2);
    address bob = address(0x3);

    function setUp() public {
        // Deploy facets
        diamondCutFacet = new DiamondCutFacet();
        erc20Facet = new ERC20Facet();
        diamondInit = new DiamondInit();

        // Deploy Diamond
        diamond = new Diamond(owner, address(diamondCutFacet));

        // Prepare function selectors for ERC20Facet
        bytes4[] memory erc20Selectors = new bytes4[](15);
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
        erc20Selectors[12] = ERC20Facet.burn.selector;
        erc20Selectors[13] = ERC20Facet.burnFrom.selector;

        // Prepare diamond cut
        IDiamondCut.FacetCut[] memory cut = new IDiamondCut.FacetCut[](1);
        cut[0] = IDiamondCut.FacetCut({
            facetAddress: address(erc20Facet),
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: erc20Selectors
        });

        // Prepare initialization data
        DiamondInit.Args memory initArgs = DiamondInit.Args({
            name: "Test Diamond Token",
            symbol: "TDT",
            decimals: 18,
            initialSupply: 1000 * 10**18, // 1000 tokens
            initialSupplyRecipient: owner
        });

        bytes memory initData = abi.encodeWithSelector(
            DiamondInit.init.selector,
            initArgs
        );

        // Execute diamond cut to add ERC20 facet
        vm.prank(owner);
        IDiamondCut(address(diamond)).diamondCut(
            cut,
            address(diamondInit),
            initData
        );
    }

    function testInitialState() public {
        assertEq(ERC20Facet(address(diamond)).name(), "Test Diamond Token");
        assertEq(ERC20Facet(address(diamond)).symbol(), "TDT");
        assertEq(ERC20Facet(address(diamond)).decimals(), 18);
        assertEq(ERC20Facet(address(diamond)).totalSupply(), 1000 * 10**18);
        assertEq(ERC20Facet(address(diamond)).balanceOf(owner), 1000 * 10**18);
    }

    function testPublicMint() public {
        uint256 mintAmount = 100 * 10**18;
        uint256 initialBalance = ERC20Facet(address(diamond)).balanceOf(alice);
        uint256 initialTotalSupply = ERC20Facet(address(diamond)).totalSupply();

        // Anyone can call mint - this is the key feature requested
        vm.prank(alice);
        ERC20Facet(address(diamond)).mint(alice, mintAmount);

        assertEq(
            ERC20Facet(address(diamond)).balanceOf(alice), 
            initialBalance + mintAmount
        );
        assertEq(
            ERC20Facet(address(diamond)).totalSupply(), 
            initialTotalSupply + mintAmount
        );
    }

    function testPublicMintByAnyUser() public {
        uint256 mintAmount = 50 * 10**18;

        // Bob mints tokens for Alice
        vm.prank(bob);
        ERC20Facet(address(diamond)).mint(alice, mintAmount);

        assertEq(ERC20Facet(address(diamond)).balanceOf(alice), mintAmount);

        // Alice mints tokens for Bob
        vm.prank(alice);
        ERC20Facet(address(diamond)).mint(bob, mintAmount);

        assertEq(ERC20Facet(address(diamond)).balanceOf(bob), mintAmount);
    }

    function testTransfer() public {
        uint256 transferAmount = 100 * 10**18;

        vm.prank(owner);
        bool success = ERC20Facet(address(diamond)).transfer(alice, transferAmount);

        assertTrue(success);
        assertEq(ERC20Facet(address(diamond)).balanceOf(alice), transferAmount);
        assertEq(
            ERC20Facet(address(diamond)).balanceOf(owner), 
            1000 * 10**18 - transferAmount
        );
    }

    function testApproveAndTransferFrom() public {
        uint256 approveAmount = 200 * 10**18;
        uint256 transferAmount = 150 * 10**18;

        // Owner approves Alice to spend tokens
        vm.prank(owner);
        ERC20Facet(address(diamond)).approve(alice, approveAmount);

        assertEq(
            ERC20Facet(address(diamond)).allowance(owner, alice), 
            approveAmount
        );

        // Alice transfers from owner to bob
        vm.prank(alice);
        bool success = ERC20Facet(address(diamond)).transferFrom(owner, bob, transferAmount);

        assertTrue(success);
        assertEq(ERC20Facet(address(diamond)).balanceOf(bob), transferAmount);
        assertEq(
            ERC20Facet(address(diamond)).balanceOf(owner), 
            1000 * 10**18 - transferAmount
        );
        assertEq(
            ERC20Facet(address(diamond)).allowance(owner, alice), 
            approveAmount - transferAmount
        );
    }

    function testBurn() public {
        uint256 burnAmount = 100 * 10**18;
        uint256 initialBalance = ERC20Facet(address(diamond)).balanceOf(owner);
        uint256 initialTotalSupply = ERC20Facet(address(diamond)).totalSupply();

        vm.prank(owner);
        ERC20Facet(address(diamond)).burn(burnAmount);

        assertEq(
            ERC20Facet(address(diamond)).balanceOf(owner), 
            initialBalance - burnAmount
        );
        assertEq(
            ERC20Facet(address(diamond)).totalSupply(), 
            initialTotalSupply - burnAmount
        );
    }

    function testIncreaseDecreaseAllowance() public {
        uint256 initialAllowance = 100 * 10**18;
        uint256 increaseAmount = 50 * 10**18;
        uint256 decreaseAmount = 30 * 10**18;

        vm.prank(owner);
        ERC20Facet(address(diamond)).approve(alice, initialAllowance);

        vm.prank(owner);
        ERC20Facet(address(diamond)).increaseAllowance(alice, increaseAmount);

        assertEq(
            ERC20Facet(address(diamond)).allowance(owner, alice), 
            initialAllowance + increaseAmount
        );

        vm.prank(owner);
        ERC20Facet(address(diamond)).decreaseAllowance(alice, decreaseAmount);

        assertEq(
            ERC20Facet(address(diamond)).allowance(owner, alice), 
            initialAllowance + increaseAmount - decreaseAmount
        );
    }

    function test_RevertWhen_TransferMoreThanBalance() public {
        vm.prank(alice); // Alice has 0 balance
        vm.expectRevert("ERC20: transfer amount exceeds balance");
        ERC20Facet(address(diamond)).transfer(bob, 1);
    }

    function test_RevertWhen_TransferToZeroAddress() public {
        vm.prank(owner);
        vm.expectRevert("ERC20: transfer to the zero address");
        ERC20Facet(address(diamond)).transfer(address(0), 100);
    }

    function test_RevertWhen_BurnMoreThanBalance() public {
        vm.prank(alice); // Alice has 0 balance
        vm.expectRevert("ERC20: burn amount exceeds balance");
        ERC20Facet(address(diamond)).burn(1);
    }

    function testMintEvent() public {
        uint256 mintAmount = 100 * 10**18;

        vm.expectEmit(true, true, false, true);
        emit Transfer(address(0), alice, mintAmount);

        vm.prank(bob);
        ERC20Facet(address(diamond)).mint(alice, mintAmount);
    }

    function testTransferEvent() public {
        uint256 transferAmount = 100 * 10**18;

        vm.expectEmit(true, true, false, true);
        emit Transfer(owner, alice, transferAmount);

        vm.prank(owner);
        ERC20Facet(address(diamond)).transfer(alice, transferAmount);
    }

    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}