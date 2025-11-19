# HRC非遗通技术架构文档

## 1. 架构设计

```mermaid
graph TD
    A[用户移动端 Flutter App] --> B[API网关层]
    B --> C[业务服务层]
    C --> D[数据存储层]
    C --> E[区块链服务层]
    C --> F[第三方服务层]

    subgraph "前端层"
        A
    end

    subgraph "服务层"
        B
        C
    end

    subgraph "数据层"
        D
        G[Redis缓存]
        H[文件存储]
    end

    subgraph "区块链层"
        E
        I[智能合约]
        J[IPFS存储]
    end

    subgraph "外部服务"
        F
        K[支付网关]
        L[短信服务]
        M[AI评估服务]
    end

    D --> G
    D --> H
    E --> I
    E --> J
    F --> K
    F --> L
    F --> M
```

## 2. 技术描述

* **前端**: <Flutter@3.x> + Dart

* **状态管理**: Provider/Riverpod (规划中)

* **网络请求**: Dio + 自定义拦截器

* **本地存储**: SharedPreferences + Hive

* **UI组件**: Material Design + 自定义组件

* **后端**: Node.js + Express (规划中)

* **数据库**: MongoDB + Redis

* **区块链**: Ethereum + Polygon (规划中)

## 3. 路由定义

| 路由                        | 用途               |
| ------------------------- | ---------------- |
| /welcome                  | 欢迎页面，应用介绍和用户引导   |
| /home                     | 主页，底部导航集成四大核心模块  |
| /login                    | 登录页面，用户身份验证      |
| /register                 | 注册页面，新用户账号创建     |
| /assetMarket              | 资产市场，非遗资产浏览和搜索   |
| /wallet                   | 钱包页面，资产管理和交易操作   |
| /trade                    | 交易页面，资产买卖和价格走势   |
| /profile                  | 个人中心，用户信息和设置管理   |
| /digitization             | 非遗数字化，资产信息录入     |
| /authenticationEvaluation | 认证评估，专家和AI评估     |
| /evaluationCriteria       | 评估标准，评估维度说明      |
| /assetAnchoring           | 资产锚定，区块链确权       |
| /generateToken            | 代币生成，NFT铸造和稳定币发行 |
| /onchainComplete          | 上链完成，上链结果展示      |
| /nftOnchainDetail         | NFT详情，链上信息查看     |
| /digitalCertificate       | 数字证书，权属证明展示      |
| /assetDetail              | 资产详情，详细信息和操作入口   |
| /foundation               | 传承基金，基金介绍和收益分配   |
| /nftAuction               | NFT拍卖，拍卖参与和竞价    |
| /payment                  | 支付页面，支付方式选择和确认   |
| /charity                  | 公益页面，公益项目和捐赠     |

## 4. API定义 (规划中)

### 4.1 核心API

**用户认证相关**

```
POST /api/auth/register
```

请求参数:

| 参数名        | 参数类型   | 是否必需 | 描述   |
| ---------- | ------ | ---- | ---- |
| phone      | string | true | 手机号码 |
| password   | string | true | 密码   |
| verifyCode | string | true | 验证码  |

响应参数:

| 参数名   | 参数类型   | 描述   |
| ----- | ------ | ---- |
| code  | number | 状态码  |
| data  | object | 用户信息 |
| token | string | 访问令牌 |

示例:

```json
{
  "phone": "13800138000",
  "password": "123456",
  "verifyCode": "1234"
}
```

**资产管理相关**

```
GET /api/assets/list
```

请求参数:

| 参数名      | 参数类型   | 是否必需  | 描述        |
| -------- | ------ | ----- | --------- |
| page     | number | false | 页码，默认1    |
| size     | number | false | 每页数量，默认20 |
| category | string | false | 资产分类      |

响应参数:

| 参数名   | 参数类型   | 描述     |
| ----- | ------ | ------ |
| code  | number | 状态码    |
| data  | object | 资产列表数据 |
| total | number | 总数量    |

## 5. 服务器架构图 (规划中)

```mermaid
graph TD
    A[客户端请求] --> B[负载均衡器]
    B --> C[API网关]
    C --> D[认证服务]
    C --> E[资产服务]
    C --> F[交易服务]
    C --> G[钱包服务]
    
    D --> H[用户数据库]
    E --> I[资产数据库]
    F --> J[交易数据库]
    G --> K[钱包数据库]
    
    E --> L[区块链节点]
    F --> L
    G --> L
    
    subgraph "微服务层"
        D
        E
        F
        G
    end
    
    subgraph "数据层"
        H
        I
        J
        K
        M[Redis集群]
    end
    
    subgraph "区块链层"
        L
        N[IPFS网络]
    end
```

## 6. 数据模型

### 6.1 数据模型定义

```mermaid
erDiagram
    USER ||--o{ ASSET : owns
    USER ||--o{ TRANSACTION : participates
    ASSET ||--o{ TRANSACTION : involves
    ASSET ||--o{ EVALUATION : has
    USER ||--o{ WALLET : owns
    WALLET ||--o{ WALLET_RECORD : contains

    USER {
        string id PK
        string phone
        string email
        string nickname
        string avatar
        string status
        datetime created_at
        datetime updated_at
    }
    
    ASSET {
        string id PK
        string user_id FK
        string name
        string category
        string description
        json metadata
        string status
        decimal price
        datetime created_at
    }
    
    TRANSACTION {
        string id PK
        string buyer_id FK
        string seller_id FK
        string asset_id FK
        decimal amount
        string status
        datetime created_at
    }
    
    EVALUATION {
        string id PK
        string asset_id FK
        string evaluator_id FK
        decimal score
        json criteria
        datetime created_at
    }
    
    WALLET {
        string id PK
        string user_id FK
        string currency
        decimal balance
        datetime updated_at
    }
    
    WALLET_RECORD {
        string id PK
        string wallet_id FK
        string type
        decimal amount
        string description
        datetime created_at
    }
```

### 6.2 数据定义语言

**用户表 (users)**

```sql
-- 创建用户表
CREATE TABLE users (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    phone VARCHAR(20) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nickname VARCHAR(50),
    avatar VARCHAR(255),
    status ENUM('active', 'inactive', 'banned') DEFAULT 'active',
    kyc_status ENUM('none', 'pending', 'approved', 'rejected') DEFAULT 'none',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 创建索引
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_status ON users(status);
```

**资产表 (assets)**

```sql
-- 创建资产表
CREATE TABLE assets (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id VARCHAR(36) NOT NULL,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    description TEXT,
    metadata JSON,
    images JSON,
    status ENUM('draft', 'pending', 'approved', 'rejected', 'trading') DEFAULT 'draft',
    price DECIMAL(18,8) DEFAULT 0,
    token_id VARCHAR(100),
    contract_address VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 创建索引
CREATE INDEX idx_assets_user_id ON assets(user_id);
CREATE INDEX idx_assets_category ON assets(category);
CREATE INDEX idx_assets_status ON assets(status);
CREATE INDEX idx_assets_created_at ON assets(created_at DESC);
```

**钱包表 (wallets)**

```sql
-- 创建钱包表
CREATE TABLE wallets (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    user_id VARCHAR(36) NOT NULL,
    currency VARCHAR(20) NOT NULL,
    balance DECIMAL(18,8) DEFAULT 0,
    frozen_balance DECIMAL(18,8) DEFAULT 0,
    address VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    UNIQUE KEY uk_user_currency (user_id, currency)
);

-- 初始化数据
INSERT INTO wallets (user_id, currency, balance) VALUES 
('user_001', 'USDT', 10000.00),
('user_001', 'SX_COIN', 50.00),
('user_001', 'GQ_COIN', 30.00);
```

**交易记录表 (transactions)**

```sql
-- 创建交易表
CREATE TABLE transactions (
    id VARCHAR(36) PRIMARY KEY DEFAULT (UUID()),
    buyer_id VARCHAR(36) NOT NULL,
    seller_id VARCHAR(36) NOT NULL,
    asset_id VARCHAR(36) NOT NULL,
    amount DECIMAL(18,8) NOT NULL,
    currency VARCHAR(20) NOT NULL,
```

