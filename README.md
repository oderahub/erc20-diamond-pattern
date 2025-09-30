# Diamond ERC20 Contract

A modular ERC20 token implementation using the Diamond Pattern (EIP-2535) with a **public mint function** that allows anyone to mint tokens.

## 🚀 Live Deployment

**Successfully deployed on Sepolia Testnet!**

| Contract | Address | Verification |
|----------|---------|--------------|
| **Diamond (Main Contract)** | [`0x36B87D9B44cEaA5aae3454e209C8E839f301d18B`](https://sepolia.etherscan.io/address/0x36B87D9B44cEaA5aae3454e209C8E839f301d18B) | ✅ Verified |
| DiamondCutFacet | [`0x064b40B2f9EAa5C2fe0554f70CCd46652a4ac554`](https://sepolia.etherscan.io/address/0x064b40B2f9EAa5C2fe0554f70CCd46652a4ac554) | ✅ Verified |
| ERC20Facet | [`0x83acd5D95C7009f31Ba8945D3C2Ede62F55adD55`](https://sepolia.etherscan.io/address/0x83acd5D95C7009f31Ba8945D3C2Ede62F55adD55) | ✅ Verified |
| DiamondInit | [`0xf6FB8a5C6a2Ec649Dd4C92806bBD65d2b82DC767`](https://sepolia.etherscan.io/address/0xf6FB8a5C6a2Ec649Dd4C92806bBD65d2b82DC767) | ✅ Verified |

**Token Details:**
- **Name:** Diamond ERC20
- **Symbol:** DERC20
- **Decimals:** 18
- **Initial Supply:** 1,000,000 DERC20
- **Network:** Sepolia Testnet (Chain ID: 11155111)

### Deployment Stats
- **Total Gas Used:** 5,022,350 gas
- **Total Cost:** 0.00000502443427525 ETH (~$0.012 USD)
- **Block Number:** 9,312,957
- **Deployment Date:** September 30, 2025

## Key Features

- ✅ **Public Minting**: Anyone can call `mint(address to, uint256 amount)` to mint tokens
- ✅ **Diamond Pattern**: Modular, upgradeable contract architecture
- ✅ **Standard ERC20**: Full ERC20 compatibility with all standard functions
- ✅ **Gas Efficient**: Uses diamond storage pattern for optimal gas usage
- ✅ **Extensible**: Easy to add new features through additional facets

## Contract Architecture

```
Diamond.sol (Main Contract)
├── LibDiamond.sol (Diamond storage & management)
├── LibERC20.sol (ERC20 storage & logic)
├── DiamondCutFacet.sol (Upgrade functionality)
├── ERC20Facet.sol (ERC20 functions + public mint)
└── DiamondInit.sol (Initialization logic)
```

## Key Functions

### Public Mint Function

```solidity
function mint(address to, uint256 amount) external
```

**Anyone can call this function** to mint tokens to any address. This was specifically requested and implemented.

### Standard ERC20 Functions

- `transfer(address to, uint256 amount)`
- `approve(address spender, uint256 amount)`
- `transferFrom(address from, address to, uint256 amount)`
- `balanceOf(address account)`
- `allowance(address owner, address spender)`
- `totalSupply()`
- `name()`, `symbol()`, `decimals()`

### Additional Functions

- `burn(uint256 amount)` - Burn tokens from caller's balance
- `burnFrom(address from, uint256 amount)` - Burn tokens with allowance
- `increaseAllowance()` / `decreaseAllowance()`

## 📋 Deployment Guide

### Quick Start with Live Contract

You can immediately interact with the deployed contract on Sepolia:

```bash
# Using cast to interact with the live contract
cast call 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "name()" --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
cast call 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "symbol()" --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
cast call 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "totalSupply()" --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
```

### Deploy Your Own Instance

#### Using Forge Script

```bash
# Deploy to Sepolia testnet
forge script script/DeployDiamond.s.sol \
    --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY \
    --private-key YOUR_PRIVATE_KEY \
    --broadcast \
    --verify

# Deploy to local network
forge script script/DeployDiamond.s.sol --rpc-url http://localhost:8545 --private-key YOUR_PRIVATE_KEY --broadcast
```

#### Successful Deployment Output

When deployment succeeds, you'll see:

```
✅ Sequence #1 on sepolia | Total Paid: 0.00000502443427525 ETH (5022350 gas * avg 0.001000415 gwei)

ONCHAIN EXECUTION COMPLETE & SUCCESSFUL.

Start verification for (4) contracts
✅ All (4) contracts were verified!

== Logs ==
  Diamond deployed at: 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B
  DiamondCutFacet deployed at: 0x064b40B2f9EAa5C2fe0554f70CCd46652a4ac554
  ERC20Facet deployed at: 0x83acd5D95C7009f31Ba8945D3C2Ede62F55adD55
  DiamondInit deployed at: 0xf6FB8a5C6a2Ec649Dd4C92806bBD65d2b82DC767
```

### Manual Deployment Steps

1. Deploy `DiamondCutFacet`
2. Deploy `Diamond` with owner and diamondCutFacet address
3. Deploy `ERC20Facet`
4. Deploy `DiamondInit`
5. Call `diamondCut()` to add ERC20 functions
6. Initialize token with name, symbol, decimals

## Testing

Run the comprehensive test suite:

```bash
forge test -vv
```

### Test Coverage

- ✅ Initial state verification
- ✅ Public mint functionality (key feature)
- ✅ Standard ERC20 operations
- ✅ Transfer and approval mechanisms
- ✅ Burn functionality
- ✅ Error conditions and reverts
- ✅ Event emissions

## Usage Examples

### Interact with the Live Diamond ERC20

```solidity
// Cast the diamond address to ERC20Facet interface
IERC20Diamond token = IERC20Diamond(0x36B87D9B44cEaA5aae3454e209C8E839f301d18B);

// Anyone can mint tokens
token.mint(recipient, 1000 * 10**18);

// Standard ERC20 operations
token.transfer(to, amount);
token.approve(spender, amount);
token.transferFrom(from, to, amount);

// Check balances and allowances
uint256 balance = token.balanceOf(account);
uint256 allowance = token.allowance(owner, spender);
```

### Using with Web3.js/Ethers.js

```javascript
// Connect to the live diamond contract on Sepolia
const diamondAddress = "0x36B87D9B44cEaA5aae3454e209C8E839f301d18B"
const diamond = new ethers.Contract(diamondAddress, ERC20_ABI, signer)

// Anyone can mint - this is the key feature
await diamond.mint(recipientAddress, ethers.utils.parseEther('1000'))

// Standard ERC20 usage
await diamond.transfer(toAddress, ethers.utils.parseEther('100'))
await diamond.approve(spenderAddress, ethers.utils.parseEther('500'))
```

### Command Line Interaction Examples

```bash
# Get token information
cast call 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "name()" --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
# Returns: "Diamond ERC20"

cast call 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "symbol()" --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
# Returns: "DERC20"

cast call 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "totalSupply()" --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
# Returns: 1000000000000000000000000 (1M tokens with 18 decimals)

# Check balance of deployer
cast call 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "balanceOf(address)(uint256)" 0x0bA50b9001b2ECcd3869CC73c07031dca1e11412 --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY

# Mint tokens (anyone can call this!)
cast send 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "mint(address,uint256)" YOUR_ADDRESS 1000000000000000000000 --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY --private-key YOUR_PRIVATE_KEY

# Transfer tokens
cast send 0x36B87D9B44cEaA5aae3454e209C8E839f301d18B "transfer(address,uint256)" RECIPIENT_ADDRESS 500000000000000000000 --rpc-url https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY --private-key YOUR_PRIVATE_KEY
```

## 🛠 Troubleshooting

### Common Deployment Issues

1. **Private Key Error**: If you see `vm.envUint: environment variable "PRIVATE_KEY" not found`
   - Solution: Pass private key directly in command or use `vm.startBroadcast()` without parameters

2. **RPC URL Issues**: Make sure your RPC URL is correct and has sufficient quota
   - Alchemy: `https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY`
   - Infura: `https://sepolia.infura.io/v3/YOUR_API_KEY`

3. **Insufficient Funds**: Ensure your wallet has enough Sepolia ETH
   - Get testnet ETH from [Sepolia Faucet](https://sepoliafaucet.com/)

4. **Verification Failures**: 
   - Add `--etherscan-api-key YOUR_API_KEY` for Etherscan verification
   - Or use `--verify` for Sourcify verification (default)

### Gas Optimization Tips

The deployment uses approximately **5M gas** (~$0.01 USD on testnet). To optimize:

- Use `--optimize` flag: `forge script --optimize`
- Adjust optimizer runs: `forge script --optimizer-runs 1000`

## Security Considerations

⚠️ **Important**: The mint function is public and unrestricted. This means:

- Anyone can mint unlimited tokens
- No access control on minting
- Consider adding rate limiting or caps if needed for production

## Diamond Pattern Benefits

1. **Modularity**: Functions organized in separate facets
2. **Upgradability**: Add/remove/replace functions via diamondCut
3. **Gas Efficiency**: Single contract address, shared storage
4. **No Size Limits**: Bypass 24KB contract size limit
5. **Flexible**: Easy to extend with new functionality

## File Structure

```
contracts/
├── Diamond.sol                           # Main diamond contract
├── interfaces/
│   ├── IDiamondCut.sol                   # Diamond cut interface
│   └── IERC20Diamond.sol                 # ERC20 diamond interface
├── libraries/
│   ├── LibDiamond.sol                    # Diamond storage & logic
│   └── LibERC20.sol                      # ERC20 storage & logic
├── facets/
│   ├── DiamondCutFacet.sol              # Diamond management
│   └── ERC20Facet.sol                   # ERC20 + public mint
└── upgradeInitializers/
    └── DiamondInit.sol                   # Initialization logic
```

## License

MIT License - see LICENSE file for details.
