# Design Document - HRC Platform Optimization

> **文档版本**: v1.0
> **创建日期**: 2025-10-01
> **基于需求**: requirements.md v1.0
> **维护者**: HRC技术团队

## 📋 Document Overview

本设计文档基于requirements.md中定义的6个核心需求,提供详细的系统架构设计、技术选型、模块设计和接口定义。设计遵循以下原则:

- **可扩展性**: 支持未来功能扩展和品类增加
- **高性能**: 优化关键路径,确保良好用户体验
- **安全性**: 多层安全防护,保障用户资产安全
- **可维护性**: 清晰的模块划分和代码组织
- **成本优化**: 采用百度超级链降低99.3%运营成本

---

## 🏗️ System Architecture

### 高层架构图

```mermaid
graph TB
    subgraph "Client Layer - Flutter"
        A[Presentation Layer]
        B[Business Logic Layer]
        C[Data Layer]
    end

    subgraph "Backend Layer - Node.js"
        D[API Gateway]
        E[Authentication Service]
        F[Asset Service]
        G[Trade Service]
        H[Fund Service]
        I[Blockchain Sync Service]
    end

    subgraph "Data Layer"
        J[(PostgreSQL)]
        K[(Redis Cache)]
    end

    subgraph "Blockchain Layer - 百度超级链"
        L[百度超级链节点]
        M[百度NFT API]
        N[百度BOS存储]
        O[百度AI评估API]
    end

    A --> B
    B --> C
    C --> D
    D --> E
    D --> F
    D --> G
    D --> H
    E --> J
    F --> J
    G --> J
    H --> J
    E --> K
    I --> J
    I --> L
    F --> M
    F --> N
    F --> O
    G --> M
```

### 架构分层说明

#### 1. Client Layer (Flutter App)

**Presentation Layer** (UI层):
- 职责: 负责UI渲染和用户交互
- 技术: Flutter Widgets, Material Design 3
- 关键组件:
  - Screens: 各功能页面
  - Widgets: 可复用UI组件
  - Themes: 主题配置(亮色/暗色)

**Business Logic Layer** (业务逻辑层):
- 职责: 业务规则和状态管理
- 技术: Provider状态管理
- 关键组件:
  - Providers: 状态管理器
  - Services: 业务服务
  - Use Cases: 用例实现

**Data Layer** (数据层):
- 职责: 数据访问和缓存
- 技术: Dio网络请求, Hive本地存储
- 关键组件:
  - Repositories: 数据仓库
  - Data Sources: 数据源(Remote/Local)
  - Models: 数据模型

#### 2. Backend Layer (Node.js/Express)

**API Gateway**:
- 职责: 请求路由、认证、限流
- 端口: 3000
- 中间件:
  - JWT认证中间件
  - CORS配置
  - 请求日志
  - 错误处理

**Microservices** (微服务):
- Authentication Service: 用户认证和授权
- Asset Service: 非遗资产管理和NFT操作
- Trade Service: NFT交易和稳定币兑换
- Fund Service: 传承基金管理
- Blockchain Sync Service: 链上数据同步

#### 3. Data Layer

**PostgreSQL 14+**:
- 主数据库,存储核心业务数据
- 6大数据域: 用户、资产、交易、稳定币、基金、区块链同步
- 详见: wiki/technical/database-schema.md

**Redis 7+**:
- 用途: Session存储、API缓存、实时数据
- 数据类型: String, Hash, Sorted Set
- 过期策略: TTL自动清理

#### 4. Blockchain Layer (百度超级链)

**百度超级链节点**:
- URL: https://xuper.baidu.com
- Chain: xuper
- 功能: 交易查询、区块查询、余额查询

**百度NFT API**:
- 铸造NFT: POST /rpc/2.0/smartapp/nft/issue
- 转移NFT: POST /rpc/2.0/smartapp/nft/transfer
- 查询NFT: GET /rpc/2.0/smartapp/nft/detail

**百度BOS存储**:
- Bucket: hrc-heritage-assets
- Region: 北京(bj)
- ACL: public-read (公开可读)

**百度AI评估API**:
- 文化价值评分服务
- 输入: 作品信息(材质、工艺、历史等)
- 输出: 多维度评分(历史、艺术、工艺、市场)

---

## 📱 Flutter App Architecture (Clean Architecture)

### 目录结构设计

```
lib/
├── core/                          # 核心模块
│   ├── constants/                 # 常量定义
│   │   ├── api_constants.dart    # API端点
│   │   ├── app_constants.dart    # 应用常量
│   │   └── blockchain_constants.dart  # 区块链配置
│   ├── error/                     # 错误处理
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── network/                   # 网络模块
│   │   ├── dio_client.dart       # Dio配置
│   │   └── network_info.dart     # 网络状态检测
│   ├── theme/                     # 主题配置
│   │   ├── app_theme.dart        # Material Design 3主题
│   │   ├── colors.dart           # 颜色定义
│   │   └── text_styles.dart      # 文本样式
│   └── utils/                     # 工具类
│       ├── validators.dart       # 输入验证
│       ├── formatters.dart       # 格式化工具
│       └── crypto_utils.dart     # 加密工具
│
├── features/                      # 功能模块(按业务划分)
│   ├── auth/                      # 认证模块
│   │   ├── data/
│   │   │   ├── models/           # 数据模型
│   │   │   │   └── user_model.dart
│   │   │   ├── datasources/      # 数据源
│   │   │   │   ├── auth_remote_data_source.dart
│   │   │   │   └── auth_local_data_source.dart
│   │   │   └── repositories/     # 仓库实现
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/         # 业务实体
│   │   │   │   └── user.dart
│   │   │   ├── repositories/     # 仓库接口
│   │   │   │   └── auth_repository.dart
│   │   │   └── usecases/         # 用例
│   │   │       ├── login_usecase.dart
│   │   │       ├── register_usecase.dart
│   │   │       └── logout_usecase.dart
│   │   └── presentation/
│   │       ├── providers/        # Provider状态管理
│   │       │   └── auth_provider.dart
│   │       ├── screens/          # 页面
│   │       │   ├── login_screen.dart
│   │       │   └── register_screen.dart
│   │       └── widgets/          # 组件
│   │           ├── login_form.dart
│   │           └── password_field.dart
│   │
│   ├── asset_digitization/        # 资产数字化模块
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── heritage_asset_model.dart
│   │   │   │   └── nft_model.dart
│   │   │   ├── datasources/
│   │   │   │   ├── asset_remote_data_source.dart  # 后端API
│   │   │   │   ├── baidu_nft_data_source.dart    # 百度NFT API
│   │   │   │   ├── baidu_bos_data_source.dart    # 百度BOS上传
│   │   │   │   └── baidu_ai_data_source.dart     # 百度AI评估
│   │   │   └── repositories/
│   │   │       └── asset_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── heritage_asset.dart
│   │   │   │   └── nft.dart
│   │   │   ├── repositories/
│   │   │   │   └── asset_repository.dart
│   │   │   └── usecases/
│   │   │       ├── upload_asset_image_usecase.dart
│   │   │       ├── evaluate_cultural_value_usecase.dart
│   │   │       ├── mint_nft_usecase.dart
│   │   │       └── get_user_assets_usecase.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── asset_digitization_provider.dart
│   │       ├── screens/
│   │       │   ├── asset_upload_screen.dart
│   │       │   ├── asset_detail_screen.dart
│   │       │   └── cultural_value_result_screen.dart
│   │       └── widgets/
│   │           ├── image_picker_widget.dart
│   │           ├── asset_form.dart
│   │           └── cultural_value_chart.dart
│   │
│   ├── wallet/                    # 钱包模块
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── wallet_model.dart
│   │   │   │   ├── coin_balance_model.dart
│   │   │   │   └── transaction_model.dart
│   │   │   ├── datasources/
│   │   │   │   ├── wallet_remote_data_source.dart
│   │   │   │   ├── xuper_chain_data_source.dart  # 百度超级链
│   │   │   │   └── wallet_local_data_source.dart # 私钥存储
│   │   │   └── repositories/
│   │   │       └── wallet_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── wallet.dart
│   │   │   │   ├── coin_balance.dart
│   │   │   │   └── transaction.dart
│   │   │   ├── repositories/
│   │   │   │   └── wallet_repository.dart
│   │   │   └── usecases/
│   │   │       ├── create_wallet_usecase.dart
│   │   │       ├── get_balances_usecase.dart
│   │   │       ├── transfer_coins_usecase.dart
│   │   │       ├── exchange_coins_usecase.dart
│   │   │       └── get_transaction_history_usecase.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── wallet_provider.dart
│   │       ├── screens/
│   │       │   ├── wallet_home_screen.dart
│   │       │   ├── transfer_screen.dart
│   │       │   ├── exchange_screen.dart
│   │       │   └── transaction_history_screen.dart
│   │       └── widgets/
│   │           ├── balance_card.dart
│   │           ├── coin_list_item.dart
│   │           └── transaction_list_item.dart
│   │
│   ├── marketplace/               # NFT交易市场模块
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── nft_listing_model.dart
│   │   │   │   └── trade_model.dart
│   │   │   ├── datasources/
│   │   │   │   └── marketplace_remote_data_source.dart
│   │   │   └── repositories/
│   │   │       └── marketplace_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── nft_listing.dart
│   │   │   │   └── trade.dart
│   │   │   ├── repositories/
│   │   │   │   └── marketplace_repository.dart
│   │   │   └── usecases/
│   │   │       ├── get_nft_listings_usecase.dart
│   │   │       ├── search_nfts_usecase.dart
│   │   │       ├── buy_nft_usecase.dart
│   │   │       └── list_nft_for_sale_usecase.dart
│   │   └── presentation/
│   │       ├── providers/
│   │       │   └── marketplace_provider.dart
│   │       ├── screens/
│   │       │   ├── marketplace_home_screen.dart
│   │       │   ├── nft_detail_screen.dart
│   │       │   └── search_screen.dart
│   │       └── widgets/
│   │           ├── nft_card.dart
│   │           ├── search_filter.dart
│   │           └── buy_dialog.dart
│   │
│   └── fund/                      # 传承基金模块
│       ├── data/
│       │   ├── models/
│       │   │   ├── fund_project_model.dart
│       │   │   └── fund_stats_model.dart
│       │   ├── datasources/
│       │   │   └── fund_remote_data_source.dart
│       │   └── repositories/
│       │       └── fund_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── fund_project.dart
│       │   │   └── fund_stats.dart
│       │   ├── repositories/
│       │   │   └── fund_repository.dart
│       │   └── usecases/
│       │       ├── get_fund_stats_usecase.dart
│       │       ├── submit_project_usecase.dart
│       │       └── get_my_projects_usecase.dart
│       └── presentation/
│           ├── providers/
│           │   └── fund_provider.dart
│           ├── screens/
│           │   ├── fund_home_screen.dart
│           │   ├── project_submission_screen.dart
│           │   └── project_detail_screen.dart
│           └── widgets/
│               ├── fund_stats_card.dart
│               └── project_card.dart
│
└── main.dart                      # 应用入口
```

### Provider状态管理架构

```dart
// 全局状态管理器配置
class AppProviders {
  static List<ChangeNotifierProvider> get providers => [
    // 认证状态
    ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(
        loginUseCase: di<LoginUseCase>(),
        logoutUseCase: di<LogoutUseCase>(),
      ),
    ),

    // 资产数字化状态
    ChangeNotifierProvider<AssetDigitizationProvider>(
      create: (_) => AssetDigitizationProvider(
        uploadAssetImageUseCase: di<UploadAssetImageUseCase>(),
        evaluateCulturalValueUseCase: di<EvaluateCulturalValueUseCase>(),
        mintNFTUseCase: di<MintNFTUseCase>(),
      ),
    ),

    // 钱包状态
    ChangeNotifierProvider<WalletProvider>(
      create: (_) => WalletProvider(
        getBalancesUseCase: di<GetBalancesUseCase>(),
        transferCoinsUseCase: di<TransferCoinsUseCase>(),
        exchangeCoinsUseCase: di<ExchangeCoinsUseCase>(),
      ),
    ),

    // 市场状态
    ChangeNotifierProvider<MarketplaceProvider>(
      create: (_) => MarketplaceProvider(
        getNFTListingsUseCase: di<GetNFTListingsUseCase>(),
        buyNFTUseCase: di<BuyNFTUseCase>(),
      ),
    ),

    // 基金状态
    ChangeNotifierProvider<FundProvider>(
      create: (_) => FundProvider(
        getFundStatsUseCase: di<GetFundStatsUseCase>(),
        submitProjectUseCase: di<SubmitProjectUseCase>(),
      ),
    ),
  ];
}
```

---

## 🔗 Backend API Design (Node.js/Express)

### API模块划分

#### 1. Authentication API

```javascript
// routes/auth.js
router.post('/api/auth/register', authController.register);
router.post('/api/auth/login', authController.login);
router.post('/api/auth/logout', authMiddleware, authController.logout);
router.post('/api/auth/refresh-token', authController.refreshToken);
router.get('/api/auth/me', authMiddleware, authController.getCurrentUser);
```

**API规格**:

**POST /api/auth/register** - 用户注册
```json
// Request
{
  "username": "artisan_zhang",
  "email": "zhang@example.com",
  "password": "SecurePass123!",
  "role": "artisan",
  "full_name": "张大师",
  "artisan_category": "苏绣"
}

// Response (201 Created)
{
  "success": true,
  "data": {
    "user_id": 1,
    "username": "artisan_zhang",
    "email": "zhang@example.com",
    "role": "artisan",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

**POST /api/auth/login** - 用户登录
```json
// Request
{
  "username": "artisan_zhang",
  "password": "SecurePass123!"
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "user": {
      "user_id": 1,
      "username": "artisan_zhang",
      "email": "zhang@example.com",
      "role": "artisan",
      "full_name": "张大师"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "expires_in": 3600
  }
}
```

#### 2. Asset API

```javascript
// routes/assets.js
router.post('/api/assets/upload-image', authMiddleware, uploadMiddleware, assetController.uploadImage);
router.post('/api/assets/evaluate', authMiddleware, assetController.evaluateCulturalValue);
router.post('/api/assets/mint-nft', authMiddleware, assetController.mintNFT);
router.get('/api/assets/my-assets', authMiddleware, assetController.getMyAssets);
router.get('/api/assets/:nftId', assetController.getAssetDetail);
```

**API规格**:

**POST /api/assets/upload-image** - 上传资产图片
```json
// Request (multipart/form-data)
{
  "image": File,
  "asset_name": "苏绣精品-《山水图》"
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "image_url": "https://hrc-heritage-assets.bj.bcebos.com/1696147200_asset.jpg",
    "file_size": 2048576,
    "upload_time": "2025-10-01T14:00:00Z"
  }
}
```

**POST /api/assets/evaluate** - 评估文化价值
```json
// Request
{
  "asset_info": {
    "name": "苏绣精品-《山水图》",
    "description": "清代传世苏绣作品",
    "category": "苏绣",
    "materials": ["丝线", "丝绸"],
    "techniques": ["平绣", "乱针绣"],
    "creation_date": "1890-01-15",
    "historical_background": "清末苏州绣坊作品",
    "certification": "国家级非遗认证"
  }
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "cultural_value_score": 8500,
    "breakdown": {
      "historical_value": 2550,
      "artistic_value": 2125,
      "craftsmanship_value": 2125,
      "market_value": 1700
    },
    "estimated_coin_amount": 850000,
    "coin_type": "SXC"
  }
}
```

**POST /api/assets/mint-nft** - 铸造NFT
```json
// Request
{
  "name": "苏绣精品-《山水图》",
  "description": "清代传世苏绣作品",
  "image_url": "https://hrc-heritage-assets.bj.bcebos.com/1696147200_asset.jpg",
  "category": "苏绣",
  "cultural_value_score": 8500,
  "metadata": {
    "materials": ["丝线", "丝绸"],
    "techniques": ["平绣", "乱针绣"],
    "creation_date": "1890-01-15"
  }
}

// Response (201 Created)
{
  "success": true,
  "data": {
    "nft_id": 1,
    "xuper_nft_id": "xuper_nft_abc123",
    "owner_address": "XC1234567890abcdef",
    "cultural_value_score": 8500,
    "minted_coins": 850000,
    "coin_type": "SXC",
    "tx_hash": "tx_abc123def456",
    "minted_at": "2025-10-01T14:30:00Z"
  }
}
```

#### 3. Wallet API

```javascript
// routes/wallet.js
router.post('/api/wallet/create', authMiddleware, walletController.createWallet);
router.get('/api/wallet/balances', authMiddleware, walletController.getBalances);
router.post('/api/wallet/transfer', authMiddleware, walletController.transferCoins);
router.post('/api/wallet/exchange', authMiddleware, walletController.exchangeCoins);
router.get('/api/wallet/transactions', authMiddleware, walletController.getTransactionHistory);
```

**API规格**:

**POST /api/wallet/create** - 创建钱包
```json
// Request
{
  "chain_type": "xuper"
}

// Response (201 Created)
{
  "success": true,
  "data": {
    "wallet_id": 1,
    "address": "XC1234567890abcdef",
    "public_key": "04ab12cd34...",
    "chain_type": "xuper",
    "is_primary": true,
    "created_at": "2025-10-01T10:00:00Z"
  }
}
```

**GET /api/wallet/balances** - 查询余额
```json
// Response (200 OK)
{
  "success": true,
  "data": {
    "balances": [
      {
        "coin_type": "SXC",
        "coin_name": "苏绣币",
        "balance": 850000.0,
        "frozen_balance": 0.0,
        "usd_value": 8500.0
      },
      {
        "coin_type": "GQC",
        "coin_name": "古琴币",
        "balance": 120000.0,
        "frozen_balance": 10000.0,
        "usd_value": 1800.0
      }
    ],
    "total_value_usd": 10300.0
  }
}
```

**POST /api/wallet/transfer** - 转账
```json
// Request
{
  "coin_type": "SXC",
  "to_address": "XC9876543210fedcba",
  "amount": 10000.0,
  "memo": "支付购买费用"
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "transaction_id": 123,
    "tx_hash": "tx_def456ghi789",
    "from_address": "XC1234567890abcdef",
    "to_address": "XC9876543210fedcba",
    "amount": 10000.0,
    "fee": 0.001,
    "status": "pending",
    "created_at": "2025-10-01T15:00:00Z"
  }
}
```

**POST /api/wallet/exchange** - 稳定币兑换
```json
// Request
{
  "from_coin_type": "SXC",
  "to_coin_type": "GQC",
  "amount": 1000.0
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "transaction_id": 124,
    "from_coin_type": "SXC",
    "to_coin_type": "GQC",
    "from_amount": 1000.0,
    "to_amount": 1470.0,
    "exchange_rate": 1.47,
    "fee_amount": 3.0,
    "fee_percentage": 0.3,
    "tx_hash": "tx_ghi789jkl012",
    "status": "pending",
    "created_at": "2025-10-01T15:10:00Z"
  }
}
```

#### 4. Marketplace API

```javascript
// routes/marketplace.js
router.get('/api/marketplace/listings', marketplaceController.getListings);
router.get('/api/marketplace/listings/:nftId', marketplaceController.getListingDetail);
router.post('/api/marketplace/list', authMiddleware, marketplaceController.listNFT);
router.post('/api/marketplace/buy', authMiddleware, marketplaceController.buyNFT);
router.get('/api/marketplace/search', marketplaceController.searchNFTs);
```

**API规格**:

**GET /api/marketplace/listings** - 获取NFT列表
```json
// Query Parameters
{
  "category": "苏绣",
  "min_price": 1000,
  "max_price": 100000,
  "sort_by": "price_asc",
  "page": 1,
  "page_size": 20
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "listings": [
      {
        "nft_id": 1,
        "xuper_nft_id": "xuper_nft_abc123",
        "name": "苏绣精品-《山水图》",
        "description": "清代传世苏绣作品",
        "image_url": "https://hrc-heritage-assets.bj.bcebos.com/1696147200_asset.jpg",
        "category": "苏绣",
        "cultural_value_score": 8500,
        "current_price": 850000.0,
        "coin_type": "SXC",
        "owner": {
          "user_id": 1,
          "username": "artisan_zhang",
          "full_name": "张大师"
        },
        "is_listed": true,
        "listed_at": "2025-10-01T16:00:00Z"
      }
    ],
    "pagination": {
      "current_page": 1,
      "page_size": 20,
      "total_count": 156,
      "total_pages": 8
    }
  }
}
```

**POST /api/marketplace/buy** - 购买NFT
```json
// Request
{
  "nft_id": 1,
  "price": 850000.0,
  "coin_type": "SXC"
}

// Response (200 OK)
{
  "success": true,
  "data": {
    "trade_id": 456,
    "nft_id": 1,
    "from_user_id": 1,
    "to_user_id": 2,
    "sale_price": 850000.0,
    "coin_type": "SXC",
    "royalty_amount": 42500.0,
    "platform_fee": 170000.0,
    "fund_injection": 34000.0,
    "tx_hash": "tx_mno345pqr678",
    "status": "pending",
    "created_at": "2025-10-01T16:30:00Z"
  }
}
```

#### 5. Fund API

```javascript
// routes/fund.js
router.get('/api/fund/stats', fundController.getFundStats);
router.post('/api/fund/projects', authMiddleware, fundController.submitProject);
router.get('/api/fund/projects/my', authMiddleware, fundController.getMyProjects);
router.get('/api/fund/projects/:projectId', fundController.getProjectDetail);
router.post('/api/fund/projects/:projectId/review', authMiddleware, roleMiddleware('reviewer'), fundController.reviewProject);
```

**API规格**:

**GET /api/fund/stats** - 获取基金池统计
```json
// Response (200 OK)
{
  "success": true,
  "data": {
    "total_fund_pool": 5000000.0,
    "total_allocated": 2000000.0,
    "total_disbursed": 1500000.0,
    "available_fund": 3000000.0,
    "from_transaction_fees": 4500000.0,
    "from_donations": 500000.0,
    "total_projects": 45,
    "approved_projects": 30,
    "funded_projects": 25
  }
}
```

**POST /api/fund/projects** - 提交项目申请
```json
// Request
{
  "project_name": "苏绣技艺传承培训班",
  "category": "苏绣",
  "description": "面向年轻人的苏绣技艺培训,为期6个月",
  "requested_amount": 100000.0,
  "implementation_plan": "第1-2月:基础针法教学...",
  "expected_outcomes": "培养20名苏绣新传承人",
  "timeline_months": 6
}

// Response (201 Created)
{
  "success": true,
  "data": {
    "project_id": 46,
    "project_name": "苏绣技艺传承培训班",
    "applicant_id": 1,
    "status": "pending",
    "requested_amount": 100000.0,
    "created_at": "2025-10-01T17:00:00Z"
  }
}
```

---

## 🔐 Security Design

### 1. Authentication & Authorization

#### JWT Token机制

```javascript
// 生成JWT Token
const generateToken = (user) => {
  const payload = {
    user_id: user.user_id,
    username: user.username,
    role: user.role,
    iat: Math.floor(Date.now() / 1000),
    exp: Math.floor(Date.now() / 1000) + 3600 // 1小时过期
  };

  return jwt.sign(payload, process.env.JWT_SECRET);
};

// 验证Token中间件
const authMiddleware = async (req, res, next) => {
  const token = req.headers.authorization?.replace('Bearer ', '');

  if (!token) {
    return res.status(401).json({ error: 'No token provided' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (error) {
    return res.status(401).json({ error: 'Invalid token' });
  }
};
```

#### RBAC权限控制

```javascript
// 角色权限矩阵
const permissions = {
  user: ['read:nfts', 'create:wallet', 'buy:nft'],
  artisan: ['read:nfts', 'create:wallet', 'buy:nft', 'create:nft', 'apply:fund'],
  reviewer: ['read:nfts', 'review:fund_projects'],
  admin: ['*'] // 所有权限
};

// 权限检查中间件
const requirePermission = (permission) => {
  return (req, res, next) => {
    const userRole = req.user.role;
    const userPermissions = permissions[userRole] || [];

    if (userPermissions.includes('*') || userPermissions.includes(permission)) {
      next();
    } else {
      res.status(403).json({ error: 'Insufficient permissions' });
    }
  };
};
```

### 2. Data Encryption

#### 私钥加密存储 (Flutter端)

```dart
// 使用flutter_secure_storage加密存储私钥
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class SecureKeyStorage {
  final _storage = FlutterSecureStorage();

  // 存储私钥(AES-256加密)
  Future<void> savePrivateKey(String privateKey, String password) async {
    // 使用用户密码派生加密密钥
    final key = _deriveKey(password);

    // AES加密私钥
    final encryptedKey = _aesEncrypt(privateKey, key);

    // 存储到secure storage
    await _storage.write(
      key: 'xuper_private_key',
      value: encryptedKey
    );
  }

  // 读取私钥
  Future<String?> getPrivateKey(String password) async {
    final encryptedKey = await _storage.read(key: 'xuper_private_key');

    if (encryptedKey == null) return null;

    // 解密
    final key = _deriveKey(password);
    return _aesDecrypt(encryptedKey, key);
  }

  // 从密码派生加密密钥
  String _deriveKey(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  String _aesEncrypt(String plaintext, String key) {
    // 使用crypto库AES加密
    // 实现细节省略
    return '';
  }

  String _aesDecrypt(String ciphertext, String key) {
    // 使用crypto库AES解密
    // 实现细节省略
    return '';
  }
}
```

#### API传输加密

- **HTTPS/TLS 1.3**: 所有API请求强制使用HTTPS
- **Request Signing**: 关键操作(转账、NFT转移)需要额外签名验证

### 3. Input Validation

```dart
// 输入验证工具类
class Validators {
  // 用户名验证
  static String? validateUsername(String? value) {
    if (value == null || value.isEmpty) {
      return '用户名不能为空';
    }
    if (value.length < 3 || value.length > 50) {
      return '用户名长度必须在3-50个字符之间';
    }
    if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(value)) {
      return '用户名只能包含字母、数字和下划线';
    }
    return null;
  }

  // 金额验证
  static String? validateAmount(String? value) {
    if (value == null || value.isEmpty) {
      return '金额不能为空';
    }
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return '请输入有效的金额';
    }
    if (amount > 1000000000) {
      return '金额超过最大限制';
    }
    return null;
  }

  // 百度超级链地址验证
  static String? validateXuperAddress(String? value) {
    if (value == null || value.isEmpty) {
      return '地址不能为空';
    }
    if (!value.startsWith('XC')) {
      return '无效的超级链地址格式';
    }
    if (value.length < 20) {
      return '地址长度不正确';
    }
    return null;
  }
}
```

---

## 🔄 Blockchain Integration Design

### 百度超级链服务封装

```dart
// lib/core/blockchain/xuper_chain_service.dart
import 'package:dio/dio.dart';

class XuperChainService {
  final Dio _dio;
  final String _apiKey;
  final String _secretKey;
  String? _accessToken;
  DateTime? _tokenExpiry;

  XuperChainService({
    required Dio dio,
    required String apiKey,
    required String secretKey,
  }) : _dio = dio, _apiKey = apiKey, _secretKey = secretKey;

  // 获取Access Token
  Future<String> _getAccessToken() async {
    // 如果token未过期,直接返回
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken!;
    }

    // 请求新token
    final response = await _dio.post(
      'https://aip.baidubce.com/oauth/2.0/token',
      queryParameters: {
        'grant_type': 'client_credentials',
        'client_id': _apiKey,
        'client_secret': _secretKey,
      },
    );

    _accessToken = response.data['access_token'];
    final expiresIn = response.data['expires_in'] as int;
    _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn));

    return _accessToken!;
  }

  // 铸造NFT
  Future<Map<String, dynamic>> mintNFT({
    required String name,
    required String description,
    required String imageUrl,
    required String ownerAddress,
    required Map<String, dynamic> metadata,
  }) async {
    final accessToken = await _getAccessToken();

    final response = await _dio.post(
      'https://aip.baidubce.com/rpc/2.0/smartapp/nft/issue',
      queryParameters: {'access_token': accessToken},
      data: {
        'name': name,
        'description': description,
        'image_url': imageUrl,
        'owner_address': ownerAddress,
        'metadata': jsonEncode(metadata),
        'category': 'heritage',
        'chain_type': 'xuper',
      },
    );

    if (response.statusCode == 200 && response.data['error_code'] == 0) {
      return response.data['result'];
    } else {
      throw XuperChainException(
        'NFT铸造失败: ${response.data['error_msg']}'
      );
    }
  }

  // 转移NFT
  Future<Map<String, dynamic>> transferNFT({
    required String nftId,
    required String fromAddress,
    required String toAddress,
  }) async {
    final accessToken = await _getAccessToken();

    final response = await _dio.post(
      'https://aip.baidubce.com/rpc/2.0/smartapp/nft/transfer',
      queryParameters: {'access_token': accessToken},
      data: {
        'nft_id': nftId,
        'from_address': fromAddress,
        'to_address': toAddress,
      },
    );

    if (response.statusCode == 200 && response.data['error_code'] == 0) {
      return response.data['result'];
    } else {
      throw XuperChainException(
        'NFT转移失败: ${response.data['error_msg']}'
      );
    }
  }

  // 查询NFT详情
  Future<Map<String, dynamic>> getNFTDetail(String nftId) async {
    final accessToken = await _getAccessToken();

    final response = await _dio.get(
      'https://aip.baidubce.com/rpc/2.0/smartapp/nft/detail',
      queryParameters: {
        'access_token': accessToken,
        'nft_id': nftId,
      },
    );

    if (response.statusCode == 200 && response.data['error_code'] == 0) {
      return response.data['result'];
    } else {
      throw XuperChainException(
        'NFT查询失败: ${response.data['error_msg']}'
      );
    }
  }

  // 查询用户持有的NFT列表
  Future<List<Map<String, dynamic>>> getUserNFTs(String address) async {
    final accessToken = await _getAccessToken();

    final response = await _dio.get(
      'https://aip.baidubce.com/rpc/2.0/smartapp/nft/list',
      queryParameters: {
        'access_token': accessToken,
        'owner_address': address,
        'page': 1,
        'page_size': 100,
      },
    );

    if (response.statusCode == 200 && response.data['error_code'] == 0) {
      return List<Map<String, dynamic>>.from(
        response.data['result']['nft_list']
      );
    } else {
      throw XuperChainException(
        'NFT列表查询失败: ${response.data['error_msg']}'
      );
    }
  }
}

// 自定义异常
class XuperChainException implements Exception {
  final String message;
  XuperChainException(this.message);

  @override
  String toString() => message;
}
```

### 百度BOS存储服务

```dart
// lib/core/storage/baidu_bos_service.dart
class BaiduBOSService {
  final Dio _dio;
  final String _accessKeyId;
  final String _secretAccessKey;
  final String _bucketName = 'hrc-heritage-assets';
  final String _endpoint = 'https://bj.bcebos.com';

  BaiduBOSService({
    required Dio dio,
    required String accessKeyId,
    required String secretAccessKey,
  }) : _dio = dio,
       _accessKeyId = accessKeyId,
       _secretAccessKey = secretAccessKey;

  // 上传文件
  Future<String> uploadFile(File file) async {
    // 生成唯一文件名
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final extension = file.path.split('.').last;
    final fileName = '${timestamp}_asset.$extension';

    // 生成签名
    final signature = _generateSignature('PUT', fileName);

    // 读取文件数据
    final fileData = await file.readAsBytes();

    // 上传到BOS
    final response = await _dio.put(
      '$_endpoint/$_bucketName/$fileName',
      data: fileData,
      options: Options(
        headers: {
          'Authorization': 'bce-auth-v1/$_accessKeyId/$signature',
          'Content-Type': 'application/octet-stream',
          'x-bce-acl': 'public-read', // 设置公开可读
        },
      ),
    );

    if (response.statusCode == 200) {
      return 'https://$_bucketName.bj.bcebos.com/$fileName';
    } else {
      throw BOSException('文件上传失败');
    }
  }

  // 生成BOS签名
  String _generateSignature(String method, String fileName) {
    // BOS签名算法
    // 详细实现参考百度BOS文档
    // 这里简化处理
    return 'signature';
  }
}

class BOSException implements Exception {
  final String message;
  BOSException(this.message);

  @override
  String toString() => message;
}
```

---

## 📊 Database Access Layer Design

### Repository Pattern实现

```dart
// lib/features/wallet/data/repositories/wallet_repository_impl.dart
class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;
  final XuperChainDataSource xuperChainDataSource;
  final WalletLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  WalletRepositoryImpl({
    required this.remoteDataSource,
    required this.xuperChainDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, Wallet>> createWallet(String password) async {
    if (!await networkInfo.isConnected) {
      return Left(NetworkFailure('No internet connection'));
    }

    try {
      // 1. 生成密钥对
      final privateKey = XuperCrypto.generatePrivateKey();
      final publicKey = XuperCrypto.getPublicKey(privateKey);
      final address = XuperCrypto.getAddressFromPublicKey(publicKey);

      // 2. 加密存储私钥到本地
      await localDataSource.savePrivateKey(privateKey, password);

      // 3. 调用后端API创建钱包记录
      final walletModel = await remoteDataSource.createWallet(
        address: address,
        publicKey: publicKey,
        chainType: 'xuper',
      );

      // 4. 缓存到本地
      await localDataSource.cacheWallet(walletModel);

      return Right(walletModel.toEntity());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<CoinBalance>>> getBalances() async {
    try {
      // 1. 先从缓存读取
      final cachedBalances = await localDataSource.getCachedBalances();

      // 2. 如果有网络,从后端和链上同时查询
      if (await networkInfo.isConnected) {
        final wallet = await localDataSource.getWallet();

        // 并行查询后端数据库和百度超级链
        final results = await Future.wait([
          remoteDataSource.getBalances(),
          xuperChainDataSource.getBalances(wallet.address),
        ]);

        final dbBalances = results[0] as List<CoinBalanceModel>;
        final chainBalances = results[1] as List<CoinBalanceModel>;

        // 对比链上链下数据一致性
        _validateBalanceConsistency(dbBalances, chainBalances);

        // 缓存最新数据
        await localDataSource.cacheBalances(dbBalances);

        return Right(dbBalances.map((e) => e.toEntity()).toList());
      }

      // 3. 无网络,返回缓存
      return Right(cachedBalances.map((e) => e.toEntity()).toList());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  // 验证链上链下数据一致性
  void _validateBalanceConsistency(
    List<CoinBalanceModel> dbBalances,
    List<CoinBalanceModel> chainBalances,
  ) {
    for (final dbBalance in dbBalances) {
      final chainBalance = chainBalances.firstWhere(
        (cb) => cb.coinType == dbBalance.coinType,
        orElse: () => throw DataInconsistencyException(
          'Chain balance not found for ${dbBalance.coinType}'
        ),
      );

      if ((dbBalance.balance - chainBalance.balance).abs() > 0.001) {
        // 差异超过阈值,记录警告
        logger.warning(
          'Balance mismatch for ${dbBalance.coinType}: '
          'DB=${dbBalance.balance}, Chain=${chainBalance.balance}'
        );
      }
    }
  }
}
```

---

## 🎨 UI/UX Design Patterns

### Material Design 3 主题配置

```dart
// lib/core/theme/app_theme.dart
class AppTheme {
  // 亮色主题
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6750A4), // 主色调
      brightness: Brightness.light,
    ),
    textTheme: _textTheme,
    appBarTheme: _appBarTheme(Brightness.light),
    cardTheme: _cardTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
    inputDecorationTheme: _inputDecorationTheme(Brightness.light),
  );

  // 暗色主题
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF6750A4),
      brightness: Brightness.dark,
    ),
    textTheme: _textTheme,
    appBarTheme: _appBarTheme(Brightness.dark),
    cardTheme: _cardTheme,
    elevatedButtonTheme: _elevatedButtonTheme,
    inputDecorationTheme: _inputDecorationTheme(Brightness.dark),
  );

  // 文本主题
  static TextTheme get _textTheme => const TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.25,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w400,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w500,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
    ),
  );

  // AppBar主题
  static AppBarTheme _appBarTheme(Brightness brightness) => AppBarTheme(
    centerTitle: false,
    elevation: 0,
    scrolledUnderElevation: 3,
    surfaceTintColor: Colors.transparent,
  );

  // 卡片主题
  static CardTheme get _cardTheme => CardTheme(
    elevation: 1,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    clipBehavior: Clip.antiAlias,
  );

  // 按钮主题
  static ElevatedButtonThemeData get _elevatedButtonTheme =>
      ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      elevation: 1,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
  );

  // 输入框主题
  static InputDecorationTheme _inputDecorationTheme(Brightness brightness) =>
      InputDecorationTheme(
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    floatingLabelBehavior: FloatingLabelBehavior.auto,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 12,
    ),
  );
}
```

### 关键UI组件设计

#### NFT卡片组件
```dart
// lib/features/marketplace/presentation/widgets/nft_card.dart
class NFTCard extends StatelessWidget {
  final NFTListing nft;
  final VoidCallback onTap;

  const NFTCard({
    Key? key,
    required this.nft,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NFT图片
            AspectRatio(
              aspectRatio: 1.0,
              child: CachedNetworkImage(
                imageUrl: nft.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // NFT名称
                  Text(
                    nft.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),

                  // 品类标签
                  Chip(
                    label: Text(nft.category),
                    labelStyle: const TextStyle(fontSize: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  const SizedBox(height: 8),

                  // 价格和文化价值
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '价格',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '${nft.currentPrice} ${nft.coinType}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '文化价值',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Row(
                            children: [
                              const Icon(Icons.stars, size: 16, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(
                                '${nft.culturalValueScore}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 🔄 Data Synchronization Design

### 链上链下数据同步流程

```mermaid
sequenceDiagram
    participant Backend as Backend Sync Service
    participant Xuper as 百度超级链节点
    participant DB as PostgreSQL

    loop 每5秒
        Backend->>DB: 查询last_synced_block_height
        Backend->>Xuper: 获取最新区块高度

        loop 遍历新区块
            Backend->>Xuper: 获取区块详情
            Backend->>Backend: 解析NFT/Coin事件
            Backend->>DB: 插入blockchain_events表
            Backend->>DB: 更新业务表(heritage_nfts/coin_transactions)
            Backend->>DB: 更新last_synced_block_height
        end
    end
```

### 同步服务实现

```javascript
// backend/services/blockchain_sync_service.js
class BlockchainSyncService {
  constructor(xuperClient, db) {
    this.xuperClient = xuperClient;
    this.db = db;
    this.syncInterval = 5000; // 5秒
  }

  // 启动同步服务
  async start() {
    console.log('Blockchain sync service started');

    setInterval(async () => {
      try {
        await this.syncNewBlocks();
      } catch (error) {
        console.error('Sync error:', error);
      }
    }, this.syncInterval);
  }

  // 同步新区块
  async syncNewBlocks() {
    // 1. 获取上次同步的区块高度
    const syncStatus = await this.db.query(`
      SELECT last_synced_block_height, current_block_height
      FROM blockchain_sync_status
      WHERE chain_type = 'xuper'
    `);

    const lastSyncedHeight = syncStatus.rows[0]?.last_synced_block_height || 0;

    // 2. 获取最新区块高度
    const currentHeight = await this.xuperClient.getBlockHeight();

    console.log(`Syncing blocks ${lastSyncedHeight + 1} to ${currentHeight}`);

    // 3. 逐块同步
    for (let height = lastSyncedHeight + 1; height <= currentHeight; height++) {
      await this.syncBlock(height);

      // 更新同步状态
      await this.updateSyncStatus(height, currentHeight);
    }
  }

  // 同步单个区块
  async syncBlock(blockHeight) {
    const block = await this.xuperClient.getBlockByHeight(blockHeight);

    // 遍历区块中的交易
    for (const tx of block.transactions) {
      await this.processTransaction(tx, blockHeight);
    }
  }

  // 处理交易
  async processTransaction(tx, blockHeight) {
    // 判断交易类型
    if (this.isNFTMintTransaction(tx)) {
      await this.handleNFTMint(tx, blockHeight);
    } else if (this.isNFTTransferTransaction(tx)) {
      await this.handleNFTTransfer(tx, blockHeight);
    } else if (this.isCoinTransaction(tx)) {
      await this.handleCoinTransaction(tx, blockHeight);
    }
  }

  // 处理NFT铸造事件
  async handleNFTMint(tx, blockHeight) {
    const { nft_id, owner_address, metadata, tx_hash } = tx;

    // 插入事件记录
    await this.db.query(`
      INSERT INTO blockchain_events (
        event_type, chain_type, tx_hash, block_height, event_data, created_at
      ) VALUES ($1, $2, $3, $4, $5, NOW())
      ON CONFLICT (chain_type, tx_hash, event_type) DO NOTHING
    `, ['nft_minted', 'xuper', tx_hash, blockHeight, JSON.stringify(tx)]);

    // 检查NFT是否已存在
    const existing = await this.db.query(`
      SELECT nft_id FROM heritage_nfts WHERE xuper_nft_id = $1
    `, [nft_id]);

    if (existing.rows.length > 0) {
      console.log(`NFT ${nft_id} already exists, skipping`);
      return;
    }

    // 如果是新NFT,记录警告(正常情况应该已经通过API创建)
    console.warn(`New NFT ${nft_id} found on chain but not in database`);
  }

  // 处理NFT转移事件
  async handleNFTTransfer(tx, blockHeight) {
    const { nft_id, from_address, to_address, tx_hash } = tx;

    // 插入事件记录
    await this.db.query(`
      INSERT INTO blockchain_events (
        event_type, chain_type, tx_hash, block_height, event_data, created_at
      ) VALUES ($1, $2, $3, $4, $5, NOW())
      ON CONFLICT (chain_type, tx_hash, event_type) DO NOTHING
    `, ['nft_transferred', 'xuper', tx_hash, blockHeight, JSON.stringify(tx)]);

    // 查找对应的数据库记录
    const nft = await this.db.query(`
      SELECT nft_id, owner_id
      FROM heritage_nfts
      WHERE xuper_nft_id = $1
    `, [nft_id]);

    if (nft.rows.length === 0) {
      console.warn(`NFT ${nft_id} not found in database`);
      return;
    }

    // 查找to_address对应的user_id
    const toUser = await this.db.query(`
      SELECT user_id
      FROM wallet_addresses
      WHERE address = $1
    `, [to_address]);

    if (toUser.rows.length === 0) {
      console.warn(`User with address ${to_address} not found`);
      return;
    }

    // 更新NFT所有者
    await this.db.query(`
      UPDATE heritage_nfts
      SET owner_id = $1, updated_at = NOW()
      WHERE xuper_nft_id = $2
    `, [toUser.rows[0].user_id, nft_id]);

    console.log(`NFT ${nft_id} ownership updated to user ${toUser.rows[0].user_id}`);
  }

  // 更新同步状态
  async updateSyncStatus(lastSyncedHeight, currentHeight) {
    await this.db.query(`
      INSERT INTO blockchain_sync_status (
        chain_type, last_synced_block_height, current_block_height, last_sync_at, updated_at
      ) VALUES ('xuper', $1, $2, NOW(), NOW())
      ON CONFLICT (chain_type)
      DO UPDATE SET
        last_synced_block_height = $1,
        current_block_height = $2,
        last_sync_at = NOW(),
        updated_at = NOW()
    `, [lastSyncedHeight, currentHeight]);
  }

  // 判断交易类型的辅助方法
  isNFTMintTransaction(tx) {
    return tx.contract_name === 'heritage_nft' && tx.method === 'mint';
  }

  isNFTTransferTransaction(tx) {
    return tx.contract_name === 'heritage_nft' && tx.method === 'transfer';
  }

  isCoinTransaction(tx) {
    return tx.contract_name === 'heritage_coin';
  }
}

module.exports = BlockchainSyncService;
```

---

## 📊 Performance Optimization Strategies

### 1. 前端性能优化

#### 图片懒加载和缓存
```dart
// 使用cached_network_image
CachedNetworkImage(
  imageUrl: nft.imageUrl,
  fit: BoxFit.cover,
  memCacheWidth: 800, // 限制内存缓存大小
  memCacheHeight: 800,
  placeholder: (context, url) => Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: Container(color: Colors.white),
  ),
  errorWidget: (context, url, error) => const Icon(Icons.error),
)
```

#### 列表滚动优化
```dart
// 使用ListView.builder懒加载
ListView.builder(
  itemCount: nftListings.length,
  cacheExtent: 500, // 预加载范围
  itemBuilder: (context, index) {
    return NFTCard(nft: nftListings[index]);
  },
)
```

#### Provider状态优化
```dart
// 使用Selector精确监听
Selector<WalletProvider, double>(
  selector: (_, provider) => provider.totalBalance,
  builder: (context, totalBalance, child) {
    return Text('总资产: $totalBalance');
  },
)
```

### 2. 后端性能优化

#### 数据库查询优化
```sql
-- 使用索引优化常见查询
CREATE INDEX idx_nfts_category_listed
ON heritage_nfts(category, is_listed)
WHERE is_listed = TRUE;

-- 使用EXPLAIN ANALYZE分析慢查询
EXPLAIN ANALYZE
SELECT * FROM heritage_nfts
WHERE category = '苏绣' AND is_listed = TRUE
LIMIT 20;
```

#### Redis缓存策略
```javascript
// 缓存热门NFT列表
const getCachedNFTListings = async (category, page) => {
  const cacheKey = `nft_listings:${category}:${page}`;

  // 尝试从Redis获取
  const cached = await redis.get(cacheKey);
  if (cached) {
    return JSON.parse(cached);
  }

  // 从数据库查询
  const listings = await db.query(`
    SELECT * FROM heritage_nfts
    WHERE category = $1 AND is_listed = TRUE
    ORDER BY minted_at DESC
    LIMIT 20 OFFSET $2
  `, [category, (page - 1) * 20]);

  // 缓存5分钟
  await redis.setex(cacheKey, 300, JSON.stringify(listings.rows));

  return listings.rows;
};
```

#### API响应压缩
```javascript
// 使用compression中间件
const compression = require('compression');
app.use(compression());
```

### 3. 百度超级链调用优化

#### Token缓存
```dart
// 缓存access_token避免频繁请求
class XuperChainService {
  String? _cachedToken;
  DateTime? _tokenExpiry;

  Future<String> getAccessToken() async {
    if (_cachedToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!.subtract(Duration(minutes: 5)))) {
      return _cachedToken!;
    }

    // 请求新token
    final response = await _dio.post(/* ... */);
    _cachedToken = response.data['access_token'];
    _tokenExpiry = DateTime.now().add(Duration(seconds: response.data['expires_in']));

    return _cachedToken!;
  }
}
```

#### 批量操作
```dart
// 批量查询NFT详情
Future<List<NFTDetail>> batchGetNFTDetails(List<String> nftIds) async {
  // 并发查询,限制并发数
  const batchSize = 5;
  final results = <NFTDetail>[];

  for (var i = 0; i < nftIds.length; i += batchSize) {
    final batch = nftIds.skip(i).take(batchSize);
    final batchResults = await Future.wait(
      batch.map((id) => getNFTDetail(id))
    );
    results.addAll(batchResults);
  }

  return results;
}
```

---

## 📚 Error Handling & Logging

### 错误处理策略

```dart
// lib/core/error/failures.dart
abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

class BlockchainFailure extends Failure {
  const BlockchainFailure(String message) : super(message);
}

// 用户友好错误消息映射
String mapFailureToMessage(Failure failure) {
  switch (failure.runtimeType) {
    case ServerFailure:
      return '服务器错误,请稍后重试';
    case CacheFailure:
      return '本地数据加载失败';
    case NetworkFailure:
      return '网络连接失败,请检查网络设置';
    case BlockchainFailure:
      return '区块链操作失败: ${failure.message}';
    default:
      return '未知错误';
  }
}
```

### 日志系统

```dart
// lib/core/utils/logger.dart
import 'package:logger/logger.dart';

class AppLogger {
  static final _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      printTime: true,
    ),
  );

  static void debug(String message) {
    _logger.d(message);
  }

  static void info(String message) {
    _logger.i(message);
  }

  static void warning(String message) {
    _logger.w(message);
  }

  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    _logger.e(message, error, stackTrace);
  }

  // 区块链操作专用日志
  static void blockchain(String operation, Map<String, dynamic> data) {
    _logger.i('[BLOCKCHAIN] $operation', data);
  }
}
```

---

## 🚀 Deployment Architecture

### 环境配置

```yaml
# .env.development
NODE_ENV=development
API_PORT=3000

# Supabase Database (通过MCP提供)
SUPABASE_URL=your_supabase_project_url
SUPABASE_ANON_KEY=your_supabase_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_supabase_service_role_key

# Redis (通过MCP提供,无需配置连接参数)

# JWT
JWT_SECRET=development_secret_key
JWT_EXPIRES_IN=3600

# 百度超级链
BAIDU_API_KEY=your_dev_api_key
BAIDU_SECRET_KEY=your_dev_secret_key
BAIDU_BOS_BUCKET=hrc-heritage-assets-dev
```

```yaml
# .env.production
NODE_ENV=production
API_PORT=3000

# Supabase Database (通过MCP提供)
SUPABASE_URL=your_production_supabase_url
SUPABASE_ANON_KEY=your_production_anon_key
SUPABASE_SERVICE_ROLE_KEY=your_production_service_role_key

# Redis (通过MCP提供,无需配置连接参数)

# JWT
JWT_SECRET=strong_production_secret_key
JWT_EXPIRES_IN=3600

# 百度超级链
BAIDU_API_KEY=production_api_key
BAIDU_SECRET_KEY=production_secret_key
BAIDU_BOS_BUCKET=hrc-heritage-assets
```

### Flutter环境配置

```dart
// lib/core/config/app_config.dart
class AppConfig {
  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );

  static String get apiBaseUrl {
    switch (environment) {
      case 'production':
        return 'https://api.hrcplatform.com';
      case 'staging':
        return 'https://staging-api.hrcplatform.com';
      default:
        return 'http://localhost:3000';
    }
  }

  static String get baiduApiKey {
    return const String.fromEnvironment('BAIDU_API_KEY');
  }

  static String get baiduSecretKey {
    return const String.fromEnvironment('BAIDU_SECRET_KEY');
  }
}
```

---

## 📋 Design Validation Checklist

### 需求覆盖验证

- [x] **Requirement 1: UI/UX现代化** - Material Design 3主题设计完成
- [x] **Requirement 2: 资产数字化** - 百度NFT API集成设计完成
- [x] **Requirement 3: 钱包管理** - 百度超级链钱包设计完成
- [x] **Requirement 4: NFT市场** - 市场API和UI组件设计完成
- [x] **Requirement 5: 区块链集成** - 百度超级链完整集成方案
- [x] **Requirement 6: 传承基金** - 基金管理API设计完成

### 技术规格验证

- [x] **Flutter 3.9+** - Clean Architecture分层设计
- [x] **Provider状态管理** - 全局Provider配置完成
- [x] **PostgreSQL** - 数据访问层Repository设计
- [x] **百度超级链** - XuperChainService封装完成
- [x] **百度BOS** - BaiduBOSService设计完成
- [x] **链上链下同步** - BlockchainSyncService设计完成

### 非功能性需求验证

- [x] **性能优化** - 图片缓存、列表懒加载、数据库索引
- [x] **安全设计** - JWT认证、RBAC权限、私钥加密
- [x] **错误处理** - Failure封装、用户友好提示
- [x] **日志系统** - AppLogger统一日志管理

---

## 📚 参考文档

- [requirements.md](requirements.md) - 需求文档
- [wiki/technical/blockchain-integration.md](../../wiki/technical/blockchain-integration.md) - 百度超级链集成
- [wiki/technical/database-schema.md](../../wiki/technical/database-schema.md) - 数据库设计
- [wiki/business/tokenomics.md](../../wiki/business/tokenomics.md) - 稳定币经济模型
- [wiki/implementation/project-state-tracking.md](../../wiki/implementation/project-state-tracking.md) - 项目状态追踪

---

**下一步**: 基于本设计文档创建tasks.md,将设计拆分为可执行的开发任务。

**文档维护**: 设计变更需同步更新requirements.md和相关wiki文档。

**技术支持**: architecture@hrcplatform.com
