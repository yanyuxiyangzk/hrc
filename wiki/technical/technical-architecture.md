# 技术架构设计文档

基于Flutter DeFi+NFT应用的功能分析，设计完整的技术架构方案，支持高并发、高可用、高安全性的金融级应用需求。

## 🏗️ 整体架构概览

### 架构理念
- **微服务架构**: 模块化设计，易于扩展和维护
- **云原生**: 容器化部署，支持弹性扩缩容
- **高可用**: 多地区部署，故障自动切换
- **安全第一**: 多层次安全防护，数据加密传输存储

### 技术栈选择

#### 前端技术栈
```yaml
移动端:
  框架: Flutter 3.16+
  语言: Dart 3.2+
  状态管理: Provider + Riverpod (渐进式迁移)
  路由: GoRouter
  网络: Dio + Retrofit
  存储: Hive + Secure Storage
  图表: fl_chart + syncfusion_flutter_charts
  动画: Rive + Lottie

Web端 (管理后台):
  框架: React 18 + TypeScript
  构建工具: Vite
  UI库: Ant Design + Tailwind CSS
  状态管理: Zustand
  图表: ECharts + D3.js
  路由: React Router v6
```

#### 后端技术栈
```yaml
应用层:
  运行时: Node.js 20 LTS
  框架: Express.js + TypeScript
  API文档: Swagger/OpenAPI 3.0
  认证: JWT + OAuth2.0
  限流: Redis + express-rate-limit

数据层:
  主数据库: PostgreSQL 15
  缓存: Redis 7.0
  搜索: Elasticsearch 8.0
  消息队列: Bull + Redis
  文件存储: MinIO (S3兼容)

区块链层:
  以太坊: Web3.js + Ethers.js
  BSC: 同上
  Polygon: 同上
  钱包服务: WalletConnect + MetaMask
```

#### 基础设施
```yaml
容器化:
  容器: Docker + Docker Compose
  编排: Kubernetes
  镜像仓库: Harbor

监控运维:
  监控: Prometheus + Grafana
  日志: ELK Stack (Elasticsearch + Logstash + Kibana)
  追踪: Jaeger
  告警: AlertManager

CI/CD:
  代码仓库: GitLab
  CI/CD: GitLab CI
  制品仓库: Nexus
  部署: ArgoCD
```

## 🎯 系统架构设计

### 整体架构图

```mermaid
graph TB
    subgraph "客户端层"
        A1[Flutter Mobile App]
        A2[React Web Admin]
        A3[Third Party Apps]
    end

    subgraph "网关层"
        B1[API Gateway]
        B2[Load Balancer]
        B3[CDN]
    end

    subgraph "应用服务层"
        C1[用户服务]
        C2[钱包服务]
        C3[交易服务]
        C4[NFT服务]
        C5[DeFi服务]
        C6[通知服务]
        C7[数据分析服务]
    end

    subgraph "数据层"
        D1[PostgreSQL主库]
        D2[PostgreSQL从库]
        D3[Redis缓存]
        D4[Elasticsearch]
        D5[MinIO对象存储]
    end

    subgraph "区块链层"
        E1[Ethereum节点]
        E2[BSC节点]
        E3[Polygon节点]
        E4[IPFS存储]
    end

    subgraph "外部服务"
        F1[FCM推送]
        F2[SMS服务]
        F3[Email服务]
        F4[支付网关]
        F5[KYC服务]
    end

    A1 --> B1
    A2 --> B1
    A3 --> B1
    B1 --> B2
    B2 --> C1
    B2 --> C2
    B2 --> C3
    B2 --> C4
    B2 --> C5
    B2 --> C6
    B2 --> C7

    C1 --> D1
    C2 --> D1
    C3 --> D1
    C4 --> D1
    C5 --> D1
    C6 --> D3
    C7 --> D4

    C2 --> E1
    C2 --> E2
    C2 --> E3
    C4 --> E4

    C6 --> F1
    C1 --> F2
    C1 --> F3
    C3 --> F4
    C1 --> F5
```

### 核心模块设计

#### 1. 用户服务 (User Service)
```yaml
功能职责:
  - 用户注册登录
  - 身份认证验证
  - 权限管理
  - 用户画像分析

技术实现:
  - JWT Token认证
  - BCrypt密码加密
  - RBAC权限模型
  - 生物识别集成

数据模型:
  - users: 用户基本信息
  - user_profiles: 用户详细资料
  - user_sessions: 会话管理
  - user_permissions: 权限配置
```

#### 2. 钱包服务 (Wallet Service)
```yaml
功能职责:
  - 多币种钱包管理
  - 私钥安全存储
  - 交易签名验证
  - 跨链资产管理

技术实现:
  - HDWallet分层确定性钱包
  - AES-256私钥加密
  - 多重签名支持
  - 硬件钱包集成

数据模型:
  - wallets: 钱包信息
  - wallet_assets: 资产余额
  - transactions: 交易记录
  - transaction_signatures: 签名记录
```

#### 3. 交易服务 (Trading Service)
```yaml
功能职责:
  - 现货交易撮合
  - 订单管理
  - 市场数据推送
  - 风险控制

技术实现:
  - 内存撮合引擎
  - WebSocket实时推送
  - Redis订单缓存
  - 风控规则引擎

数据模型:
  - trading_pairs: 交易对配置
  - orders: 订单信息
  - trades: 成交记录
  - market_data: 市场数据
```

#### 4. NFT服务 (NFT Service)
```yaml
功能职责:
  - NFT铸造上链
  - 元数据管理
  - 拍卖系统
  - 版权保护

技术实现:
  - ERC-721/ERC-1155标准
  - IPFS分布式存储
  - 智能合约交互
  - 数字水印技术

数据模型:
  - nft_collections: NFT系列
  - nft_items: NFT作品
  - nft_transactions: NFT交易
  - auction_records: 拍卖记录
```

#### 5. DeFi服务 (DeFi Service)
```yaml
功能职责:
  - 质押理财管理
  - 流动性挖矿
  - 借贷协议
  - 收益计算

技术实现:
  - 智能合约自动化
  - APY算法计算
  - 风险评估模型
  - 自动复投机制

数据模型:
  - staking_pools: 质押池配置
  - staking_records: 质押记录
  - yield_calculations: 收益计算
  - risk_assessments: 风险评估
```

## 🔒 安全架构设计

### 多层次安全防护

#### 1. 网络安全层
```yaml
防护措施:
  - WAF Web应用防火墙
  - DDoS攻击防护
  - IP白名单/黑名单
  - 流量监控分析

技术实现:
  - Cloudflare WAF
  - AWS Shield
  - Nginx限流
  - Fail2ban入侵检测
```

#### 2. 应用安全层
```yaml
防护措施:
  - API接口认证
  - 请求签名验证
  - 数据加密传输
  - 敏感信息脱敏

技术实现:
  - JWT + Refresh Token
  - HMAC-SHA256签名
  - HTTPS/TLS 1.3
  - AES-256数据加密
```

#### 3. 数据安全层
```yaml
防护措施:
  - 数据库加密存储
  - 备份数据加密
  - 访问权限控制
  - 审计日志记录

技术实现:
  - TDE透明数据加密
  - GPG备份加密
  - RBAC权限模型
  - 操作日志审计
```

#### 4. 区块链安全层
```yaml
防护措施:
  - 私钥安全管理
  - 智能合约审计
  - 多重签名验证
  - 冷热钱包分离

技术实现:
  - HSM硬件安全模块
  - Solidity代码审计
  - MultiSig钱包
  - 离线签名机制
```

## 📊 数据架构设计

### 数据库设计原则
- **读写分离**: 主从复制，读写分离提升性能
- **分库分表**: 根据业务维度进行数据分片
- **数据备份**: 多地区数据备份，RTO<1小时
- **数据治理**: 数据血缘追踪，质量监控

### 核心数据模型

#### 用户相关表
```sql
-- 用户基本信息表
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    kyc_level INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 用户资料表
CREATE TABLE user_profiles (
    user_id UUID PRIMARY KEY REFERENCES users(id),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    date_of_birth DATE,
    country VARCHAR(50),
    avatar_url VARCHAR(500),
    bio TEXT,
    preferences JSONB,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 用户会话表
CREATE TABLE user_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    session_token VARCHAR(255) NOT NULL,
    device_id VARCHAR(255),
    ip_address INET,
    user_agent TEXT,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);
```

#### 钱包相关表
```sql
-- 钱包表
CREATE TABLE wallets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    address VARCHAR(42) UNIQUE NOT NULL,
    wallet_type VARCHAR(20) NOT NULL, -- hot, cold, multisig
    network VARCHAR(20) NOT NULL, -- ethereum, bsc, polygon
    encrypted_private_key TEXT,
    public_key TEXT NOT NULL,
    is_default BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 资产余额表
CREATE TABLE wallet_balances (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    wallet_id UUID NOT NULL REFERENCES wallets(id),
    token_address VARCHAR(42),
    token_symbol VARCHAR(10) NOT NULL,
    token_name VARCHAR(100) NOT NULL,
    balance DECIMAL(36,18) NOT NULL DEFAULT 0,
    locked_balance DECIMAL(36,18) NOT NULL DEFAULT 0,
    updated_at TIMESTAMP DEFAULT NOW()
);

-- 交易记录表
CREATE TABLE transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    wallet_id UUID NOT NULL REFERENCES wallets(id),
    tx_hash VARCHAR(66) UNIQUE,
    tx_type VARCHAR(20) NOT NULL, -- send, receive, swap, stake
    from_address VARCHAR(42),
    to_address VARCHAR(42),
    amount DECIMAL(36,18) NOT NULL,
    token_symbol VARCHAR(10) NOT NULL,
    gas_used DECIMAL(36,18),
    gas_price DECIMAL(36,18),
    status VARCHAR(20) DEFAULT 'pending',
    block_number BIGINT,
    block_timestamp TIMESTAMP,
    created_at TIMESTAMP DEFAULT NOW()
);
```

#### NFT相关表
```sql
-- NFT系列表
CREATE TABLE nft_collections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    creator_id UUID NOT NULL REFERENCES users(id),
    contract_address VARCHAR(42),
    name VARCHAR(255) NOT NULL,
    symbol VARCHAR(20) NOT NULL,
    description TEXT,
    cover_image_url VARCHAR(500),
    category VARCHAR(50),
    total_supply INTEGER,
    royalty_percentage DECIMAL(5,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT NOW()
);

-- NFT作品表
CREATE TABLE nft_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    collection_id UUID NOT NULL REFERENCES nft_collections(id),
    token_id BIGINT NOT NULL,
    owner_id UUID NOT NULL REFERENCES users(id),
    creator_id UUID NOT NULL REFERENCES users(id),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    image_url VARCHAR(500) NOT NULL,
    metadata_url VARCHAR(500),
    attributes JSONB,
    rarity_score DECIMAL(10,2),
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT NOW()
);

-- NFT交易表
CREATE TABLE nft_transactions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nft_item_id UUID NOT NULL REFERENCES nft_items(id),
    from_user_id UUID REFERENCES users(id),
    to_user_id UUID REFERENCES users(id),
    transaction_type VARCHAR(20) NOT NULL, -- mint, transfer, sale, auction
    price DECIMAL(36,18),
    currency VARCHAR(10),
    tx_hash VARCHAR(66),
    status VARCHAR(20) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT NOW()
);
```

#### DeFi相关表
```sql
-- 质押池配置表
CREATE TABLE staking_pools (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    token_symbol VARCHAR(10) NOT NULL,
    apy_rate DECIMAL(8,4) NOT NULL,
    lock_period_days INTEGER NOT NULL,
    min_stake_amount DECIMAL(36,18) NOT NULL,
    max_stake_amount DECIMAL(36,18),
    pool_capacity DECIMAL(36,18),
    current_staked DECIMAL(36,18) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT NOW()
);

-- 质押记录表
CREATE TABLE staking_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id),
    pool_id UUID NOT NULL REFERENCES staking_pools(id),
    staked_amount DECIMAL(36,18) NOT NULL,
    reward_amount DECIMAL(36,18) DEFAULT 0,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    auto_compound BOOLEAN DEFAULT false,
    created_at TIMESTAMP DEFAULT NOW()
);

-- 收益记录表
CREATE TABLE yield_records (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    staking_record_id UUID NOT NULL REFERENCES staking_records(id),
    yield_date DATE NOT NULL,
    yield_amount DECIMAL(36,18) NOT NULL,
    accumulated_yield DECIMAL(36,18) NOT NULL,
    apy_rate DECIMAL(8,4) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);
```

### 数据分片策略

#### 用户数据分片
```yaml
分片键: user_id的哈希值
分片数量: 16个分片
分片规则: HASH(user_id) % 16

分片表:
  - users_shard_00 到 users_shard_15
  - user_profiles_shard_00 到 user_profiles_shard_15
  - wallets_shard_00 到 wallets_shard_15
```

#### 交易数据分片
```yaml
分片键: 创建时间 (按月分片)
分片数量: 按需增加
分片规则: YYYY_MM格式

分片表:
  - transactions_2024_01
  - transactions_2024_02
  - nft_transactions_2024_01
  - nft_transactions_2024_02
```

## 🚀 性能优化策略

### 缓存策略
```yaml
Redis缓存层次:
  L1缓存 (应用内存): 热点数据, TTL=5分钟
  L2缓存 (Redis): 常用数据, TTL=1小时
  L3缓存 (CDN): 静态资源, TTL=24小时

缓存模式:
  - Cache-Aside: 用户资料、配置数据
  - Write-Through: 实时数据、交易数据
  - Write-Behind: 日志数据、统计数据
```

### 数据库优化
```yaml
查询优化:
  - 索引优化: 复合索引、部分索引
  - 查询重写: 避免N+1查询
  - 连接池: HikariCP连接池管理
  - 读写分离: 读请求路由到从库

性能监控:
  - 慢查询日志: >100ms查询记录
  - 执行计划分析: EXPLAIN查询分析
  - 索引使用率: 监控索引效果
  - 连接数监控: 连接池使用情况
```

### API性能优化
```yaml
响应时间目标:
  - P50: <200ms
  - P90: <500ms
  - P99: <1000ms

优化策略:
  - API分页: 默认限制20条记录
  - 字段筛选: 支持字段选择性返回
  - 批量接口: 减少网络往返次数
  - 异步处理: 耗时操作异步化
```

## 🔄 微服务通信

### 服务间通信方式
```yaml
同步通信:
  - HTTP/REST: 查询类操作
  - gRPC: 性能要求高的服务调用

异步通信:
  - 消息队列: 事件驱动架构
  - WebSocket: 实时数据推送
  - Webhook: 第三方服务回调

服务发现:
  - Consul: 服务注册与发现
  - 健康检查: 服务状态监控
  - 负载均衡: 智能路由策略
```

### 事件驱动架构
```yaml
事件类型:
  - 用户事件: 注册、登录、KYC完成
  - 交易事件: 订单创建、成交、取消
  - 资产事件: 充值、提现、转账
  - NFT事件: 铸造、转移、销售

消息格式:
  eventType: string
  eventId: uuid
  timestamp: iso8601
  userId: uuid
  data: object
  metadata: object
```

## 🌐 部署架构

### 容器化部署
```yaml
镜像构建:
  - 多阶段构建: 减小镜像体积
  - 基础镜像: Alpine Linux
  - 安全扫描: Trivy漏洞扫描
  - 镜像签名: Notary内容信任

容器编排:
  - Kubernetes: 生产环境编排
  - Helm: 应用包管理
  - Ingress: 流量入口管理
  - HPA: 水平自动扩缩容
```

### 环境管理
```yaml
环境划分:
  - 开发环境 (dev): 开发调试
  - 测试环境 (test): 功能测试
  - 预发环境 (staging): 生产预演
  - 生产环境 (prod): 正式运行

配置管理:
  - ConfigMap: 应用配置
  - Secret: 敏感信息
  - 环境变量: 环境特定配置
  - 配置热更新: 动态配置加载
```

这个技术架构为Flutter DeFi+NFT应用提供了完整的技术实现方案，确保系统的高性能、高可用、高安全性，支持未来的业务扩展需求。