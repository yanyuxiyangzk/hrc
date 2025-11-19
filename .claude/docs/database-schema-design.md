# HRC非遗通平台 - 数据库Schema设计

**版本**: v1.0
**数据库**: PostgreSQL 15+ (Supabase)
**最后更新**: 2025-10-01

---

## 目录

1. [核心概念模型](#核心概念模型)
2. [表结构设计](#表结构设计)
3. [关系图](#关系图)
4. [索引策略](#索引策略)
5. [RLS策略](#rls策略)
6. [触发器和函数](#触发器和函数)

---

## 核心概念模型

### 实体关系概述

```
用户系统:
  users (用户) ──┬─► user_profiles (用户资料)
                 ├─► user_roles (用户角色)
                 └─► user_wallets (钱包地址)

非遗资产:
  heritage_assets (非遗作品) ──┬─► asset_images (作品图片)
                               ├─► asset_videos (作品视频)
                               └─► asset_evaluations (AI评估)

区块链:
  blockchain_records (链上记录) ──┬─► nft_metadata (NFT元数据)
                                  └─► nft_transactions (NFT交易)

传承基金:
  heritage_fund_transactions (基金交易)
  fund_distributions (分配记录)

系统功能:
  categories (非遗类别)
  regions (地区)
  tags (标签)
```

---

## 表结构设计

### 1. 用户系统

#### 1.1 users - 用户基础表

```sql
CREATE TABLE users (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 认证信息
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20) UNIQUE,
  password_hash VARCHAR(255) NOT NULL,

  -- 用户基本信息
  username VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(100),
  avatar_url TEXT,

  -- 用户类型
  user_type VARCHAR(20) NOT NULL DEFAULT 'viewer'
    CHECK (user_type IN ('viewer', 'inheritor', 'collector', 'admin')),

  -- 账户状态
  status VARCHAR(20) NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'inactive', 'suspended', 'deleted')),

  -- 认证状态
  is_email_verified BOOLEAN DEFAULT FALSE,
  is_phone_verified BOOLEAN DEFAULT FALSE,
  is_identity_verified BOOLEAN DEFAULT FALSE, -- 实名认证

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_login_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

-- 索引
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_user_type ON users(user_type);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_created_at ON users(created_at DESC);

-- 注释
COMMENT ON TABLE users IS '用户基础表';
COMMENT ON COLUMN users.user_type IS '用户类型: viewer(观众), inheritor(传承人), collector(收藏家), admin(管理员)';
COMMENT ON COLUMN users.status IS '账户状态: active(活跃), inactive(未激活), suspended(暂停), deleted(已删除)';
```

#### 1.2 user_profiles - 用户详细资料

```sql
CREATE TABLE user_profiles (
  -- 主键和外键
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,

  -- 个人信息
  gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
  date_of_birth DATE,
  bio TEXT,

  -- 地址信息
  country VARCHAR(50),
  province VARCHAR(50),
  city VARCHAR(50),
  address TEXT,
  postal_code VARCHAR(20),

  -- 传承人特定信息
  heritage_category VARCHAR(100), -- 非遗类别
  heritage_skill TEXT,           -- 传承技艺
  certification_number VARCHAR(100), -- 认证编号
  certification_level VARCHAR(50),   -- 认证级别(国家级/省级/市级)
  certification_date DATE,
  certification_document_url TEXT,

  -- 社交媒体
  wechat VARCHAR(50),
  weibo VARCHAR(50),
  douyin VARCHAR(50),
  website TEXT,

  -- 统计信息
  total_works_count INTEGER DEFAULT 0,
  total_nft_minted INTEGER DEFAULT 0,
  total_nft_sold INTEGER DEFAULT 0,
  total_earnings DECIMAL(20, 2) DEFAULT 0,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_user_profiles_heritage_category ON user_profiles(heritage_category);
CREATE INDEX idx_user_profiles_province ON user_profiles(province);
CREATE INDEX idx_user_profiles_city ON user_profiles(city);

COMMENT ON TABLE user_profiles IS '用户详细资料表';
COMMENT ON COLUMN user_profiles.certification_level IS '非遗传承人认证级别';
```

#### 1.3 user_wallets - 用户钱包地址

```sql
CREATE TABLE user_wallets (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 外键
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

  -- 钱包信息
  chain VARCHAR(20) NOT NULL DEFAULT 'polygon'
    CHECK (chain IN ('polygon', 'ethereum')),
  wallet_address VARCHAR(42) NOT NULL UNIQUE,

  -- 钱包状态
  is_primary BOOLEAN DEFAULT FALSE,
  is_verified BOOLEAN DEFAULT FALSE,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  verified_at TIMESTAMPTZ
);

-- 索引
CREATE INDEX idx_user_wallets_user_id ON user_wallets(user_id);
CREATE INDEX idx_user_wallets_wallet_address ON user_wallets(wallet_address);
CREATE INDEX idx_user_wallets_chain ON user_wallets(chain);

-- 唯一约束: 每个用户每条链只能有一个主钱包
CREATE UNIQUE INDEX idx_user_wallets_primary ON user_wallets(user_id, chain)
  WHERE is_primary = TRUE;

COMMENT ON TABLE user_wallets IS '用户区块链钱包地址表';
```

---

### 2. 非遗资产系统

#### 2.1 categories - 非遗类别

```sql
CREATE TABLE categories (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 类别信息
  name VARCHAR(100) NOT NULL UNIQUE,
  name_en VARCHAR(100),
  parent_id UUID REFERENCES categories(id),

  -- 描述
  description TEXT,
  icon_url TEXT,

  -- 排序和状态
  sort_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_categories_parent_id ON categories(parent_id);
CREATE INDEX idx_categories_is_active ON categories(is_active);
CREATE INDEX idx_categories_sort_order ON categories(sort_order);

COMMENT ON TABLE categories IS '非遗类别表(支持层级结构)';
COMMENT ON COLUMN categories.parent_id IS '父类别ID,NULL表示顶级类别';
```

#### 2.2 regions - 地区表

```sql
CREATE TABLE regions (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 地区信息
  name VARCHAR(100) NOT NULL,
  name_en VARCHAR(100),
  code VARCHAR(20) UNIQUE NOT NULL,
  parent_id UUID REFERENCES regions(id),

  -- 地区级别
  level INTEGER NOT NULL CHECK (level IN (1, 2, 3, 4)),
  -- 1: 省/直辖市, 2: 市, 3: 区/县, 4: 乡镇

  -- 排序
  sort_order INTEGER DEFAULT 0,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_regions_parent_id ON regions(parent_id);
CREATE INDEX idx_regions_code ON regions(code);
CREATE INDEX idx_regions_level ON regions(level);

COMMENT ON TABLE regions IS '中国行政区划表';
```

#### 2.3 heritage_assets - 非遗作品主表

```sql
CREATE TABLE heritage_assets (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 外键
  creator_id UUID NOT NULL REFERENCES users(id),
  category_id UUID NOT NULL REFERENCES categories(id),
  region_id UUID REFERENCES regions(id),

  -- 作品基本信息
  title VARCHAR(200) NOT NULL,
  title_en VARCHAR(200),
  description TEXT NOT NULL,
  description_en TEXT,

  -- 传承人信息
  artist_name VARCHAR(100) NOT NULL,
  artist_bio TEXT,

  -- 作品详情
  creation_year INTEGER,
  creation_date DATE,
  materials TEXT, -- 材料
  techniques TEXT, -- 技艺
  dimensions VARCHAR(100), -- 尺寸

  -- 文化价值
  cultural_significance TEXT,
  historical_background TEXT,

  -- AI评估分数
  ai_cultural_score DECIMAL(5, 2) CHECK (ai_cultural_score >= 0 AND ai_cultural_score <= 100),
  ai_artistic_score DECIMAL(5, 2) CHECK (ai_artistic_score >= 0 AND ai_artistic_score <= 100),
  ai_historical_score DECIMAL(5, 2) CHECK (ai_historical_score >= 0 AND ai_historical_score <= 100),
  ai_overall_score DECIMAL(5, 2) CHECK (ai_overall_score >= 0 AND ai_overall_score <= 100),

  -- 主图片和封面
  primary_image_url TEXT,
  thumbnail_url TEXT,
  cover_video_url TEXT,

  -- NFT状态
  nft_minted BOOLEAN DEFAULT FALSE,
  nft_token_id VARCHAR(100),
  nft_contract_address VARCHAR(42),

  -- 价格和交易
  price DECIMAL(20, 2),
  currency VARCHAR(10) DEFAULT 'MATIC',
  is_for_sale BOOLEAN DEFAULT FALSE,

  -- 状态
  status VARCHAR(20) NOT NULL DEFAULT 'draft'
    CHECK (status IN ('draft', 'pending_review', 'approved', 'rejected', 'archived')),

  -- 审核信息
  reviewed_by UUID REFERENCES users(id),
  reviewed_at TIMESTAMPTZ,
  review_notes TEXT,

  -- 统计数据
  view_count INTEGER DEFAULT 0,
  like_count INTEGER DEFAULT 0,
  share_count INTEGER DEFAULT 0,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  published_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

-- 索引
CREATE INDEX idx_heritage_assets_creator_id ON heritage_assets(creator_id);
CREATE INDEX idx_heritage_assets_category_id ON heritage_assets(category_id);
CREATE INDEX idx_heritage_assets_region_id ON heritage_assets(region_id);
CREATE INDEX idx_heritage_assets_status ON heritage_assets(status);
CREATE INDEX idx_heritage_assets_nft_minted ON heritage_assets(nft_minted);
CREATE INDEX idx_heritage_assets_is_for_sale ON heritage_assets(is_for_sale);
CREATE INDEX idx_heritage_assets_ai_overall_score ON heritage_assets(ai_overall_score DESC);
CREATE INDEX idx_heritage_assets_created_at ON heritage_assets(created_at DESC);
CREATE INDEX idx_heritage_assets_view_count ON heritage_assets(view_count DESC);

-- 全文搜索索引
CREATE INDEX idx_heritage_assets_search ON heritage_assets
  USING GIN (to_tsvector('simple', title || ' ' || description || ' ' || artist_name));

COMMENT ON TABLE heritage_assets IS '非遗作品主表';
COMMENT ON COLUMN heritage_assets.status IS '状态: draft(草稿), pending_review(待审核), approved(已通过), rejected(已拒绝), archived(已归档)';
```

#### 2.4 asset_images - 作品图片

```sql
CREATE TABLE asset_images (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 外键
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,

  -- 图片信息
  image_url TEXT NOT NULL,
  thumbnail_url TEXT,
  original_filename VARCHAR(255),

  -- 图片元数据
  file_size INTEGER, -- 字节
  width INTEGER,
  height INTEGER,
  format VARCHAR(10),

  -- 存储信息
  storage_provider VARCHAR(20) DEFAULT 'bos' CHECK (storage_provider IN ('bos', 'ipfs')),
  ipfs_cid VARCHAR(100),
  bos_object_key TEXT,

  -- 排序
  sort_order INTEGER DEFAULT 0,
  is_primary BOOLEAN DEFAULT FALSE,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_asset_images_asset_id ON asset_images(asset_id);
CREATE INDEX idx_asset_images_sort_order ON asset_images(asset_id, sort_order);

COMMENT ON TABLE asset_images IS '非遗作品图片表';
```

#### 2.5 asset_videos - 作品视频

```sql
CREATE TABLE asset_videos (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 外键
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,

  -- 视频信息
  video_url TEXT NOT NULL,
  thumbnail_url TEXT,
  original_filename VARCHAR(255),

  -- 视频元数据
  file_size INTEGER,
  duration INTEGER, -- 秒
  width INTEGER,
  height INTEGER,
  format VARCHAR(10),

  -- 存储信息
  storage_provider VARCHAR(20) DEFAULT 'bos',
  bos_object_key TEXT,

  -- 排序
  sort_order INTEGER DEFAULT 0,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_asset_videos_asset_id ON asset_videos(asset_id);

COMMENT ON TABLE asset_videos IS '非遗作品视频表';
```

#### 2.6 asset_evaluations - AI评估记录

```sql
CREATE TABLE asset_evaluations (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 外键
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,

  -- 评估类型
  evaluation_type VARCHAR(50) NOT NULL
    CHECK (evaluation_type IN ('cultural_value', 'artistic_value', 'historical_value', 'comprehensive')),

  -- 评估结果
  score DECIMAL(5, 2) NOT NULL CHECK (score >= 0 AND score <= 100),
  confidence DECIMAL(5, 2) CHECK (confidence >= 0 AND confidence <= 1),

  -- 详细分析
  analysis JSONB,
  keywords TEXT[],

  -- 评估来源
  ai_model VARCHAR(50) DEFAULT 'baidu_ai_evaluation',
  ai_version VARCHAR(20),

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_asset_evaluations_asset_id ON asset_evaluations(asset_id);
CREATE INDEX idx_asset_evaluations_type ON asset_evaluations(evaluation_type);
CREATE INDEX idx_asset_evaluations_created_at ON asset_evaluations(created_at DESC);

COMMENT ON TABLE asset_evaluations IS 'AI评估记录表';
```

---

### 3. 区块链系统

#### 3.1 blockchain_records - 区块链记录

```sql
CREATE TABLE blockchain_records (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 外键
  asset_id UUID NOT NULL REFERENCES heritage_assets(id),
  owner_id UUID NOT NULL REFERENCES users(id),

  -- 区块链信息
  chain VARCHAR(20) NOT NULL DEFAULT 'polygon'
    CHECK (chain IN ('polygon', 'ethereum')),
  network VARCHAR(20) NOT NULL DEFAULT 'mainnet'
    CHECK (network IN ('mainnet', 'testnet', 'mumbai')),

  -- NFT信息
  token_id VARCHAR(100) NOT NULL,
  contract_address VARCHAR(42) NOT NULL,

  -- 元数据
  metadata_uri TEXT NOT NULL,
  metadata_cid VARCHAR(100), -- IPFS CID
  image_cid VARCHAR(100),

  -- 交易信息
  tx_hash VARCHAR(66) NOT NULL UNIQUE,
  block_number INTEGER,

  -- Gas信息
  gas_used INTEGER DEFAULT 0,
  gas_price VARCHAR(50),
  gas_cost DECIMAL(30, 18) DEFAULT 0, -- Wei

  -- 所有权
  owner_address VARCHAR(42) NOT NULL,

  -- 状态
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'confirmed', 'failed')),

  -- 时间戳
  minted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ,

  -- 额外元数据
  metadata JSONB
);

-- 索引
CREATE INDEX idx_blockchain_records_asset_id ON blockchain_records(asset_id);
CREATE INDEX idx_blockchain_records_owner_id ON blockchain_records(owner_id);
CREATE INDEX idx_blockchain_records_chain_network ON blockchain_records(chain, network);
CREATE INDEX idx_blockchain_records_token_id ON blockchain_records(token_id);
CREATE INDEX idx_blockchain_records_contract_address ON blockchain_records(contract_address);
CREATE INDEX idx_blockchain_records_tx_hash ON blockchain_records(tx_hash);
CREATE INDEX idx_blockchain_records_owner_address ON blockchain_records(owner_address);
CREATE INDEX idx_blockchain_records_status ON blockchain_records(status);

-- 唯一约束
CREATE UNIQUE INDEX idx_blockchain_records_unique_nft
  ON blockchain_records(chain, network, contract_address, token_id);

COMMENT ON TABLE blockchain_records IS '区块链NFT记录表';
```

#### 3.2 nft_transactions - NFT交易记录

```sql
CREATE TABLE nft_transactions (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 外键
  nft_id UUID NOT NULL REFERENCES blockchain_records(id),
  asset_id UUID NOT NULL REFERENCES heritage_assets(id),

  -- 交易方
  from_user_id UUID REFERENCES users(id),
  to_user_id UUID REFERENCES users(id),
  from_address VARCHAR(42) NOT NULL,
  to_address VARCHAR(42) NOT NULL,

  -- 交易类型
  transaction_type VARCHAR(20) NOT NULL
    CHECK (transaction_type IN ('mint', 'transfer', 'sale', 'burn')),

  -- 价格信息
  price DECIMAL(30, 18),
  currency VARCHAR(10) DEFAULT 'MATIC',
  price_usd DECIMAL(20, 2),

  -- 版税和手续费
  royalty_amount DECIMAL(30, 18) DEFAULT 0,
  platform_fee DECIMAL(30, 18) DEFAULT 0,
  fund_contribution DECIMAL(30, 18) DEFAULT 0,

  -- 区块链信息
  chain VARCHAR(20) NOT NULL DEFAULT 'polygon',
  tx_hash VARCHAR(66) NOT NULL UNIQUE,
  block_number INTEGER,

  -- 状态
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'confirmed', 'failed')),

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ
);

-- 索引
CREATE INDEX idx_nft_transactions_nft_id ON nft_transactions(nft_id);
CREATE INDEX idx_nft_transactions_asset_id ON nft_transactions(asset_id);
CREATE INDEX idx_nft_transactions_from_user_id ON nft_transactions(from_user_id);
CREATE INDEX idx_nft_transactions_to_user_id ON nft_transactions(to_user_id);
CREATE INDEX idx_nft_transactions_type ON nft_transactions(transaction_type);
CREATE INDEX idx_nft_transactions_created_at ON nft_transactions(created_at DESC);
CREATE INDEX idx_nft_transactions_tx_hash ON nft_transactions(tx_hash);

COMMENT ON TABLE nft_transactions IS 'NFT交易记录表';
```

---

### 4. 传承基金系统

#### 4.1 heritage_fund_transactions - 基金交易

```sql
CREATE TABLE heritage_fund_transactions (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 交易类型
  transaction_type VARCHAR(20) NOT NULL
    CHECK (transaction_type IN ('deposit', 'withdrawal', 'allocation', 'distribution')),

  -- 关联信息
  user_id UUID REFERENCES users(id),
  nft_transaction_id UUID REFERENCES nft_transactions(id),

  -- 金额
  amount DECIMAL(30, 18) NOT NULL,
  currency VARCHAR(10) DEFAULT 'MATIC',
  amount_usd DECIMAL(20, 2),

  -- 来源/目标
  from_address VARCHAR(42),
  to_address VARCHAR(42),

  -- 区块链信息
  chain VARCHAR(20) DEFAULT 'polygon',
  tx_hash VARCHAR(66),
  block_number INTEGER,

  -- 描述
  description TEXT,

  -- 状态
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'confirmed', 'failed')),

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ
);

-- 索引
CREATE INDEX idx_fund_transactions_user_id ON heritage_fund_transactions(user_id);
CREATE INDEX idx_fund_transactions_type ON heritage_fund_transactions(transaction_type);
CREATE INDEX idx_fund_transactions_created_at ON heritage_fund_transactions(created_at DESC);
CREATE INDEX idx_fund_transactions_tx_hash ON heritage_fund_transactions(tx_hash);

COMMENT ON TABLE heritage_fund_transactions IS '传承基金交易记录表';
```

#### 4.2 fund_distributions - 基金分配记录

```sql
CREATE TABLE fund_distributions (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 接收人
  recipient_user_id UUID NOT NULL REFERENCES users(id),
  recipient_address VARCHAR(42) NOT NULL,

  -- 分配信息
  amount DECIMAL(30, 18) NOT NULL,
  currency VARCHAR(10) DEFAULT 'MATIC',
  reason TEXT,

  -- 批次信息
  batch_id UUID,
  distribution_date DATE NOT NULL,

  -- 区块链信息
  fund_transaction_id UUID REFERENCES heritage_fund_transactions(id),
  tx_hash VARCHAR(66),

  -- 状态
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'processing', 'completed', 'failed')),

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  processed_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ
);

-- 索引
CREATE INDEX idx_fund_distributions_recipient ON fund_distributions(recipient_user_id);
CREATE INDEX idx_fund_distributions_batch ON fund_distributions(batch_id);
CREATE INDEX idx_fund_distributions_date ON fund_distributions(distribution_date DESC);
CREATE INDEX idx_fund_distributions_status ON fund_distributions(status);

COMMENT ON TABLE fund_distributions IS '传承基金分配记录表';
```

---

### 5. 辅助表

#### 5.1 tags - 标签表

```sql
CREATE TABLE tags (
  -- 主键
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

  -- 标签信息
  name VARCHAR(50) NOT NULL UNIQUE,
  name_en VARCHAR(50),

  -- 使用统计
  usage_count INTEGER DEFAULT 0,

  -- 时间戳
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 索引
CREATE INDEX idx_tags_usage_count ON tags(usage_count DESC);

COMMENT ON TABLE tags IS '标签表';
```

#### 5.2 asset_tags - 作品标签关联

```sql
CREATE TABLE asset_tags (
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,
  tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  PRIMARY KEY (asset_id, tag_id)
);

-- 索引
CREATE INDEX idx_asset_tags_tag_id ON asset_tags(tag_id);

COMMENT ON TABLE asset_tags IS '作品标签关联表';
```

---

## 关系图总结

```
users ────┬──► user_profiles
          ├──► user_wallets
          ├──► heritage_assets (creator)
          └──► blockchain_records (owner)

heritage_assets ────┬──► asset_images
                    ├──► asset_videos
                    ├──► asset_evaluations
                    ├──► asset_tags
                    └──► blockchain_records

blockchain_records ────► nft_transactions

nft_transactions ────► heritage_fund_transactions

heritage_fund_transactions ────► fund_distributions
```

---

## 设计原则

1. **UUID主键**: 所有表使用UUID而非自增ID,便于分布式系统和数据迁移
2. **软删除**: 重要表包含`deleted_at`字段,支持软删除
3. **审计字段**: 所有表包含`created_at`和`updated_at`时间戳
4. **外键约束**: 使用外键保证数据完整性
5. **CHECK约束**: 使用CHECK约束限制枚举值
6. **索引优化**: 根据查询模式创建合适的索引
7. **JSONB**: 使用JSONB存储灵活的元数据
8. **全文搜索**: 使用PostgreSQL GIN索引支持中文全文搜索

---

**下一步**: 创建SQL迁移脚本
