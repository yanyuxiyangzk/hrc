
# 数据库设计方案 (PostgreSQL)

> **文档版本**: v1.0
> **创建日期**: 2025-10-01
> **最后更新**: 2025-10-01
> **数据库版本**: PostgreSQL 14+
> **维护者**: HRC后端技术团队

## 📋 文档概述

本文档详细说明HRC非遗通平台的PostgreSQL数据库设计方案,包括表结构设计、索引优化、数据关系、存储过程、以及链上链下数据同步机制。

**设计原则**:
- ✅ **数据一致性**: ACID事务保障,外键约束确保数据完整性
- ✅ **高性能**: 合理索引设计,查询优化,支持高并发访问
- ✅ **可扩展性**: 预留字段,支持未来功能扩展
- ✅ **安全性**: 敏感数据加密,SQL注入防护
- ✅ **链上链下同步**: 区块链数据与数据库数据保持一致

---

## 🏗️ 数据库架构设计

### 整体ER关系图

```mermaid
erDiagram
    users ||--o{ heritage_nfts : owns
    users ||--o{ wallet_addresses : has
    users ||--o{ nft_transfers : participates
    users ||--o{ fund_projects : applies
    heritage_nfts ||--o{ nft_transfers : traded
    heritage_nfts ||--|| nft_metadata : has
    coin_types ||--o{ coin_balances : tracks
    coin_types ||--o{ coin_transactions : uses
    users ||--o{ coin_balances : owns
    users ||--o{ coin_transactions : initiates
    fund_projects ||--o{ fund_disbursements : receives
```

### 核心数据域

HRC平台数据库分为6个核心数据域:

1. **用户域** (Users Domain): 用户账号、认证、权限
2. **资产域** (Assets Domain): 非遗NFT资产、元数据
3. **交易域** (Transactions Domain): NFT转移、交易历史
4. **稳定币域** (Stablecoins Domain): 稳定币类型、余额、转账
5. **基金域** (Fund Domain): 传承基金项目、审批、发放
6. **区块链同步域** (Blockchain Sync Domain): 链上数据同步状态

---

## 📊 核心表结构设计

### 1. 用户域 (Users Domain)

#### users - 用户表

```sql
CREATE TABLE users (
    -- 主键
    user_id BIGSERIAL PRIMARY KEY,

    -- 认证信息
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,  -- bcrypt hash

    -- 用户角色
    role VARCHAR(20) NOT NULL DEFAULT 'user',  -- 'user', 'artisan', 'reviewer', 'admin'

    -- 个人信息
    full_name VARCHAR(100),
    avatar_url TEXT,
    bio TEXT,

    -- 传承人认证信息
    is_verified_artisan BOOLEAN DEFAULT FALSE,
    artisan_category VARCHAR(50),  -- 苏绣、古琴等
    certification_document TEXT,

    -- 账号状态
    status VARCHAR(20) DEFAULT 'active',  -- 'active', 'suspended', 'deleted'
    email_verified BOOLEAN DEFAULT FALSE,
    phone_verified BOOLEAN DEFAULT FALSE,

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP WITH TIME ZONE,

    -- 索引
    CONSTRAINT users_role_check CHECK (role IN ('user', 'artisan', 'reviewer', 'admin')),
    CONSTRAINT users_status_check CHECK (status IN ('active', 'suspended', 'deleted'))
);

-- 索引优化
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_created_at ON users(created_at DESC);
```

#### wallet_addresses - 钱包地址表

```sql
CREATE TABLE wallet_addresses (
    wallet_id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,

    -- 区块链信息
    chain_type VARCHAR(20) NOT NULL,  -- 'xuper', 'ethereum' (未来扩展)
    address VARCHAR(255) NOT NULL UNIQUE,
    public_key TEXT,

    -- 钱包状态
    is_primary BOOLEAN DEFAULT FALSE,  -- 是否为主钱包
    status VARCHAR(20) DEFAULT 'active',

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT wallet_chain_type_check CHECK (chain_type IN ('xuper', 'ethereum'))
);

CREATE INDEX idx_wallet_user_id ON wallet_addresses(user_id);
CREATE INDEX idx_wallet_address ON wallet_addresses(address);
CREATE UNIQUE INDEX idx_wallet_primary ON wallet_addresses(user_id, is_primary) WHERE is_primary = TRUE;
```

---

### 2. 资产域 (Assets Domain)

#### heritage_nfts - 非遗NFT资产表

```sql
CREATE TABLE heritage_nfts (
    -- 主键
    nft_id BIGSERIAL PRIMARY KEY,

    -- 百度超级链NFT ID
    xuper_nft_id VARCHAR(255) UNIQUE NOT NULL,

    -- 所有权信息
    owner_id BIGINT NOT NULL REFERENCES users(user_id),
    creator_id BIGINT NOT NULL REFERENCES users(user_id),

    -- 基础信息
    name VARCHAR(255) NOT NULL,
    description TEXT,
    category VARCHAR(50) NOT NULL,  -- 苏绣、古琴、景泰蓝等

    -- 文化价值评分
    cultural_value_score INT NOT NULL,  -- 0-10000范围
    historical_value INT,
    artistic_value INT,
    craftsmanship_value INT,
    market_value INT,

    -- 元数据
    image_url TEXT NOT NULL,
    metadata_json JSONB,  -- 完整元数据

    -- 区块链信息
    chain_type VARCHAR(20) DEFAULT 'xuper',
    tx_hash VARCHAR(255),
    block_height BIGINT,

    -- 交易信息
    is_listed BOOLEAN DEFAULT FALSE,  -- 是否上架交易
    current_price DECIMAL(20, 8),  -- 当前标价(稳定币)

    -- 状态
    status VARCHAR(20) DEFAULT 'active',  -- 'active', 'transferred', 'burned'

    -- 时间戳
    minted_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT heritage_nfts_cultural_value_check CHECK (cultural_value_score >= 0 AND cultural_value_score <= 10000)
);

-- 索引
CREATE INDEX idx_nfts_owner ON heritage_nfts(owner_id);
CREATE INDEX idx_nfts_creator ON heritage_nfts(creator_id);
CREATE INDEX idx_nfts_category ON heritage_nfts(category);
CREATE INDEX idx_nfts_xuper_id ON heritage_nfts(xuper_nft_id);
CREATE INDEX idx_nfts_listed ON heritage_nfts(is_listed) WHERE is_listed = TRUE;
CREATE INDEX idx_nfts_minted_at ON heritage_nfts(minted_at DESC);

-- GIN索引用于JSONB查询
CREATE INDEX idx_nfts_metadata_gin ON heritage_nfts USING GIN (metadata_json);
```

#### nft_metadata - NFT元数据详情表

```sql
CREATE TABLE nft_metadata (
    metadata_id BIGSERIAL PRIMARY KEY,
    nft_id BIGINT UNIQUE NOT NULL REFERENCES heritage_nfts(nft_id) ON DELETE CASCADE,

    -- 创作信息
    creation_date DATE,
    materials TEXT[],  -- 使用材料数组
    techniques TEXT[],  -- 工艺技法数组
    dimensions VARCHAR(100),  -- 尺寸 "80cm × 60cm"

    -- 历史背景
    historical_background TEXT,
    cultural_significance TEXT,

    -- 认证信息
    certification_level VARCHAR(50),  -- 国家级、省级、市级
    certification_document_url TEXT,

    -- IPFS/BOS存储
    ipfs_cid VARCHAR(255),
    bos_storage_url TEXT,

    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_metadata_nft_id ON nft_metadata(nft_id);
```

---

### 3. 交易域 (Transactions Domain)

#### nft_transfers - NFT转移记录表

```sql
CREATE TABLE nft_transfers (
    transfer_id BIGSERIAL PRIMARY KEY,

    -- NFT信息
    nft_id BIGINT NOT NULL REFERENCES heritage_nfts(nft_id),

    -- 转移双方
    from_user_id BIGINT REFERENCES users(user_id),  -- NULL表示铸造
    to_user_id BIGINT NOT NULL REFERENCES users(user_id),
    from_address VARCHAR(255),
    to_address VARCHAR(255) NOT NULL,

    -- 交易类型
    transfer_type VARCHAR(20) NOT NULL,  -- 'mint', 'transfer', 'sale', 'gift'

    -- 价格信息(如果是销售)
    sale_price DECIMAL(20, 8),
    coin_type VARCHAR(20),  -- 使用的稳定币类型

    -- 版税信息
    royalty_amount DECIMAL(20, 8),
    royalty_recipient_id BIGINT REFERENCES users(user_id),

    -- 区块链信息
    tx_hash VARCHAR(255) NOT NULL,
    block_height BIGINT,
    chain_type VARCHAR(20) DEFAULT 'xuper',

    -- 状态
    status VARCHAR(20) DEFAULT 'pending',  -- 'pending', 'confirmed', 'failed'

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT nft_transfers_type_check CHECK (transfer_type IN ('mint', 'transfer', 'sale', 'gift')),
    CONSTRAINT nft_transfers_status_check CHECK (status IN ('pending', 'confirmed', 'failed'))
);

-- 索引
CREATE INDEX idx_transfers_nft_id ON nft_transfers(nft_id);
CREATE INDEX idx_transfers_from_user ON nft_transfers(from_user_id);
CREATE INDEX idx_transfers_to_user ON nft_transfers(to_user_id);
CREATE INDEX idx_transfers_tx_hash ON nft_transfers(tx_hash);
CREATE INDEX idx_transfers_created_at ON nft_transfers(created_at DESC);
CREATE INDEX idx_transfers_status ON nft_transfers(status);
```

---

### 4. 稳定币域 (Stablecoins Domain)

#### coin_types - 稳定币类型表

```sql
CREATE TABLE coin_types (
    coin_type_id SERIAL PRIMARY KEY,

    -- 币种信息
    symbol VARCHAR(10) UNIQUE NOT NULL,  -- 'SXC', 'GQC', 'JTC'
    name VARCHAR(100) NOT NULL,  -- '苏绣币', '古琴币', '景泰蓝币'
    category VARCHAR(50) NOT NULL,  -- 对应的非遗品类

    -- 锚定价格
    anchor_price DECIMAL(20, 8) NOT NULL,  -- 基准锚定价格

    -- 发行量控制
    total_supply DECIMAL(30, 8) DEFAULT 0,
    max_supply DECIMAL(30, 8),  -- 最大发行量上限

    -- 合约信息
    contract_address VARCHAR(255),
    chain_type VARCHAR(20) DEFAULT 'xuper',

    -- 状态
    is_active BOOLEAN DEFAULT TRUE,

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_coin_types_symbol ON coin_types(symbol);
CREATE INDEX idx_coin_types_category ON coin_types(category);
```

#### coin_balances - 稳定币余额表

```sql
CREATE TABLE coin_balances (
    balance_id BIGSERIAL PRIMARY KEY,

    -- 用户和币种
    user_id BIGINT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    coin_type_id INT NOT NULL REFERENCES coin_types(coin_type_id),

    -- 余额
    balance DECIMAL(30, 8) NOT NULL DEFAULT 0,

    -- 冻结余额(锁定中的金额)
    frozen_balance DECIMAL(30, 8) NOT NULL DEFAULT 0,

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    -- 唯一约束:每个用户每种币只有一条记录
    CONSTRAINT coin_balances_unique UNIQUE (user_id, coin_type_id),
    CONSTRAINT coin_balances_balance_check CHECK (balance >= 0),
    CONSTRAINT coin_balances_frozen_check CHECK (frozen_balance >= 0)
);

CREATE INDEX idx_balances_user_id ON coin_balances(user_id);
CREATE INDEX idx_balances_coin_type ON coin_balances(coin_type_id);
```

#### coin_transactions - 稳定币交易记录表

```sql
CREATE TABLE coin_transactions (
    transaction_id BIGSERIAL PRIMARY KEY,

    -- 交易双方
    from_user_id BIGINT REFERENCES users(user_id),  -- NULL表示铸造
    to_user_id BIGINT REFERENCES users(user_id),  -- NULL表示销毁

    -- 币种和金额
    coin_type_id INT NOT NULL REFERENCES coin_types(coin_type_id),
    amount DECIMAL(30, 8) NOT NULL,

    -- 交易类型
    transaction_type VARCHAR(20) NOT NULL,  -- 'mint', 'transfer', 'exchange', 'burn', 'fund_deposit'

    -- 关联资产(如果是从NFT铸造)
    related_nft_id BIGINT REFERENCES heritage_nfts(nft_id),

    -- 兑换信息(如果是币种兑换)
    exchange_to_coin_type_id INT REFERENCES coin_types(coin_type_id),
    exchange_rate DECIMAL(20, 8),

    -- 手续费
    fee_amount DECIMAL(30, 8) DEFAULT 0,

    -- 区块链信息
    tx_hash VARCHAR(255),
    block_height BIGINT,
    chain_type VARCHAR(20) DEFAULT 'xuper',

    -- 状态
    status VARCHAR(20) DEFAULT 'pending',

    -- 备注
    memo TEXT,

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT coin_tx_type_check CHECK (transaction_type IN ('mint', 'transfer', 'exchange', 'burn', 'fund_deposit')),
    CONSTRAINT coin_tx_status_check CHECK (status IN ('pending', 'confirmed', 'failed'))
);

-- 索引
CREATE INDEX idx_coin_tx_from_user ON coin_transactions(from_user_id);
CREATE INDEX idx_coin_tx_to_user ON coin_transactions(to_user_id);
CREATE INDEX idx_coin_tx_coin_type ON coin_transactions(coin_type_id);
CREATE INDEX idx_coin_tx_type ON coin_transactions(transaction_type);
CREATE INDEX idx_coin_tx_created_at ON coin_transactions(created_at DESC);
CREATE INDEX idx_coin_tx_tx_hash ON coin_transactions(tx_hash);
```

---

### 5. 基金域 (Fund Domain)

#### fund_projects - 传承基金项目表

```sql
CREATE TABLE fund_projects (
    project_id BIGSERIAL PRIMARY KEY,

    -- 申请人
    applicant_id BIGINT NOT NULL REFERENCES users(user_id),

    -- 项目信息
    project_name VARCHAR(255) NOT NULL,
    category VARCHAR(50) NOT NULL,  -- 非遗品类
    description TEXT NOT NULL,

    -- 资金申请
    requested_amount DECIMAL(20, 8) NOT NULL,
    approved_amount DECIMAL(20, 8),

    -- 项目计划
    implementation_plan TEXT,
    expected_outcomes TEXT,
    timeline_months INT,

    -- 审核信息
    reviewer_id BIGINT REFERENCES users(user_id),
    review_notes TEXT,
    review_score INT,  -- 评分 0-100

    -- 状态
    status VARCHAR(20) DEFAULT 'pending',  -- 'pending', 'approved', 'rejected', 'funded', 'completed'

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP WITH TIME ZONE,
    funded_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT fund_projects_status_check CHECK (status IN ('pending', 'approved', 'rejected', 'funded', 'completed'))
);

-- 索引
CREATE INDEX idx_fund_projects_applicant ON fund_projects(applicant_id);
CREATE INDEX idx_fund_projects_reviewer ON fund_projects(reviewer_id);
CREATE INDEX idx_fund_projects_status ON fund_projects(status);
CREATE INDEX idx_fund_projects_category ON fund_projects(category);
CREATE INDEX idx_fund_projects_created_at ON fund_projects(created_at DESC);
```

#### fund_disbursements - 基金发放记录表

```sql
CREATE TABLE fund_disbursements (
    disbursement_id BIGSERIAL PRIMARY KEY,

    -- 项目关联
    project_id BIGINT NOT NULL REFERENCES fund_projects(project_id),

    -- 发放金额
    amount DECIMAL(20, 8) NOT NULL,
    coin_type_id INT NOT NULL REFERENCES coin_types(coin_type_id),

    -- 收款人
    recipient_id BIGINT NOT NULL REFERENCES users(user_id),

    -- 区块链交易信息
    tx_hash VARCHAR(255),
    chain_type VARCHAR(20) DEFAULT 'xuper',

    -- 状态
    status VARCHAR(20) DEFAULT 'pending',

    -- 备注
    notes TEXT,

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    confirmed_at TIMESTAMP WITH TIME ZONE,

    CONSTRAINT fund_disbursements_status_check CHECK (status IN ('pending', 'confirmed', 'failed'))
);

CREATE INDEX idx_disbursements_project_id ON fund_disbursements(project_id);
CREATE INDEX idx_disbursements_recipient ON fund_disbursements(recipient_id);
CREATE INDEX idx_disbursements_created_at ON fund_disbursements(created_at DESC);
```

#### fund_pool_stats - 基金池统计表

```sql
CREATE TABLE fund_pool_stats (
    stat_id SERIAL PRIMARY KEY,

    -- 基金池状态
    total_pool_amount DECIMAL(30, 8) NOT NULL DEFAULT 0,  -- 总池金额
    total_allocated DECIMAL(30, 8) NOT NULL DEFAULT 0,  -- 已分配金额
    total_disbursed DECIMAL(30, 8) NOT NULL DEFAULT 0,  -- 已发放金额
    available_amount DECIMAL(30, 8) NOT NULL DEFAULT 0,  -- 可用余额

    -- 来源统计
    from_transaction_fees DECIMAL(30, 8) DEFAULT 0,  -- 来自交易手续费
    from_donations DECIMAL(30, 8) DEFAULT 0,  -- 来自捐赠

    -- 时间戳
    snapshot_date DATE NOT NULL UNIQUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_fund_stats_date ON fund_pool_stats(snapshot_date DESC);
```

---

### 6. 区块链同步域 (Blockchain Sync Domain)

#### blockchain_sync_status - 区块链同步状态表

```sql
CREATE TABLE blockchain_sync_status (
    sync_id SERIAL PRIMARY KEY,

    -- 链信息
    chain_type VARCHAR(20) NOT NULL UNIQUE,  -- 'xuper', 'ethereum'

    -- 同步状态
    last_synced_block_height BIGINT NOT NULL DEFAULT 0,
    current_block_height BIGINT,

    -- 同步进度
    is_syncing BOOLEAN DEFAULT FALSE,
    sync_progress_percentage DECIMAL(5, 2),

    -- 错误信息
    last_error TEXT,
    error_count INT DEFAULT 0,

    -- 时间戳
    last_sync_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_sync_status_chain ON blockchain_sync_status(chain_type);
```

#### blockchain_events - 区块链事件记录表

```sql
CREATE TABLE blockchain_events (
    event_id BIGSERIAL PRIMARY KEY,

    -- 事件信息
    event_type VARCHAR(50) NOT NULL,  -- 'nft_minted', 'nft_transferred', 'coin_minted', etc.
    chain_type VARCHAR(20) NOT NULL,

    -- 区块链数据
    tx_hash VARCHAR(255) NOT NULL,
    block_height BIGINT NOT NULL,
    event_data JSONB NOT NULL,  -- 完整事件数据

    -- 处理状态
    is_processed BOOLEAN DEFAULT FALSE,
    processed_at TIMESTAMP WITH TIME ZONE,

    -- 关联数据库记录
    related_table VARCHAR(50),  -- 'heritage_nfts', 'coin_transactions', etc.
    related_record_id BIGINT,

    -- 时间戳
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT blockchain_events_unique UNIQUE (chain_type, tx_hash, event_type)
);

-- 索引
CREATE INDEX idx_events_tx_hash ON blockchain_events(tx_hash);
CREATE INDEX idx_events_block_height ON blockchain_events(chain_type, block_height);
CREATE INDEX idx_events_processed ON blockchain_events(is_processed) WHERE is_processed = FALSE;
CREATE INDEX idx_events_created_at ON blockchain_events(created_at DESC);
```

---

## 🔄 存储过程和触发器

### 1. 自动更新updated_at字段

```sql
-- 通用触发器函数
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 为所有需要的表创建触发器
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_heritage_nfts_updated_at BEFORE UPDATE ON heritage_nfts
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_wallet_addresses_updated_at BEFORE UPDATE ON wallet_addresses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ... (为其他表创建类似触发器)
```

### 2. NFT转移时自动更新所有者

```sql
CREATE OR REPLACE FUNCTION update_nft_owner_on_transfer()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'confirmed' THEN
        UPDATE heritage_nfts
        SET owner_id = NEW.to_user_id,
            updated_at = CURRENT_TIMESTAMP
        WHERE nft_id = NEW.nft_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_nft_owner
    AFTER INSERT OR UPDATE ON nft_transfers
    FOR EACH ROW
    WHEN (NEW.status = 'confirmed')
    EXECUTE FUNCTION update_nft_owner_on_transfer();
```

### 3. 稳定币交易时更新余额

```sql
CREATE OR REPLACE FUNCTION update_coin_balances_on_transaction()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'confirmed' THEN
        -- 减少发送方余额
        IF NEW.from_user_id IS NOT NULL THEN
            UPDATE coin_balances
            SET balance = balance - NEW.amount,
                updated_at = CURRENT_TIMESTAMP
            WHERE user_id = NEW.from_user_id
              AND coin_type_id = NEW.coin_type_id;
        END IF;

        -- 增加接收方余额
        IF NEW.to_user_id IS NOT NULL THEN
            INSERT INTO coin_balances (user_id, coin_type_id, balance)
            VALUES (NEW.to_user_id, NEW.coin_type_id, NEW.amount)
            ON CONFLICT (user_id, coin_type_id)
            DO UPDATE SET balance = coin_balances.balance + NEW.amount,
                          updated_at = CURRENT_TIMESTAMP;
        END IF;

        -- 更新稳定币总发行量
        IF NEW.transaction_type = 'mint' THEN
            UPDATE coin_types
            SET total_supply = total_supply + NEW.amount
            WHERE coin_type_id = NEW.coin_type_id;
        ELSIF NEW.transaction_type = 'burn' THEN
            UPDATE coin_types
            SET total_supply = total_supply - NEW.amount
            WHERE coin_type_id = NEW.coin_type_id;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_coin_balances
    AFTER INSERT OR UPDATE ON coin_transactions
    FOR EACH ROW
    WHEN (NEW.status = 'confirmed')
    EXECUTE FUNCTION update_coin_balances_on_transaction();
```

### 4. 基金池自动注入(20%手续费)

```sql
CREATE OR REPLACE FUNCTION inject_fund_from_transaction_fee()
RETURNS TRIGGER AS $$
DECLARE
    fund_injection_amount DECIMAL(30, 8);
BEGIN
    IF NEW.status = 'confirmed' AND NEW.fee_amount > 0 THEN
        -- 计算20%注入基金池
        fund_injection_amount := NEW.fee_amount * 0.20;

        -- 创建基金注入交易记录
        INSERT INTO coin_transactions (
            from_user_id,
            to_user_id,
            coin_type_id,
            amount,
            transaction_type,
            status,
            memo,
            created_at,
            confirmed_at
        ) VALUES (
            NULL,  -- 来自系统
            NULL,  -- 注入基金池
            NEW.coin_type_id,
            fund_injection_amount,
            'fund_deposit',
            'confirmed',
            'Auto injection from transaction fee: ' || NEW.transaction_id,
            CURRENT_TIMESTAMP,
            CURRENT_TIMESTAMP
        );

        -- 更新基金池统计(今日数据)
        INSERT INTO fund_pool_stats (
            total_pool_amount,
            available_amount,
            from_transaction_fees,
            snapshot_date
        ) VALUES (
            fund_injection_amount,
            fund_injection_amount,
            fund_injection_amount,
            CURRENT_DATE
        )
        ON CONFLICT (snapshot_date)
        DO UPDATE SET
            total_pool_amount = fund_pool_stats.total_pool_amount + fund_injection_amount,
            available_amount = fund_pool_stats.available_amount + fund_injection_amount,
            from_transaction_fees = fund_pool_stats.from_transaction_fees + fund_injection_amount;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_inject_fund_from_fee
    AFTER INSERT OR UPDATE ON coin_transactions
    FOR EACH ROW
    WHEN (NEW.status = 'confirmed' AND NEW.fee_amount > 0)
    EXECUTE FUNCTION inject_fund_from_transaction_fee();
```

---

## 📊 常用视图

### 1. 用户资产概览视图

```sql
CREATE OR REPLACE VIEW user_asset_overview AS
SELECT
    u.user_id,
    u.username,
    u.full_name,
    COUNT(DISTINCT hn.nft_id) AS total_nfts_owned,
    COALESCE(SUM(hn.cultural_value_score), 0) AS total_cultural_value,
    COUNT(DISTINCT CASE WHEN hn.is_listed THEN hn.nft_id END) AS listed_nfts_count,
    json_agg(DISTINCT jsonb_build_object(
        'coin_symbol', ct.symbol,
        'balance', cb.balance,
        'frozen_balance', cb.frozen_balance
    )) FILTER (WHERE ct.symbol IS NOT NULL) AS coin_balances
FROM users u
LEFT JOIN heritage_nfts hn ON u.user_id = hn.owner_id AND hn.status = 'active'
LEFT JOIN coin_balances cb ON u.user_id = cb.user_id
LEFT JOIN coin_types ct ON cb.coin_type_id = ct.coin_type_id
GROUP BY u.user_id, u.username, u.full_name;
```

### 2. NFT交易历史视图

```sql
CREATE OR REPLACE VIEW nft_transaction_history AS
SELECT
    nt.transfer_id,
    nt.nft_id,
    hn.name AS nft_name,
    hn.category,
    nt.transfer_type,
    u_from.username AS from_username,
    u_to.username AS to_username,
    nt.sale_price,
    ct.symbol AS coin_symbol,
    nt.royalty_amount,
    u_royalty.username AS royalty_recipient,
    nt.tx_hash,
    nt.status,
    nt.created_at,
    nt.confirmed_at
FROM nft_transfers nt
JOIN heritage_nfts hn ON nt.nft_id = hn.nft_id
LEFT JOIN users u_from ON nt.from_user_id = u_from.user_id
JOIN users u_to ON nt.to_user_id = u_to.user_id
LEFT JOIN coin_types ct ON nt.coin_type = ct.symbol
LEFT JOIN users u_royalty ON nt.royalty_recipient_id = u_royalty.user_id
ORDER BY nt.created_at DESC;
```

### 3. 基金池实时统计视图

```sql
CREATE OR REPLACE VIEW fund_pool_realtime_stats AS
SELECT
    SUM(total_pool_amount) AS total_fund_pool,
    SUM(total_allocated) AS total_allocated,
    SUM(total_disbursed) AS total_disbursed,
    SUM(available_amount) AS available_fund,
    SUM(from_transaction_fees) AS total_from_fees,
    SUM(from_donations) AS total_from_donations,
    MAX(snapshot_date) AS latest_update_date
FROM fund_pool_stats;
```

---

## 🔐 数据安全和权限

### 1. 行级安全策略(RLS)

```sql
-- 启用RLS
ALTER TABLE heritage_nfts ENABLE ROW LEVEL SECURITY;
ALTER TABLE coin_balances ENABLE ROW LEVEL SECURITY;

-- 用户只能查看自己拥有的NFT和余额
CREATE POLICY user_own_nfts ON heritage_nfts
    FOR SELECT
    USING (owner_id = current_setting('app.current_user_id')::BIGINT);

CREATE POLICY user_own_balances ON coin_balances
    FOR SELECT
    USING (user_id = current_setting('app.current_user_id')::BIGINT);
```

### 2. 敏感数据加密

```sql
-- 安装pgcrypto扩展
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 密码加密示例(应在应用层使用bcrypt)
-- users表的password_hash字段已使用bcrypt在应用层加密

-- 私钥等敏感信息需要在应用层使用AES-256加密后存储
```

### 3. 数据库角色和权限

```sql
-- 创建应用角色
CREATE ROLE hrc_app_role;

-- 授予基本权限
GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO hrc_app_role;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO hrc_app_role;

-- 创建只读角色(用于数据分析)
CREATE ROLE hrc_readonly_role;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO hrc_readonly_role;

-- 创建后端服务用户
CREATE USER hrc_backend WITH PASSWORD 'strong_password_here';
GRANT hrc_app_role TO hrc_backend;
```

---

## 🚀 性能优化

### 1. 分区策略

对于高频写入的大表,使用分区提升性能:

```sql
-- 按月份分区nft_transfers表
CREATE TABLE nft_transfers_2025_10 PARTITION OF nft_transfers
    FOR VALUES FROM ('2025-10-01') TO ('2025-11-01');

CREATE TABLE nft_transfers_2025_11 PARTITION OF nft_transfers
    FOR VALUES FROM ('2025-11-01') TO ('2025-12-01');

-- 自动创建下月分区的函数
CREATE OR REPLACE FUNCTION create_next_month_partition()
RETURNS void AS $$
DECLARE
    next_month DATE := DATE_TRUNC('month', CURRENT_DATE + INTERVAL '1 month');
    month_after DATE := next_month + INTERVAL '1 month';
    partition_name TEXT := 'nft_transfers_' || TO_CHAR(next_month, 'YYYY_MM');
BEGIN
    EXECUTE format('CREATE TABLE IF NOT EXISTS %I PARTITION OF nft_transfers FOR VALUES FROM (%L) TO (%L)',
        partition_name, next_month, month_after);
END;
$$ LANGUAGE plpgsql;
```

### 2. 查询优化建议

```sql
-- 使用EXPLAIN ANALYZE分析慢查询
EXPLAIN ANALYZE
SELECT * FROM heritage_nfts WHERE category = '苏绣' AND is_listed = TRUE;

-- 添加复合索引优化常见查询
CREATE INDEX idx_nfts_category_listed ON heritage_nfts(category, is_listed)
    WHERE is_listed = TRUE;

-- 使用物化视图缓存复杂统计
CREATE MATERIALIZED VIEW mv_category_statistics AS
SELECT
    category,
    COUNT(*) AS total_nfts,
    AVG(cultural_value_score) AS avg_cultural_value,
    SUM(CASE WHEN is_listed THEN 1 ELSE 0 END) AS listed_count
FROM heritage_nfts
WHERE status = 'active'
GROUP BY category;

-- 定期刷新物化视图
REFRESH MATERIALIZED VIEW CONCURRENTLY mv_category_statistics;
```

### 3. 连接池配置

```javascript
// Node.js应用使用pg连接池
const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST,
  port: 5432,
  database: 'hrc_platform',
  user: 'hrc_backend',
  password: process.env.DB_PASSWORD,
  max: 20,  // 最大连接数
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000
});
```

---

## 🔄 链上链下数据同步

### 同步策略

```javascript
// 定期同步区块链数据的伪代码
class BlockchainSyncService {
  async syncNewBlocks() {
    // 1. 获取上次同步的区块高度
    const lastSyncedHeight = await db.query(`
      SELECT last_synced_block_height
      FROM blockchain_sync_status
      WHERE chain_type = 'xuper'
    `);

    // 2. 获取最新区块高度
    const currentHeight = await xuperClient.getBlockHeight();

    // 3. 同步中间的区块
    for (let height = lastSyncedHeight + 1; height <= currentHeight; height++) {
      const block = await xuperClient.getBlockByHeight(height);

      // 4. 处理区块中的事件
      for (const tx of block.transactions) {
        await this.processTransaction(tx, height);
      }

      // 5. 更新同步状态
      await db.query(`
        UPDATE blockchain_sync_status
        SET last_synced_block_height = $1,
            current_block_height = $2,
            last_sync_at = NOW()
        WHERE chain_type = 'xuper'
      `, [height, currentHeight]);
    }
  }

  async processTransaction(tx, blockHeight) {
    // 插入事件记录
    await db.query(`
      INSERT INTO blockchain_events (
        event_type, chain_type, tx_hash, block_height, event_data, created_at
      ) VALUES ($1, $2, $3, $4, $5, NOW())
      ON CONFLICT (chain_type, tx_hash, event_type) DO NOTHING
    `, [tx.event_type, 'xuper', tx.hash, blockHeight, JSON.stringify(tx)]);

    // 根据事件类型处理
    if (tx.event_type === 'nft_transferred') {
      await this.handleNFTTransfer(tx);
    } else if (tx.event_type === 'coin_minted') {
      await this.handleCoinMint(tx);
    }
  }
}
```

---

## 📚 数据库备份和恢复

### 1. 自动备份脚本

```bash
#!/bin/bash
# backup_database.sh

BACKUP_DIR="/var/backups/postgres"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_FILE="hrc_platform_${TIMESTAMP}.sql.gz"

# 创建备份
pg_dump -h localhost -U hrc_backend -d hrc_platform | gzip > "${BACKUP_DIR}/${BACKUP_FILE}"

# 保留最近7天的备份
find ${BACKUP_DIR} -name "hrc_platform_*.sql.gz" -mtime +7 -delete

# 上传到云存储(示例)
# aws s3 cp "${BACKUP_DIR}/${BACKUP_FILE}" s3://hrc-backups/
```

### 2. 恢复流程

```bash
# 恢复数据库
gunzip -c /var/backups/postgres/hrc_platform_20251001_120000.sql.gz | psql -h localhost -U hrc_backend -d hrc_platform
```

---

## 📊 数据库监控指标

### 关键监控指标

```sql
-- 表大小统计
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS total_size,
    pg_size_pretty(pg_relation_size(schemaname||'.'||tablename)) AS table_size,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename) - pg_relation_size(schemaname||'.'||tablename)) AS index_size
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- 慢查询监控
SELECT
    query,
    calls,
    total_time,
    mean_time,
    max_time
FROM pg_stat_statements
ORDER BY mean_time DESC
LIMIT 10;

-- 活跃连接数
SELECT count(*) AS active_connections
FROM pg_stat_activity
WHERE state = 'active';
```

---

## 🔄 版本迁移管理

推荐使用数据库迁移工具(如Flyway或Liquibase):

```sql
-- migrations/V1__initial_schema.sql
-- (包含上述所有CREATE TABLE语句)

-- migrations/V2__add_nft_listing_feature.sql
ALTER TABLE heritage_nfts ADD COLUMN listing_expiry_date TIMESTAMP WITH TIME ZONE;

-- migrations/V3__add_auction_support.sql
CREATE TABLE auctions (
    auction_id BIGSERIAL PRIMARY KEY,
    nft_id BIGINT NOT NULL REFERENCES heritage_nfts(nft_id),
    starting_price DECIMAL(20, 8) NOT NULL,
    current_highest_bid DECIMAL(20, 8),
    highest_bidder_id BIGINT REFERENCES users(user_id),
    ends_at TIMESTAMP WITH TIME ZONE NOT NULL,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
```

---

**文档维护**: 本文档随数据库schema变更而更新,所有迁移需经过Code Review和测试验证。

**技术支持**: database@hrcplatform.com
