# 区块链集成方案 - Polygon Network

**文档版本**: v2.0 (更新为Polygon方案)
**最后更新**: 2025-10-01
**方案变更**: 从百度超级链迁移到Polygon免费0 Gas Minter

---

## 目录

1. [方案概述](#方案概述)
2. [为什么选择Polygon](#为什么选择polygon)
3. [技术架构](#技术架构)
4. [NFT铸造流程](#nft铸造流程)
5. [智能合约设计](#智能合约设计)
6. [API集成](#api集成)
7. [环境配置](#环境配置)
8. [成本分析](#成本分析)
9. [实施路线图](#实施路线图)

---

## 方案概述

### 核心决策

HRC非遗通平台采用**Polygon PoS (Proof of Stake)** 作为区块链基础设施，使用**Polygon官方0 Gas Minter**实现NFT免费铸造。

### 主要优势

| 特性 | Polygon | 百度超级链 (原方案) |
|-----|---------|------------------|
| **Gas费用** | $0 (免费铸造) | 需要企业认证+充值 |
| **铸造速度** | 2-3秒 | 3-5秒 |
| **技术成熟度** | 全球领先,生态完善 | 国内生态,文档有限 |
| **开发者工具** | Ethers.js, Web3.js, SDK完善 | 专用SDK,学习曲线陡 |
| **国际化** | 全球可用 | 主要面向国内 |
| **市场流动性** | OpenSea等全球NFT市场 | 百度超级链市场 |
| **企业认证要求** | 无 | 必需(仅企业可用) |

### 技术栈

```yaml
区块链网络: Polygon PoS (Layer 2)
NFT标准: ERC-721, ERC-1155, Soulbound NFT
Gas费解决方案: Biconomy Gasless Transactions
开发语言: Solidity (智能合约), JavaScript/TypeScript (后端)
主要库:
  - ethers.js v6.x (区块链交互)
  - @biconomy/gasless v2.x (免Gas交易)
  - @polygon/polygon-sdk (Polygon专用工具)
钱包支持: MetaMask, WalletConnect
存储: IPFS (元数据和图片), Baidu BOS (备份)
```

---

## 为什么选择Polygon

### 1. 零Gas费铸造

**Polygon官方0 Gas Minter**支持完全免费的NFT铸造:
- 使用Biconomy元交易(Meta-Transactions)
- 平台承担Gas费(或完全免费)
- 用户无需持有MATIC代币
- 降低非遗传承人进入门槛

### 2. 技术生态完善

- **开发工具**: Hardhat, Truffle, Remix支持
- **SDK丰富**: Ethers.js, Web3.js, Polygon SDK
- **文档完善**: 官方文档详细,社区活跃
- **审计标准**: OpenZeppelin合约库,安全性高

### 3. NFT市场流动性

- **OpenSea**: 全球最大NFT市场,原生支持Polygon
- **Rarible**: 多链NFT市场
- **Polygon自有市场**: 官方NFT市场
- **跨链桥**: 可桥接到Ethereum主网

### 4. 成本优势

```
百度超级链方案:
  - 企业认证要求: 必需
  - 充值要求: 是(具体金额待确认)
  - 单次铸造成本: 待询价
  - 年度运营成本: 待询价

Polygon方案:
  - 企业认证要求: 无
  - 充值要求: 无(使用0 Gas Minter)
  - 单次铸造成本: $0
  - 年度运营成本: $0 (基础使用)
```

### 5. 全球化支持

- 国际化NFT标准(ERC-721/1155)
- 全球开发者社区
- 多语言文档支持
- 符合Web3国际标准

---

## 技术架构

### 整体架构图

```
┌─────────────────────────────────────────────────────────────┐
│                      HRC非遗通平台                           │
│                                                              │
│  ┌────────────┐      ┌────────────┐      ┌────────────┐   │
│  │  Flutter   │      │  Backend   │      │  Polygon   │   │
│  │   App      │◄────►│   API      │◄────►│  Network   │   │
│  └────────────┘      └────────────┘      └────────────┘   │
│                             │                     │          │
│                             ▼                     ▼          │
│                      ┌────────────┐      ┌────────────┐   │
│                      │ Supabase   │      │   IPFS     │   │
│                      │ PostgreSQL │      │  Storage   │   │
│                      └────────────┘      └────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

### 数据流

**NFT铸造流程**:
```
用户上传作品
    ↓
后端验证+AI评估 (百度AI)
    ↓
上传图片到IPFS (元数据存储)
    ↓
生成元数据JSON (符合ERC-721标准)
    ↓
调用智能合约铸造NFT (Polygon 0 Gas Minter)
    ↓
链上确认+数据库记录
    ↓
返回NFT Token ID和合约地址
```

### 智能合约架构

```
HRC智能合约生态:

┌─────────────────────────────────────┐
│  HRCHeritageNFT.sol                 │
│  (ERC-721 主合约)                    │
│  - 非遗作品NFT铸造                   │
│  - 元数据URI管理                     │
│  - 转让和交易                        │
└─────────────────────────────────────┘
           │
           ├─► HRCRoyalty.sol
           │   (版税管理)
           │   - 自动版税分配
           │   - 传承人收益
           │
           ├─► HRCFund.sol
           │   (传承基金智能合约)
           │   - 交易费用池
           │   - 基金分配逻辑
           │
           └─► HRCSoulbound.sol
               (灵魂绑定NFT)
               - 传承人身份认证
               - 不可转让NFT
```

---

## NFT铸造流程

### 方案1: Polygon官方0 Gas Minter (推荐)

**适用场景**: 快速启动,零开发成本,完全免费

#### 集成步骤

1. **前端集成**:
```javascript
// 使用Polygon官方Minter Widget
import { PolygonNFTMinter } from '@polygon/nft-minter-widget';

const minter = new PolygonNFTMinter({
  network: 'mainnet', // 或 'testnet' (Mumbai)
  wallet: userWalletAddress,
  gasless: true, // 启用免Gas铸造
});

// 铸造NFT
const result = await minter.mintNFT({
  name: '苗族银饰工艺作品',
  description: '传承人: 李明, 创作时间: 2025年',
  image: ipfsImageUrl, // IPFS存储的图片URL
  attributes: [
    { trait_type: '非遗类别', value: '传统技艺' },
    { trait_type: '传承人', value: '李明' },
    { trait_type: '地区', value: '贵州省黔东南州' },
  ],
  utilities: {
    soulbound: false, // 可交易NFT
    autograph: {
      enabled: true,
      socialAccounts: ['twitter', 'discord']
    }
  }
});

console.log('NFT已铸造:', result.tokenId);
console.log('合约地址:', result.contractAddress);
```

2. **后端记录**:
```javascript
// backend/src/services/nft.service.js
const { ethers } = require('ethers');
const supabase = require('../config/supabase');

async function recordNFTMint(assetId, mintResult) {
  const { data, error } = await supabase
    .from('blockchain_records')
    .insert({
      asset_id: assetId,
      token_id: mintResult.tokenId,
      contract_address: mintResult.contractAddress,
      chain: 'polygon',
      tx_hash: mintResult.transactionHash,
      metadata_uri: mintResult.metadataUri,
      minted_at: new Date().toISOString(),
      gas_cost: 0, // 免费铸造
    });

  if (error) throw error;
  return data;
}
```

### 方案2: 自定义智能合约 + Biconomy Gasless

**适用场景**: 需要自定义逻辑(版税,基金分配等)

#### 智能合约示例

```solidity
// contracts/HRCHeritageNFT.sol
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

contract HRCHeritageNFT is ERC721URIStorage, Ownable {
    using Counters for Counters.Counter;
    Counters.Counter private _tokenIds;

    // 传承人版税配置
    mapping(uint256 => address) public heritageOwners; // tokenId => 传承人地址
    mapping(uint256 => uint256) public royaltyPercentage; // tokenId => 版税百分比(基点)

    // 传承基金地址
    address public heritageFund;

    event NFTMinted(
        uint256 indexed tokenId,
        address indexed heritageOwner,
        string metadataURI,
        uint256 royalty
    );

    event RoyaltyPaid(
        uint256 indexed tokenId,
        address indexed recipient,
        uint256 amount
    );

    constructor(address _heritageFund) ERC721("HRC Heritage NFT", "HRCNFT") {
        heritageFund = _heritageFund;
    }

    /**
     * @dev 铸造非遗作品NFT
     * @param heritageOwner 传承人地址
     * @param metadataURI IPFS元数据URI
     * @param royalty 版税百分比(基点,例如500 = 5%)
     */
    function mintHeritageNFT(
        address heritageOwner,
        string memory metadataURI,
        uint256 royalty
    ) public returns (uint256) {
        require(royalty <= 1000, "Royalty too high"); // 最高10%

        _tokenIds.increment();
        uint256 newTokenId = _tokenIds.current();

        _safeMint(heritageOwner, newTokenId);
        _setTokenURI(newTokenId, metadataURI);

        heritageOwners[newTokenId] = heritageOwner;
        royaltyPercentage[newTokenId] = royalty;

        emit NFTMinted(newTokenId, heritageOwner, metadataURI, royalty);

        return newTokenId;
    }

    /**
     * @dev 获取NFT版税信息(EIP-2981标准)
     */
    function royaltyInfo(uint256 tokenId, uint256 salePrice)
        external
        view
        returns (address receiver, uint256 royaltyAmount)
    {
        receiver = heritageOwners[tokenId];
        royaltyAmount = (salePrice * royaltyPercentage[tokenId]) / 10000;
    }

    /**
     * @dev 更新传承基金地址
     */
    function setHeritageFund(address _newFund) external onlyOwner {
        heritageFund = _newFund;
    }
}
```

#### 部署脚本

```javascript
// scripts/deploy-nft-contract.js
const { ethers } = require('hardhat');

async function main() {
  // 部署传承基金合约
  const HRCFund = await ethers.getContractFactory('HRCFund');
  const fund = await HRCFund.deploy();
  await fund.deployed();
  console.log('HRC传承基金合约地址:', fund.address);

  // 部署NFT主合约
  const HRCHeritageNFT = await ethers.getContractFactory('HRCHeritageNFT');
  const nft = await HRCHeritageNFT.deploy(fund.address);
  await nft.deployed();
  console.log('HRC非遗NFT合约地址:', nft.address);

  // 验证合约
  console.log('等待区块确认...');
  await nft.deployTransaction.wait(5);

  console.log('在Polygonscan上验证合约...');
  await hre.run('verify:verify', {
    address: nft.address,
    constructorArguments: [fund.address],
  });
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
```

#### Biconomy集成(免Gas)

```javascript
// backend/src/services/biconomy.service.js
const { Biconomy } = require('@biconomy/mexa');
const { ethers } = require('ethers');

class BiconomyService {
  constructor() {
    this.biconomy = new Biconomy(
      new ethers.providers.JsonRpcProvider(process.env.POLYGON_RPC_URL),
      {
        apiKey: process.env.BICONOMY_API_KEY,
        debug: process.env.NODE_ENV === 'development',
        strictMode: true,
      }
    );

    this.biconomy.onEvent(this.biconomy.READY, () => {
      console.log('✅ Biconomy初始化成功 - 免Gas交易已启用');
    });

    this.biconomy.onEvent(this.biconomy.ERROR, (error) => {
      console.error('❌ Biconomy错误:', error);
    });
  }

  /**
   * 创建免Gas交易的Provider
   */
  getProvider() {
    return this.biconomy.getEthersProvider();
  }

  /**
   * 使用免Gas方式铸造NFT
   */
  async mintWithGasless(userAddress, metadataURI, royalty) {
    const provider = this.getProvider();
    const contractABI = require('../contracts/HRCHeritageNFT.json').abi;
    const contract = new ethers.Contract(
      process.env.NFT_CONTRACT_ADDRESS,
      contractABI,
      provider.getSigner(userAddress)
    );

    try {
      const tx = await contract.mintHeritageNFT(
        userAddress,
        metadataURI,
        royalty
      );

      console.log('交易已发送(免Gas):', tx.hash);

      const receipt = await tx.wait();
      console.log('NFT铸造成功:', receipt);

      // 从事件中提取token ID
      const mintEvent = receipt.events.find(e => e.event === 'NFTMinted');
      const tokenId = mintEvent.args.tokenId.toString();

      return {
        success: true,
        tokenId,
        transactionHash: receipt.transactionHash,
        gasUsed: 0, // 用户无需支付Gas
      };
    } catch (error) {
      console.error('免Gas铸造失败:', error);
      throw error;
    }
  }
}

module.exports = new BiconomyService();
```

---

## API集成

### IPFS元数据存储

```javascript
// backend/src/services/ipfs.service.js
const { create } = require('ipfs-http-client');
const { Buffer } = require('buffer');

class IPFSService {
  constructor() {
    // 使用Infura IPFS节点
    this.ipfs = create({
      host: 'ipfs.infura.io',
      port: 5001,
      protocol: 'https',
      headers: {
        authorization: `Basic ${Buffer.from(
          `${process.env.INFURA_PROJECT_ID}:${process.env.INFURA_PROJECT_SECRET}`
        ).toString('base64')}`,
      },
    });
  }

  /**
   * 上传图片到IPFS
   */
  async uploadImage(fileBuffer, fileName) {
    try {
      const result = await this.ipfs.add({
        path: fileName,
        content: fileBuffer,
      });

      const ipfsUrl = `https://ipfs.io/ipfs/${result.cid}`;
      console.log('图片已上传到IPFS:', ipfsUrl);

      return {
        cid: result.cid.toString(),
        url: ipfsUrl,
      };
    } catch (error) {
      console.error('IPFS上传失败:', error);
      throw error;
    }
  }

  /**
   * 生成并上传NFT元数据
   */
  async uploadMetadata(nftData) {
    const metadata = {
      name: nftData.name,
      description: nftData.description,
      image: nftData.imageUrl, // IPFS图片URL
      attributes: [
        {
          trait_type: '非遗类别',
          value: nftData.category,
        },
        {
          trait_type: '传承人',
          value: nftData.artist,
        },
        {
          trait_type: '地区',
          value: nftData.region,
        },
        {
          trait_type: '创作时间',
          value: nftData.createdAt,
        },
        {
          trait_type: 'AI文化价值评分',
          value: nftData.aiScore,
        },
      ],
      external_url: `https://app.hrcplatform.com/asset/${nftData.assetId}`,
    };

    try {
      const result = await this.ipfs.add(JSON.stringify(metadata));
      const metadataUrl = `https://ipfs.io/ipfs/${result.cid}`;

      console.log('元数据已上传到IPFS:', metadataUrl);

      return {
        cid: result.cid.toString(),
        url: metadataUrl,
        metadata,
      };
    } catch (error) {
      console.error('元数据上传失败:', error);
      throw error;
    }
  }
}

module.exports = new IPFSService();
```

### 完整NFT铸造API

```javascript
// backend/src/controllers/nft.controller.js
const ipfsService = require('../services/ipfs.service');
const biconomyService = require('../services/biconomy.service');
const supabase = require('../config/supabase');

class NFTController {
  /**
   * POST /api/nft/mint
   * 铸造非遗作品NFT
   */
  async mintNFT(req, res) {
    try {
      const { assetId, userWalletAddress } = req.body;

      // 1. 从数据库获取资产信息
      const { data: asset, error } = await supabase
        .from('heritage_assets')
        .select('*')
        .eq('id', assetId)
        .single();

      if (error || !asset) {
        return res.status(404).json({ error: '资产不存在' });
      }

      // 2. 检查是否已铸造
      const { data: existingNFT } = await supabase
        .from('blockchain_records')
        .select('token_id')
        .eq('asset_id', assetId)
        .single();

      if (existingNFT) {
        return res.status(400).json({ error: '该资产已铸造NFT' });
      }

      // 3. 上传图片到IPFS
      console.log('上传图片到IPFS...');
      const imageBuffer = await downloadImageFromBOS(asset.image_url);
      const imageIPFS = await ipfsService.uploadImage(
        imageBuffer,
        `${asset.id}.jpg`
      );

      // 4. 生成并上传元数据
      console.log('生成NFT元数据...');
      const metadataIPFS = await ipfsService.uploadMetadata({
        name: asset.name,
        description: asset.description,
        imageUrl: imageIPFS.url,
        category: asset.category,
        artist: asset.artist_name,
        region: asset.region,
        createdAt: asset.created_at,
        aiScore: asset.ai_cultural_score,
        assetId: asset.id,
      });

      // 5. 调用智能合约铸造NFT(免Gas)
      console.log('铸造NFT...');
      const mintResult = await biconomyService.mintWithGasless(
        userWalletAddress,
        metadataIPFS.url,
        500 // 5%版税
      );

      // 6. 记录到数据库
      await supabase.from('blockchain_records').insert({
        asset_id: assetId,
        token_id: mintResult.tokenId,
        contract_address: process.env.NFT_CONTRACT_ADDRESS,
        chain: 'polygon',
        network: process.env.POLYGON_NETWORK, // mainnet或testnet
        tx_hash: mintResult.transactionHash,
        metadata_uri: metadataIPFS.url,
        metadata_cid: metadataIPFS.cid,
        image_cid: imageIPFS.cid,
        owner_address: userWalletAddress,
        minted_at: new Date().toISOString(),
        gas_cost: 0,
      });

      // 7. 更新资产状态
      await supabase
        .from('heritage_assets')
        .update({ nft_minted: true, nft_token_id: mintResult.tokenId })
        .eq('id', assetId);

      return res.json({
        success: true,
        message: 'NFT铸造成功',
        data: {
          tokenId: mintResult.tokenId,
          contractAddress: process.env.NFT_CONTRACT_ADDRESS,
          transactionHash: mintResult.transactionHash,
          metadataUrl: metadataIPFS.url,
          openseaUrl: `https://opensea.io/assets/matic/${process.env.NFT_CONTRACT_ADDRESS}/${mintResult.tokenId}`,
        },
      });
    } catch (error) {
      console.error('NFT铸造失败:', error);
      return res.status(500).json({
        error: 'NFT铸造失败',
        details: error.message,
      });
    }
  }

  /**
   * GET /api/nft/:tokenId
   * 查询NFT信息
   */
  async getNFT(req, res) {
    try {
      const { tokenId } = req.params;

      const { data: nft, error } = await supabase
        .from('blockchain_records')
        .select(
          `
          *,
          heritage_assets (
            name,
            description,
            category,
            artist_name,
            region
          )
        `
        )
        .eq('token_id', tokenId)
        .single();

      if (error || !nft) {
        return res.status(404).json({ error: 'NFT不存在' });
      }

      return res.json({
        success: true,
        data: nft,
      });
    } catch (error) {
      console.error('查询NFT失败:', error);
      return res.status(500).json({ error: '查询失败' });
    }
  }
}

module.exports = new NFTController();
```

---

## 环境配置

### Polygon网络配置

```env
# backend/.env.development

# ==============================================
# Polygon区块链配置
# ==============================================
# 网络选择: mainnet(正式网) | mumbai(测试网)
POLYGON_NETWORK=mumbai

# RPC节点URL
POLYGON_RPC_URL=https://polygon-mumbai.g.alchemy.com/v2/your_alchemy_api_key

# 智能合约地址(部署后填写)
NFT_CONTRACT_ADDRESS=0x...
HERITAGE_FUND_CONTRACT_ADDRESS=0x...

# Biconomy配置(免Gas交易)
BICONOMY_API_KEY=your_biconomy_api_key

# IPFS配置(使用Infura)
INFURA_PROJECT_ID=your_infura_project_id
INFURA_PROJECT_SECRET=your_infura_project_secret

# 平台钱包私钥(用于合约部署和管理)
# ⚠️ 生产环境使用硬件钱包或KMS
DEPLOYER_PRIVATE_KEY=your_deployer_wallet_private_key

# OpenSea API配置(可选,用于NFT展示)
OPENSEA_API_KEY=your_opensea_api_key

# ==============================================
# Polygon主网配置(生产环境)
# ==============================================
# POLYGON_NETWORK=mainnet
# POLYGON_RPC_URL=https://polygon-mainnet.g.alchemy.com/v2/your_alchemy_api_key
```

### Hardhat配置

```javascript
// hardhat.config.js
require('@nomiclabs/hardhat-ethers');
require('@nomiclabs/hardhat-etherscan');
require('dotenv').config();

module.exports = {
  solidity: {
    version: '0.8.20',
    settings: {
      optimizer: {
        enabled: true,
        runs: 200,
      },
    },
  },
  networks: {
    mumbai: {
      url: process.env.POLYGON_RPC_URL,
      accounts: [process.env.DEPLOYER_PRIVATE_KEY],
      chainId: 80001,
    },
    polygon: {
      url: process.env.POLYGON_RPC_URL,
      accounts: [process.env.DEPLOYER_PRIVATE_KEY],
      chainId: 137,
    },
  },
  etherscan: {
    apiKey: {
      polygon: process.env.POLYGONSCAN_API_KEY,
      polygonMumbai: process.env.POLYGONSCAN_API_KEY,
    },
  },
};
```

---

## 成本分析

### 运营成本对比

```
┌─────────────────────────────────────────────────────────┐
│                   成本对比 (年度)                        │
├─────────────────────────────────────────────────────────┤
│ 项目                  │ Polygon方案  │ 百度超级链方案   │
├─────────────────────────────────────────────────────────┤
│ NFT铸造费用           │ $0 免费      │ 待询价          │
│ Gas费用               │ $0 (Biconomy)│ 需充值          │
│ 企业认证费用          │ $0           │ 必需            │
│ RPC节点服务           │ $0-$50/月    │ 包含在服务中    │
│ IPFS存储(Infura)      │ $0-$30/月    │ -               │
│ 智能合约审计          │ $5,000-$15,000(一次性) │ -   │
│ 开发学习成本          │ 低(生态成熟) │ 中(文档有限)    │
├─────────────────────────────────────────────────────────┤
│ 总计(年)              │ ~$1,000      │ 待询价          │
└─────────────────────────────────────────────────────────┘
```

### 铸造性能

- **Polygon区块确认**: 2-3秒
- **免Gas交易处理**: 即时(用户体验无感)
- **IPFS上传速度**: 5-10秒(取决于文件大小)
- **单笔NFT铸造总时间**: 15-20秒

---

## 实施路线图

### Phase 1: 测试网验证 (Week 1-2)

**目标**: 在Polygon Mumbai测试网完成端到端验证

- [ ] 申请Alchemy API Key (免费)
- [ ] 申请Biconomy API Key (免费)
- [ ] 申请Infura IPFS服务
- [ ] 部署智能合约到Mumbai测试网
- [ ] 集成Biconomy免Gas交易
- [ ] 测试NFT铸造流程
- [ ] 验证元数据和图片上传
- [ ] 测试OpenSea Mumbai展示

### Phase 2: 主网部署准备 (Week 3)

**目标**: 完成主网部署前的安全审计和优化

- [ ] 智能合约安全审计
- [ ] Gas优化(虽然免费,但仍需优化)
- [ ] 配置Polygon主网RPC节点
- [ ] 准备部署钱包和MATIC(部署费用)
- [ ] 配置Biconomy主网API

### Phase 3: 主网部署 (Week 4)

**目标**: 正式部署到Polygon主网

- [ ] 部署智能合约到Polygon主网
- [ ] 验证合约在Polygonscan
- [ ] 配置OpenSea Collection
- [ ] 更新后端环境变量
- [ ] 执行主网铸造测试
- [ ] 监控和性能调优

### Phase 4: 功能增强 (Week 5-6)

**目标**: 实现高级功能

- [ ] 传承基金智能合约
- [ ] 版税自动分配
- [ ] 灵魂绑定NFT(传承人身份)
- [ ] NFT交易市场集成
- [ ] 跨链桥功能(Polygon → Ethereum)

---

## 附录

### 有用的资源

**Polygon官方**:
- Polygon文档: https://docs.polygon.technology/
- Polygon NFT Minter: https://nft.polygon.technology/
- Polygon Faucet(测试网MATIC): https://faucet.polygon.technology/

**开发工具**:
- Alchemy(RPC节点): https://www.alchemy.com/
- Biconomy(免Gas): https://www.biconomy.io/
- Infura(IPFS): https://infura.io/
- Hardhat(开发框架): https://hardhat.org/

**NFT市场**:
- OpenSea: https://opensea.io/
- Rarible: https://rarible.com/

### FAQ

**Q: 为什么不使用Polygon官方Minter而是自己部署合约?**
A: Polygon官方Minter适合快速启动,但HRC平台需要自定义版税分配、传承基金等逻辑,因此需要自己的智能合约。两种方案可以并存:快速原型使用官方Minter,正式版使用自定义合约。

**Q: Biconomy免Gas有使用限制吗?**
A: Biconomy免费层有每月交易次数限制,预计HRC平台月度NFT铸造量在限额内。如超出,可升级为付费计划。

**Q: IPFS的数据会永久存储吗?**
A: Infura IPFS免费层会定期清理未访问文件。建议配合Filecoin或Pinata实现永久存储,或同时备份到Baidu BOS。

**Q: 如何保证智能合约安全?**
A: 使用OpenZeppelin审计过的合约库,部署前进行安全审计,使用Slither等工具自动检测漏洞。

---

**文档维护**: HRC平台开发团队
**技术支持**: blockchain@hrcplatform.com
