# HRC非遗通技术架构设计文档

> **文档状态**：已发布
> **版本号**：v1.0
> **创建日期**：2025-09-20
> **最后更新**：2025-09-20
> **负责人**：技术架构师
> **审核人**：技术总监

## 📋 文档概述

本文档旨在为技术团队提供HRC非遗通平台的完整技术架构设计，涵盖技术栈选型、系统架构、数据库设计、API设计、安全方案等技术实现的关键要素。

## 🎯 目标读者

- **主要用户**：架构师、后端开发工程师、前端开发工程师、运维工程师、安全工程师
- **使用场景**：技术方案设计、系统开发、部署运维、安全实施、技术评审
- **前置知识**：Web开发、区块链技术、数据库设计、系统架构设计基础

---

## 🔧 技术栈选型与版本

### 统一技术栈方案

基于项目需求分析和技术调研，确定以下统一技术栈：

#### 前端技术栈
- **框架**：Flutter 3.0+ （跨平台移动应用开发）
- **编程语言**：Dart 3.0+
- **状态管理**：Riverpod 2.0+ + Provider
- **UI框架**：Material Design 3 + 自定义组件
- **网络请求**：Dio 5.0+ + Retrofit
- **本地存储**：SharedPreferences + Hive 3.0+
- **路由管理**：GoRouter 10.0+
- **动画库**：Flutter内置动画 + Rive

#### 后端技术栈
- **语言**：Node.js 18+ LTS
- **框架**：Express.js 4.18+
- **开发语言**：TypeScript 5.0+
- **API文档**：Swagger/OpenAPI 3.0
- **验证中间件**：express-validator
- **认证授权**：JWT + Passport.js
- **任务队列**：Bull + Redis
- **日志系统**：Winston + Morgan

#### 数据库技术栈
- **主数据库**：PostgreSQL 14+ （关系型数据库）
- **缓存系统**：Redis 7+ （内存数据库）
- **搜索引擎**：Elasticsearch 8.0+ （全文搜索）
- **时序数据库**：InfluxDB 2.0+ （监控数据）
- **数据库迁移**：Knex.js + PostgreSQL

#### 区块链技术栈
- **主链**：Ethereum Mainnet
- **二层网络**：Polygon (Matic Network)
- **智能合约语言**：Solidity 0.8+
- **开发框架**：Hardhat + Ethers.js
- **钱包集成**：WalletConnect + MetaMask
- **存储**：IPFS + Pinata Cloud

#### 基础设施
- **容器化**：Docker + Docker Compose
- **编排**：Kubernetes (K8s)
- **云服务**：AWS/阿里云
- **CDN**：CloudFlare
- **监控**：Prometheus + Grafana
- **CI/CD**：GitLab CI + Jenkins

## 🏗️ 系统架构设计

### 整体架构图

```mermaid
graph TB
    subgraph "客户端层"
        A[Flutter移动端]
        B[Web管理端]
        C[第三方集成]
    end

    subgraph "网关层"
        D[API网关]
        E[负载均衡]
        F[反向代理]
    end

    subgraph "服务层"
        G[用户服务]
        H[资产服务]
        I[交易服务]
        J[钱包服务]
        K[基金服务]
        L[消息服务]
    end

    subgraph "数据层"
        M[PostgreSQL主库]
        N[Redis缓存]
        O[Elasticsearch]
        P[InfluxDB]
    end

    subgraph "区块链层"
        Q[Ethereum节点]
        R[Polygon节点]
        S[智能合约]
        T[IPFS网络]
    end

    subgraph "外部服务"
        U[支付网关]
        V[短信服务]
        W[邮件服务]
        X[AI评估服务]
        Y[物联网设备]
    end

    A --> D
    B --> D
    C --> D
    D --> E
    E --> F
    F --> G
    F --> H
    F --> I
    F --> J
    F --> K
    F --> L

    G --> M
    H --> M
    I --> M
    J --> M
    K --> M
    L --> M

    G --> N
    H --> N
    I --> N
    J --> N

    H --> O
    L --> P

    I --> Q
    J --> Q
    H --> R
    I --> R
    H --> S
    I --> S
    H --> T

    J --> U
    G --> V
    G --> W
    H --> X
    H --> Y
```

### 微服务架构设计

#### 服务拆分原则
- **业务边界清晰**：按照业务领域拆分服务
- **数据独立**：每个服务拥有独立的数据库
- **松耦合**：服务间通过API通信，避免直接数据库访问
- **高内聚**：相关功能集中在同一服务内

#### 核心微服务列表

| 服务名称 | 职责范围 | 数据库 | 端口 |
|----------|----------|--------|------|
| **user-service** | 用户注册、认证、KYC、权限管理 | users、profiles | 3001 |
| **asset-service** | 资产数字化、NFT管理、评估系统 | assets、evaluations | 3002 |
| **trading-service** | 交易撮合、订单管理、价格计算 | orders、trades | 3003 |
| **wallet-service** | 钱包管理、余额、转账、充提 | wallets、transactions | 3004 |
| **foundation-service** | 传承基金、扶持项目、收益分配 | foundations、projects | 3005 |
| **notification-service** | 消息推送、邮件、短信通知 | notifications、templates | 3006 |
| **blockchain-service** | 区块链交互、智能合约调用 | 无（链上数据） | 3007 |
| **analytics-service** | 数据分析、统计报表、监控 | analytics、metrics | 3008 |

#### 服务间通信方式
- **同步通信**：HTTP/HTTPS RESTful API
- **异步通信**：Redis Pub/Sub + Message Queue
- **事件驱动**：EventBus模式处理业务事件
- **数据一致性**：分布式事务 + 最终一致性

### 分层架构设计

#### 应用层架构
```
┌─────────────────────────────────────────┐
│              表现层 (Presentation)        │
│  Flutter UI + 路由 + 状态管理 + 本地缓存   │
├─────────────────────────────────────────┤
│              应用层 (Application)         │
│  业务逻辑 + 用例协调 + 数据转换 + 验证     │
├─────────────────────────────────────────┤
│              领域层 (Domain)             │
│  核心业务实体 + 业务规则 + 领域服务       │
├─────────────────────────────────────────┤
│              基础设施层 (Infrastructure)   │
│  数据持久化 + 外部服务 + 技术实现         │
└─────────────────────────────────────────┘
```

## 🗄️ 数据库设计方案

### 数据库架构

#### 主数据库设计（PostgreSQL）

**选择PostgreSQL的原因**：
- 支持ACID事务，保证数据一致性
- 支持JSON字段，满足非结构化数据需求
- 强大的查询优化和索引机制
- 支持复杂的关系查询和聚合计算
- 良好的扩展性和高可用性

#### 核心数据模型

```mermaid
erDiagram
    USERS ||--o{ ASSETS : owns
    USERS ||--o{ WALLETS : owns
    USERS ||--o{ ORDERS : creates
    USERS ||--o{ FOUNDATION_PROJECTS : applies

    ASSETS ||--o{ ORDERS : traded
    ASSETS ||--o{ EVALUATIONS : evaluated
    ASSETS ||--o{ STABLE_COINS : backed

    ORDERS ||--o{ TRANSACTIONS : generates
    WALLETS ||--o{ WALLET_RECORDS : contains

    FOUNDATION ||--o{ FOUNDATION_PROJECTS : funds
    FOUNDATION ||--o{ REVENUE_RECORDS : receives

    USERS {
        uuid id PK
        varchar phone UK
        varchar email UK
        varchar password_hash
        varchar nickname
        varchar avatar_url
        enum user_type
        enum kyc_status
        json profile_data
        timestamp created_at
        timestamp updated_at
    }

    ASSETS {
        uuid id PK
        uuid user_id FK
        varchar name
        varchar category
        text description
        json metadata
        json images
        enum status
        decimal price
        varchar token_id
        varchar contract_address
        varchar ipfs_hash
        timestamp created_at
        timestamp updated_at
    }

    STABLE_COINS {
        uuid id PK
        varchar coin_symbol
        varchar coin_name
        varchar category
        decimal total_supply
        decimal current_price
        json price_formula
        json market_data
        timestamp created_at
        timestamp updated_at
    }

    WALLETS {
        uuid id PK
        uuid user_id FK
        varchar currency
        decimal balance
        decimal frozen_balance
        varchar address
        varchar private_key_encrypted
        timestamp created_at
        timestamp updated_at
    }

    ORDERS {
        uuid id PK
        uuid user_id FK
        uuid asset_id FK
        enum order_type
        enum side
        decimal quantity
        decimal price
        decimal filled_quantity
        enum status
        timestamp created_at
        timestamp updated_at
    }

    TRANSACTIONS {
        uuid id PK
        uuid order_id FK
        uuid buyer_id FK
        uuid seller_id FK
        uuid asset_id FK
        decimal amount
        decimal price
        decimal fee
        varchar tx_hash
        enum status
        timestamp created_at
    }

    EVALUATIONS {
        uuid id PK
        uuid asset_id FK
        uuid evaluator_id FK
        enum evaluation_type
        decimal score
        json criteria_scores
        text comments
        json supporting_docs
        timestamp created_at
    }

    FOUNDATION {
        uuid id PK
        varchar name
        decimal total_amount
        decimal available_amount
        decimal allocated_amount
        json allocation_rules
        timestamp created_at
        timestamp updated_at
    }

    FOUNDATION_PROJECTS {
        uuid id PK
        uuid foundation_id FK
        uuid applicant_id FK
        varchar title
        text description
        decimal requested_amount
        decimal approved_amount
        enum status
        json evaluation_result
        timestamp created_at
        timestamp updated_at
    }
```

#### 详细表结构设计

**用户表 (users)**
```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nickname VARCHAR(50),
    avatar_url VARCHAR(500),
    user_type ENUM('normal', 'inheritor', 'investor', 'expert', 'operator') DEFAULT 'normal',
    kyc_status ENUM('none', 'pending', 'approved', 'rejected') DEFAULT 'none',
    profile_data JSONB DEFAULT '{}',
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_type ON users(user_type);
CREATE INDEX idx_users_kyc_status ON users(kyc_status);
CREATE INDEX idx_users_created_at ON users(created_at DESC);
```

**资产表 (assets)**
```sql
CREATE TABLE assets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    name VARCHAR(200) NOT NULL,
    category VARCHAR(50) NOT NULL,
    description TEXT,
    metadata JSONB DEFAULT '{}',
    images JSONB DEFAULT '[]',
    status ENUM('draft', 'pending', 'evaluating', 'approved', 'rejected', 'trading', 'sold') DEFAULT 'draft',
    price DECIMAL(18,8) DEFAULT 0,
    token_id VARCHAR(100),
    contract_address VARCHAR(100),
    ipfs_hash VARCHAR(100),
    evaluation_score DECIMAL(3,2),
    view_count INTEGER DEFAULT 0,
    like_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX idx_assets_user_id ON assets(user_id);
CREATE INDEX idx_assets_category ON assets(category);
CREATE INDEX idx_assets_status ON assets(status);
CREATE INDEX idx_assets_price ON assets(price);
CREATE INDEX idx_assets_created_at ON assets(created_at DESC);
CREATE INDEX idx_assets_evaluation_score ON assets(evaluation_score DESC);
```

**稳定币表 (stable_coins)**
```sql
CREATE TABLE stable_coins (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    coin_symbol VARCHAR(20) UNIQUE NOT NULL,
    coin_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    total_supply DECIMAL(18,8) DEFAULT 0,
    circulating_supply DECIMAL(18,8) DEFAULT 0,
    current_price DECIMAL(18,8) DEFAULT 1.0,
    price_formula JSONB DEFAULT '{}',
    market_data JSONB DEFAULT '{}',
    contract_address VARCHAR(100),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX idx_stable_coins_symbol ON stable_coins(coin_symbol);
CREATE INDEX idx_stable_coins_category ON stable_coins(category);
CREATE INDEX idx_stable_coins_active ON stable_coins(is_active);
```

### 缓存设计（Redis）

#### 缓存策略
- **用户会话**：Session存储，TTL = 7天
- **热点数据**：资产列表、价格信息，TTL = 5分钟
- **计算结果**：评估分数、统计数据，TTL = 1小时
- **临时数据**：验证码、临时令牌，TTL = 10分钟

#### Redis数据结构设计
```redis
# 用户会话
SET user:session:{user_id} "{session_data}" EX 604800

# 资产列表缓存
SET assets:list:{page}:{category} "{assets_json}" EX 300

# 价格信息缓存
HSET prices:stable_coins coin1 "1.05" coin2 "2.3" coin3 "0.98"

# 排行榜缓存
ZADD rankings:assets:popular {score1} {asset_id1} {score2} {asset_id2}

# 计数器
INCR counter:asset:views:{asset_id}
INCR counter:user:logins:{user_id}:{date}

# 分布式锁
SET lock:order:{order_id} "locked" EX 30 NX
```

## 🔌 API接口设计与服务架构

### RESTful API设计规范

#### API设计原则
- **RESTful风格**：使用标准HTTP方法和状态码
- **版本控制**：URL路径版本控制 `/api/v1/`
- **统一响应格式**：标准化的响应体结构
- **错误处理**：统一的错误码和错误信息
- **分页机制**：标准化的分页参数和响应

#### 统一响应格式
```typescript
interface ApiResponse<T> {
  code: number;
  message: string;
  data: T;
  timestamp: number;
  request_id: string;
}

interface PaginatedResponse<T> {
  list: T[];
  pagination: {
    page: number;
    size: number;
    total: number;
    total_pages: number;
  };
}
```

### 核心API接口定义

#### 用户认证服务API

**用户注册**
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "phone": "13800138000",
  "password": "password123",
  "verify_code": "123456",
  "user_type": "normal"
}

Response:
{
  "code": 200,
  "message": "注册成功",
  "data": {
    "user_id": "uuid",
    "access_token": "jwt_token",
    "refresh_token": "refresh_token",
    "expires_in": 3600
  }
}
```

**用户登录**
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "phone": "13800138000",
  "password": "password123"
}

Response:
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "user_id": "uuid",
    "access_token": "jwt_token",
    "refresh_token": "refresh_token",
    "user_info": {
      "nickname": "用户昵称",
      "avatar": "头像URL",
      "user_type": "normal",
      "kyc_status": "approved"
    }
  }
}
```

#### 资产管理服务API

**获取资产列表**
```http
GET /api/v1/assets?page=1&size=20&category=suzhou_embroidery&sort=created_at&order=desc

Response:
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "list": [
      {
        "id": "uuid",
        "name": "苏绣作品名称",
        "category": "suzhou_embroidery",
        "price": 1000.50,
        "images": ["url1", "url2"],
        "evaluation_score": 9.5,
        "status": "trading",
        "created_at": "2025-09-20T10:00:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "total": 100,
      "total_pages": 5
    }
  }
}
```

**创建资产**
```http
POST /api/v1/assets
Content-Type: application/json
Authorization: Bearer {jwt_token}

{
  "name": "手工苏绣屏风",
  "category": "suzhou_embroidery",
  "description": "清代传承工艺",
  "metadata": {
    "material": "真丝",
    "size": "120x80cm",
    "age": "150年",
    "heritage_level": "省级"
  },
  "images": ["image_url1", "image_url2"]
}

Response:
{
  "code": 200,
  "message": "资产创建成功",
  "data": {
    "id": "uuid",
    "status": "draft",
    "created_at": "2025-09-20T10:00:00Z"
  }
}
```

#### 交易服务API

**创建订单**
```http
POST /api/v1/orders
Content-Type: application/json
Authorization: Bearer {jwt_token}

{
  "asset_id": "uuid",
  "order_type": "buy",
  "side": "buy",
  "quantity": 1,
  "price": 1000.00,
  "payment_currency": "USDT"
}

Response:
{
  "code": 200,
  "message": "订单创建成功",
  "data": {
    "order_id": "uuid",
    "status": "pending",
    "estimated_fee": 3.00,
    "expires_at": "2025-09-20T11:00:00Z"
  }
}
```

#### 钱包服务API

**获取钱包余额**
```http
GET /api/v1/wallets/balance
Authorization: Bearer {jwt_token}

Response:
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "wallets": [
      {
        "currency": "USDT",
        "balance": 10000.50,
        "frozen_balance": 100.00,
        "address": "0x1234567890abcdef"
      },
      {
        "currency": "SX_COIN",
        "balance": 50.25,
        "frozen_balance": 0,
        "address": "0xabcdef1234567890"
      }
    ],
    "total_value_usd": 10585.75
  }
}
```

### 区块链交互接口

#### 智能合约接口设计

**NFT合约接口**
```solidity
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract HeritageNFT is ERC721 {
    struct AssetMetadata {
        string name;
        string category;
        string ipfsHash;
        uint256 evaluationScore;
        address creator;
        uint256 createdAt;
    }

    mapping(uint256 => AssetMetadata) public assets;
    uint256 private _tokenIdCounter;

    function mintAsset(
        address to,
        string memory name,
        string memory category,
        string memory ipfsHash,
        uint256 evaluationScore
    ) public returns (uint256) {
        uint256 tokenId = _tokenIdCounter++;
        _mint(to, tokenId);

        assets[tokenId] = AssetMetadata({
            name: name,
            category: category,
            ipfsHash: ipfsHash,
            evaluationScore: evaluationScore,
            creator: to,
            createdAt: block.timestamp
        });

        return tokenId;
    }
}
```

**稳定币合约接口**
```solidity
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";

contract HeritageStableCoin is ERC20 {
    struct PriceFormula {
        uint256 culturalValue;
        uint256 historicalValue;
        uint256 marketValue;
        uint256 rarityValue;
    }

    string public category;
    PriceFormula public priceFormula;
    address public oracle;

    function updatePrice(PriceFormula memory newFormula) public onlyOracle {
        priceFormula = newFormula;
        emit PriceUpdated(newFormula);
    }

    function getCurrentPrice() public view returns (uint256) {
        return calculatePrice(priceFormula);
    }
}
```

#### 区块链服务API

**上链资产**
```http
POST /api/v1/blockchain/mint-nft
Content-Type: application/json
Authorization: Bearer {jwt_token}

{
  "asset_id": "uuid",
  "to_address": "0x1234567890abcdef",
  "metadata": {
    "name": "资产名称",
    "category": "category",
    "ipfs_hash": "QmHash123456"
  }
}

Response:
{
  "code": 200,
  "message": "上链成功",
  "data": {
    "tx_hash": "0xabcdef123456",
    "token_id": 12345,
    "contract_address": "0xcontract123456",
    "gas_used": 150000,
    "status": "confirmed"
  }
}
```

## 🔐 安全方案设计

### 安全架构

#### 多层安全防护体系
```
┌─────────────────────────────────────────┐
│              客户端安全层                │
│  证书锁定 + 代码混淆 + 反调试 + 本地加密   │
├─────────────────────────────────────────┤
│              传输安全层                 │
│  HTTPS/TLS1.3 + 证书透明度 + HPKP      │
├─────────────────────────────────────────┤
│              网关安全层                 │
│  WAF + DDoS防护 + 限流 + 黑白名单       │
├─────────────────────────────────────────┤
│              应用安全层                 │
│  JWT认证 + RBAC权限 + 接口加密 + 审计   │
├─────────────────────────────────────────┤
│              数据安全层                 │
│  字段加密 + 备份加密 + 访问控制 + 审计   │
├─────────────────────────────────────────┤
│              基础设施安全层              │
│  容器安全 + 网络隔离 + 主机加固 + 监控   │
└─────────────────────────────────────────┘
```

### 身份认证与授权

#### JWT Token设计
```typescript
interface JWTPayload {
  user_id: string;
  user_type: 'normal' | 'inheritor' | 'investor' | 'expert' | 'operator';
  kyc_status: 'none' | 'pending' | 'approved' | 'rejected';
  permissions: string[];
  iat: number;  // 签发时间
  exp: number;  // 过期时间
  jti: string;  // JWT ID
}

// Token配置
const JWT_CONFIG = {
  access_token_expire: '1h',
  refresh_token_expire: '7d',
  algorithm: 'RS256',
  issuer: 'hrc-heritage',
  audience: 'hrc-app'
};
```

#### RBAC权限模型
```typescript
// 角色定义
enum Role {
  NORMAL_USER = 'normal_user',
  INHERITOR = 'inheritor',
  INVESTOR = 'investor',
  EXPERT = 'expert',
  OPERATOR = 'operator',
  ADMIN = 'admin'
}

// 权限定义
enum Permission {
  // 资产权限
  ASSET_CREATE = 'asset:create',
  ASSET_EDIT = 'asset:edit',
  ASSET_DELETE = 'asset:delete',
  ASSET_APPROVE = 'asset:approve',

  // 交易权限
  TRADE_BUY = 'trade:buy',
  TRADE_SELL = 'trade:sell',
  TRADE_CANCEL = 'trade:cancel',

  // 评估权限
  EVALUATE_ASSET = 'evaluate:asset',
  EVALUATE_APPROVE = 'evaluate:approve',

  // 基金权限
  FOUNDATION_APPLY = 'foundation:apply',
  FOUNDATION_APPROVE = 'foundation:approve',
  FOUNDATION_MANAGE = 'foundation:manage',

  // 系统权限
  SYSTEM_CONFIG = 'system:config',
  USER_MANAGE = 'user:manage',
  DATA_EXPORT = 'data:export'
}

// 角色权限映射
const ROLE_PERMISSIONS = {
  [Role.NORMAL_USER]: [
    Permission.TRADE_BUY,
    Permission.TRADE_CANCEL
  ],
  [Role.INHERITOR]: [
    Permission.ASSET_CREATE,
    Permission.ASSET_EDIT,
    Permission.TRADE_SELL,
    Permission.FOUNDATION_APPLY
  ],
  [Role.INVESTOR]: [
    Permission.TRADE_BUY,
    Permission.TRADE_SELL,
    Permission.TRADE_CANCEL
  ],
  [Role.EXPERT]: [
    Permission.EVALUATE_ASSET,
    Permission.EVALUATE_APPROVE
  ]
};
```

### 数据加密方案

#### 敏感数据加密
```typescript
// 加密配置
const ENCRYPTION_CONFIG = {
  algorithm: 'aes-256-gcm',
  keyLength: 32,
  ivLength: 16,
  tagLength: 16,
  saltLength: 32
};

// 密码加密（bcrypt）
const BCRYPT_CONFIG = {
  saltRounds: 12,
  pepper: process.env.PASSWORD_PEPPER
};

// 私钥加密（RSA）
const RSA_CONFIG = {
  keySize: 2048,
  publicExponent: 0x10001,
  mgf: mgf1,
  hashAlgorithm: 'sha256'
};
```

#### 数据库字段加密
```sql
-- 加密字段设计
CREATE TABLE user_secrets (
    id UUID PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id),
    encrypted_private_key BYTEA NOT NULL,  -- AES加密的私钥
    encrypted_mnemonic BYTEA,              -- 助记词加密存储
    key_version INTEGER DEFAULT 1,         -- 密钥版本
    encryption_iv BYTEA NOT NULL,          -- 初始化向量
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### 智能合约安全

#### 合约安全检查清单
- **重入攻击防护**：使用ReentrancyGuard
- **整数溢出防护**：使用SafeMath库
- **权限控制**：严格的访问控制
- **事件日志**：关键操作记录事件
- **紧急停止**：Pausable功能
- **升级机制**：代理合约模式

#### 合约代码示例
```solidity
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

contract SecureHeritageContract is ReentrancyGuard, Pausable, AccessControl {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");

    modifier onlyMinter() {
        require(hasRole(MINTER_ROLE, msg.sender), "Must have minter role");
        _;
    }

    function secureMint(address to, uint256 tokenId)
        public
        onlyMinter
        whenNotPaused
        nonReentrant
    {
        _safeMint(to, tokenId);
        emit AssetMinted(to, tokenId, block.timestamp);
    }

    function pause() public {
        require(hasRole(PAUSER_ROLE, msg.sender), "Must have pauser role");
        _pause();
    }
}
```

## 🚀 部署架构与运维方案

### 容器化部署

#### Docker配置
```dockerfile
# Node.js服务Dockerfile
FROM node:18-alpine

WORKDIR /app

# 复制依赖文件
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# 复制源代码
COPY . .

# 构建应用
RUN npm run build

# 暴露端口
EXPOSE 3000

# 健康检查
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:3000/health || exit 1

# 启动应用
CMD ["npm", "start"]
```

#### Kubernetes部署配置
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: hrc-user-service
  labels:
    app: hrc-user-service
spec:
  replicas: 3
  selector:
    matchLabels:
      app: hrc-user-service
  template:
    metadata:
      labels:
        app: hrc-user-service
    spec:
      containers:
      - name: user-service
        image: hrc/user-service:v1.0.0
        ports:
        - containerPort: 3001
        env:
        - name: NODE_ENV
          value: "production"
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: database-secret
              key: url
        resources:
          requests:
            memory: "256Mi"
            cpu: "250m"
          limits:
            memory: "512Mi"
            cpu: "500m"
        livenessProbe:
          httpGet:
            path: /health
            port: 3001
          initialDelaySeconds: 30
          periodSeconds: 10
        readinessProbe:
          httpGet:
            path: /ready
            port: 3001
          initialDelaySeconds: 5
          periodSeconds: 5
---
apiVersion: v1
kind: Service
metadata:
  name: hrc-user-service
spec:
  selector:
    app: hrc-user-service
  ports:
  - protocol: TCP
    port: 80
    targetPort: 3001
  type: ClusterIP
```

### 监控与日志

#### 监控指标配置
```yaml
# Prometheus监控指标
metrics:
  # 系统指标
  - node_cpu_usage
  - node_memory_usage
  - node_disk_usage
  - node_network_io

  # 应用指标
  - http_request_duration_seconds
  - http_requests_total
  - database_connections_active
  - redis_operations_total

  # 业务指标
  - user_registrations_total
  - assets_created_total
  - transactions_completed_total
  - trading_volume_usd

  # 区块链指标
  - blockchain_transactions_pending
  - blockchain_gas_price_gwei
  - nft_minting_success_rate
```

#### 日志配置
```typescript
// Winston日志配置
const logger = winston.createLogger({
  level: process.env.LOG_LEVEL || 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.errors({ stack: true }),
    winston.format.json(),
    winston.format.printf(({ timestamp, level, message, service, traceId, ...meta }) => {
      return JSON.stringify({
        timestamp,
        level,
        message,
        service,
        traceId,
        ...meta
      });
    })
  ),
  defaultMeta: {
    service: 'hrc-backend',
    version: process.env.APP_VERSION
  },
  transports: [
    new winston.transports.File({ filename: 'logs/error.log', level: 'error' }),
    new winston.transports.File({ filename: 'logs/combined.log' }),
    new winston.transports.Console({
      format: winston.format.simple()
    })
  ]
});
```

### 性能优化方案

#### 数据库优化
- **读写分离**：主从复制，读操作分离到从库
- **分库分表**：按用户ID或时间维度分表
- **索引优化**：建立合适的复合索引
- **查询优化**：SQL查询优化，避免N+1问题
- **连接池管理**：合理配置数据库连接池

#### 缓存策略
- **多级缓存**：浏览器缓存 + CDN缓存 + Redis缓存 + 应用缓存
- **缓存预热**：系统启动时预加载热点数据
- **缓存更新**：Cache-Aside模式，先更新数据库再删除缓存
- **缓存穿透防护**：布隆过滤器 + 空值缓存

#### API性能优化
- **响应压缩**：gzip压缩减少传输大小
- **请求去重**：防止重复提交
- **分页优化**：游标分页替代偏移分页
- **字段选择**：GraphQL或字段过滤减少数据传输

---

## 📚 相关文档

- [项目总览](./PROJECT_OVERVIEW.md) - 项目愿景和战略规划
- [产品需求规格](./PRODUCT_REQUIREMENTS.md) - 详细功能需求和业务逻辑
- [开发任务计划](./DEVELOPMENT_PLAN.md) - 具体开发计划和时间安排
- [用户使用指南](./USER_GUIDE.md) - 用户操作指南和最佳实践
- [API接口规范](./API_SPECIFICATION.md) - 详细的API接口文档

## 📞 联系方式

- **架构问题**：[技术架构师联系方式]
- **开发问题**：[技术负责人联系方式]
- **运维问题**：[运维工程师联系方式]

## 📝 更新日志

| 版本 | 日期 | 更新内容 | 更新人 |
|------|------|----------|--------|
| v1.0 | 2025-09-20 | 初始版本创建，完整的技术架构设计 | Claude |

---

**© 2025 HRC非遗通项目组**