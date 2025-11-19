# 智能合约设计

> **文档版本**: v1.0
> **创建日期**: 2025-10-01
> **Solidity版本**: ^0.8.20
> **维护者**: HRC智能合约团队

## 📋 合约体系概览

HRC平台智能合约体系包含3个核心合约:

1. **HeritageNFT**: ERC-721 NFT资产合约
2. **StableCoin**: ERC-20 稳定币合约(多品类)
3. **HeritageFund**: 传承基金池合约

合约交互关系:
```
HeritageNFT (铸造NFT)
    ↓ 触发
StableCoin (铸造稳定币)
    ↓ 20%手续费
HeritageFund (资金池)
```

---

## 🎨 HeritageNFT合约 (ERC-721)

### 核心功能

- ✅ NFT铸造和销毁
- ✅ 元数据URI管理(IPFS)
- ✅ 所有权转移
- ✅ 版税分配(5%)
- ✅ 文化价值评分记录

### 合约结构

```solidity
contract HeritageNFT {
    // 状态变量
    uint256 tokenIdCounter;
    mapping(uint256 => NFTMetadata) nftMetadata;
    mapping(uint256 => address) originalCreators;

    // 核心函数
    function mintNFT() returns (uint256)
    function transferWithRoyalty()
    function getCulturalValue() returns (uint256)
}
```

### 数据结构

```solidity
struct NFTMetadata {
    uint256 culturalValue;    // 文化价值评分 (0-10000)
    address creator;          // 创作者地址
    uint256 mintedAt;        // 铸造时间戳
    string category;         // 非遗品类("苏绣","古琴"等)
}
```

### 关键函数实现

**1. NFT铸造**
```solidity
function mintNFT(
    address to,
    string memory tokenURI,
    uint256 culturalValue,
    string memory category
) public returns (uint256) {
    uint256 tokenId = _tokenIdCounter++;

    _safeMint(to, tokenId);
    _setTokenURI(tokenId, tokenURI);

    nftMetadata[tokenId] = NFTMetadata({
        culturalValue: culturalValue,
        creator: msg.sender,
        mintedAt: block.timestamp,
        category: category
    });

    originalCreators[tokenId] = msg.sender;

    emit NFTMinted(tokenId, msg.sender, tokenURI, culturalValue);
    return tokenId;
}
```

**2. 版税转移**
```solidity
function transferWithRoyalty(
    address from,
    address to,
    uint256 tokenId,
    uint256 salePrice
) public payable nonReentrant {
    require(ownerOf(tokenId) == from, "Not owner");
    require(msg.value >= salePrice, "Insufficient payment");

    // 计算5%版税
    uint256 royalty = (salePrice * 5) / 100;
    uint256 sellerAmount = salePrice - royalty;

    // 转移NFT
    _transfer(from, to, tokenId);

    // 支付版税给原创者
    address creator = originalCreators[tokenId];
    payable(creator).transfer(royalty);

    // 支付卖家
    payable(from).transfer(sellerAmount);

    // 退还多余
    if (msg.value > salePrice) {
        payable(msg.sender).transfer(msg.value - salePrice);
    }

    emit RoyaltyPaid(tokenId, creator, royalty);
}
```

---

## 💰 StableCoin合约 (ERC-20)

### 核心功能

- ✅ 稳定币铸造(绑定NFT)
- ✅ 转账和余额管理
- ✅ 授权和委托
- ✅ 销毁机制
- ✅ 价格锚定记录

### 合约结构

```solidity
contract StableCoin is ERC20 {
    address nftContract;
    uint256 anchorPrice;
    mapping(uint256 => uint256) nftToCoins;

    function mintFromNFT()
    function calculateCoinAmount() returns (uint256)
    function updateAnchorPrice()
}
```

### 关键函数

**1. 从NFT铸造稳定币**
```solidity
function mintFromNFT(
    uint256 nftId,
    uint256 culturalValue,
    address recipient
) external onlyMinter {
    // 计算铸币数量
    uint256 coinAmount = calculateCoinAmount(culturalValue);
    require(coinAmount <= 100000 * 10**18, "Exceeds max");

    // 铸造
    _mint(recipient, coinAmount);
    nftToCoins[nftId] = coinAmount;

    emit CoinsMinted(nftId, recipient, coinAmount);
}
```

**2. 计算稳定币数量**
```solidity
function calculateCoinAmount(uint256 culturalValue)
    public view returns (uint256)
{
    // 公式: 文化价值评分 × 锚定价格 / 1000
    return (culturalValue * anchorPrice) / 1000;
}
```

**示例**:
```
文化价值评分 = 8500 (0-10000范围)
锚定价格 = 100 Wei
稳定币数量 = 8500 * 100 / 1000 = 850枚
```

---

## 🏦 HeritageFund合约

### 核心功能

- ✅ 资金池管理
- ✅ 自动注入(20%手续费)
- ✅ 项目申请和审批
- ✅ 资金分配
- ✅ 透明度报告

### 数据结构

```solidity
struct Project {
    uint256 id;
    address applicant;
    string category;
    uint256 requestedAmount;
    string description;
    ProjectStatus status;
    uint256 approvedAmount;
    uint256 createdAt;
}

enum ProjectStatus {
    Pending,   // 待审批
    Approved,  // 已批准
    Rejected,  // 已拒绝
    Funded     // 已发放
}
```

### 关键函数

**1. 注入资金**
```solidity
function injectFund() external payable {
    require(msg.value > 0, "No fund");
    totalFundPool += msg.value;
    emit FundInjected(msg.sender, msg.value);
}
```

**2. 提交项目**
```solidity
function submitProject(
    string memory category,
    uint256 requestedAmount,
    string memory description
) external returns (uint256) {
    uint256 projectId = projectIdCounter++;

    projects[projectId] = Project({
        id: projectId,
        applicant: msg.sender,
        category: category,
        requestedAmount: requestedAmount,
        description: description,
        status: ProjectStatus.Pending,
        approvedAmount: 0,
        createdAt: block.timestamp
    });

    emit ProjectSubmitted(projectId, msg.sender, requestedAmount);
    return projectId;
}
```

**3. 审批项目**
```solidity
function approveProject(uint256 projectId, uint256 approvedAmount)
    external onlyRole(REVIEWER_ROLE)
{
    Project storage project = projects[projectId];
    require(project.status == ProjectStatus.Pending);
    require(getAvailableFund() >= approvedAmount);

    project.status = ProjectStatus.Approved;
    project.approvedAmount = approvedAmount;
    totalAllocated += approvedAmount;

    emit ProjectApproved(projectId, approvedAmount);
}
```

---

## 🚀 部署流程

### 1. 环境准备

```bash
# 安装Hardhat
npm install --save-dev hardhat

# 安装OpenZeppelin
npm install @openzeppelin/contracts

# 初始化Hardhat项目
npx hardhat init
```

### 2. 部署脚本

```javascript
// scripts/deploy.js
const { ethers } = require("hardhat");

async function main() {
  // 部署NFT合约
  const NFT = await ethers.getContractFactory("HeritageNFT");
  const nft = await NFT.deploy();
  console.log("NFT deployed:", nft.address);

  // 部署稳定币(苏绣币)
  const SuCoin = await ethers.getContractFactory("StableCoin");
  const sucoin = await SuCoin.deploy(
    "SuCoin",
    "SXC",
    nft.address,
    ethers.utils.parseEther("100")
  );
  console.log("SuCoin deployed:", sucoin.address);

  // 部署传承基金
  const Fund = await ethers.getContractFactory("HeritageFund");
  const fund = await Fund.deploy();
  console.log("Fund deployed:", fund.address);
}

main();
```

### 3. 网络配置

```javascript
// hardhat.config.js
module.exports = {
  solidity: "0.8.20",
  networks: {
    mainnet: {
      url: `https://mainnet.infura.io/v3/${INFURA_KEY}`,
      accounts: [PRIVATE_KEY]
    },
    polygon: {
      url: "https://polygon-rpc.com/",
      accounts: [PRIVATE_KEY]
    }
  }
};
```

---

## 🧪 测试策略

### 单元测试

```javascript
describe("HeritageNFT", () => {
  it("Should mint NFT correctly", async () => {
    const nft = await deployContract();
    const tx = await nft.mintNFT(
      addr1.address,
      "ipfs://QmXxx",
      8500,
      "苏绣"
    );

    expect(await nft.ownerOf(0)).to.equal(addr1.address);
    expect(await nft.getCulturalValue(0)).to.equal(8500);
  });
});
```

### Gas优化测试

```javascript
it("Should optimize gas for batch minting", async () => {
  const tx = await nft.batchMint(addresses, uris, values);
  const receipt = await tx.wait();

  console.log("Gas used:", receipt.gasUsed.toString());
  expect(receipt.gasUsed).to.be.lt(500000); // <50万gas
});
```

---

## 🛡️ 安全措施

### 1. 重入攻击防护
```solidity
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract Safe is ReentrancyGuard {
    function transfer() external nonReentrant {
        // 安全的外部调用
    }
}
```

### 2. 访问控制
```solidity
import "@openzeppelin/contracts/access/AccessControl.sol";

contract Controlled is AccessControl {
    bytes32 public constant ADMIN = keccak256("ADMIN");

    function sensitive() external onlyRole(ADMIN) {
        // 仅管理员可调用
    }
}
```

### 3. 暂停机制
```solidity
import "@openzeppelin/contracts/security/Pausable.sol";

contract Pausable is Pausable {
    function emergencyStop() external onlyOwner {
        _pause();
    }
}
```

---

## 📊 Gas费用估算

| 操作 | Ethereum主网 | Polygon侧链 |
|------|-------------|------------|
| NFT铸造 | ~150,000 gas (~$50) | ~150,000 gas (~$0.01) |
| 稳定币转账 | ~65,000 gas (~$20) | ~65,000 gas (~$0.005) |
| 基金注入 | ~50,000 gas (~$15) | ~50,000 gas (~$0.003) |

**策略**: 高价值操作→Ethereum, 高频操作→Polygon

---

## 🔄 升级策略

### 使用透明代理模式

```solidity
// 代理合约
contract Proxy {
    address implementation;

    fallback() external payable {
        _delegate(implementation);
    }

    function upgradeTo(address newImpl) external onlyOwner {
        implementation = newImpl;
    }
}
```

### 升级流程

1. 部署新实现合约
2. 提交DAO治理提案
3. 社区投票(>66%通过)
4. 48小时时间锁
5. 执行升级

---

## 📚 参考资料

- [OpenZeppelin Contracts](https://docs.openzeppelin.com/contracts/)
- [Solidity文档](https://docs.soliditylang.org/)
- [Hardhat](https://hardhat.org/)
- [Ethers.js](https://docs.ethers.org/)

---

**维护**: 智能合约升级需经过安全审计(OpenZeppelin/CertiK)和DAO治理投票。
**联系**: contracts@hrcplatform.com
