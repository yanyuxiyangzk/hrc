-- =============================================
-- HRC非遗通平台 - 数据库Schema初始化
-- 版本: v1.0
-- 数据库: PostgreSQL 15+ (Supabase)
-- 执行顺序: 按编号顺序执行
-- =============================================

-- =============================================
-- 1. 启用必要的扩展
-- =============================================

-- UUID生成扩展
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 全文搜索扩展(中文支持)
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- =============================================
-- 2. 创建更新时间戳触发器函数
-- =============================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION update_updated_at_column() IS '自动更新updated_at字段的触发器函数';

-- =============================================
-- 3. 用户系统表
-- =============================================

-- 3.1 用户基础表
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email VARCHAR(255) UNIQUE NOT NULL,
  phone VARCHAR(20) UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  username VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(100),
  avatar_url TEXT,
  user_type VARCHAR(20) NOT NULL DEFAULT 'viewer'
    CHECK (user_type IN ('viewer', 'inheritor', 'collector', 'admin')),
  status VARCHAR(20) NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'inactive', 'suspended', 'deleted')),
  is_email_verified BOOLEAN DEFAULT FALSE,
  is_phone_verified BOOLEAN DEFAULT FALSE,
  is_identity_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  last_login_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_user_type ON users(user_type);
CREATE INDEX idx_users_status ON users(status);
CREATE INDEX idx_users_created_at ON users(created_at DESC);

CREATE TRIGGER update_users_updated_at
  BEFORE UPDATE ON users
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE users IS '用户基础表';

-- 3.2 用户详细资料
CREATE TABLE user_profiles (
  user_id UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  gender VARCHAR(10) CHECK (gender IN ('male', 'female', 'other')),
  date_of_birth DATE,
  bio TEXT,
  country VARCHAR(50),
  province VARCHAR(50),
  city VARCHAR(50),
  address TEXT,
  postal_code VARCHAR(20),
  heritage_category VARCHAR(100),
  heritage_skill TEXT,
  certification_number VARCHAR(100),
  certification_level VARCHAR(50),
  certification_date DATE,
  certification_document_url TEXT,
  wechat VARCHAR(50),
  weibo VARCHAR(50),
  douyin VARCHAR(50),
  website TEXT,
  total_works_count INTEGER DEFAULT 0,
  total_nft_minted INTEGER DEFAULT 0,
  total_nft_sold INTEGER DEFAULT 0,
  total_earnings DECIMAL(20, 2) DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_user_profiles_heritage_category ON user_profiles(heritage_category);
CREATE INDEX idx_user_profiles_province ON user_profiles(province);
CREATE INDEX idx_user_profiles_city ON user_profiles(city);

CREATE TRIGGER update_user_profiles_updated_at
  BEFORE UPDATE ON user_profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE user_profiles IS '用户详细资料表';

-- 3.3 用户钱包地址
CREATE TABLE user_wallets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  chain VARCHAR(20) NOT NULL DEFAULT 'polygon'
    CHECK (chain IN ('polygon', 'ethereum')),
  wallet_address VARCHAR(42) NOT NULL UNIQUE,
  is_primary BOOLEAN DEFAULT FALSE,
  is_verified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  verified_at TIMESTAMPTZ
);

CREATE INDEX idx_user_wallets_user_id ON user_wallets(user_id);
CREATE INDEX idx_user_wallets_wallet_address ON user_wallets(wallet_address);
CREATE INDEX idx_user_wallets_chain ON user_wallets(chain);

CREATE UNIQUE INDEX idx_user_wallets_primary ON user_wallets(user_id, chain)
  WHERE is_primary = TRUE;

COMMENT ON TABLE user_wallets IS '用户区块链钱包地址表';

-- =============================================
-- 4. 分类和地区表
-- =============================================

-- 4.1 非遗类别
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) NOT NULL UNIQUE,
  name_en VARCHAR(100),
  parent_id UUID REFERENCES categories(id),
  description TEXT,
  icon_url TEXT,
  sort_order INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_categories_parent_id ON categories(parent_id);
CREATE INDEX idx_categories_is_active ON categories(is_active);
CREATE INDEX idx_categories_sort_order ON categories(sort_order);

CREATE TRIGGER update_categories_updated_at
  BEFORE UPDATE ON categories
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE categories IS '非遗类别表';

-- 4.2 地区表
CREATE TABLE regions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(100) NOT NULL,
  name_en VARCHAR(100),
  code VARCHAR(20) UNIQUE NOT NULL,
  parent_id UUID REFERENCES regions(id),
  level INTEGER NOT NULL CHECK (level IN (1, 2, 3, 4)),
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_regions_parent_id ON regions(parent_id);
CREATE INDEX idx_regions_code ON regions(code);
CREATE INDEX idx_regions_level ON regions(level);

COMMENT ON TABLE regions IS '中国行政区划表';

-- =============================================
-- 5. 非遗资产表
-- =============================================

-- 5.1 非遗作品主表
CREATE TABLE heritage_assets (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  creator_id UUID NOT NULL REFERENCES users(id),
  category_id UUID NOT NULL REFERENCES categories(id),
  region_id UUID REFERENCES regions(id),
  title VARCHAR(200) NOT NULL,
  title_en VARCHAR(200),
  description TEXT NOT NULL,
  description_en TEXT,
  artist_name VARCHAR(100) NOT NULL,
  artist_bio TEXT,
  creation_year INTEGER,
  creation_date DATE,
  materials TEXT,
  techniques TEXT,
  dimensions VARCHAR(100),
  cultural_significance TEXT,
  historical_background TEXT,
  ai_cultural_score DECIMAL(5, 2) CHECK (ai_cultural_score >= 0 AND ai_cultural_score <= 100),
  ai_artistic_score DECIMAL(5, 2) CHECK (ai_artistic_score >= 0 AND ai_artistic_score <= 100),
  ai_historical_score DECIMAL(5, 2) CHECK (ai_historical_score >= 0 AND ai_historical_score <= 100),
  ai_overall_score DECIMAL(5, 2) CHECK (ai_overall_score >= 0 AND ai_overall_score <= 100),
  primary_image_url TEXT,
  thumbnail_url TEXT,
  cover_video_url TEXT,
  nft_minted BOOLEAN DEFAULT FALSE,
  nft_token_id VARCHAR(100),
  nft_contract_address VARCHAR(42),
  price DECIMAL(20, 2),
  currency VARCHAR(10) DEFAULT 'MATIC',
  is_for_sale BOOLEAN DEFAULT FALSE,
  status VARCHAR(20) NOT NULL DEFAULT 'draft'
    CHECK (status IN ('draft', 'pending_review', 'approved', 'rejected', 'archived')),
  reviewed_by UUID REFERENCES users(id),
  reviewed_at TIMESTAMPTZ,
  review_notes TEXT,
  view_count INTEGER DEFAULT 0,
  like_count INTEGER DEFAULT 0,
  share_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  published_at TIMESTAMPTZ,
  deleted_at TIMESTAMPTZ
);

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

CREATE TRIGGER update_heritage_assets_updated_at
  BEFORE UPDATE ON heritage_assets
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE heritage_assets IS '非遗作品主表';

-- 5.2 作品图片
CREATE TABLE asset_images (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,
  image_url TEXT NOT NULL,
  thumbnail_url TEXT,
  original_filename VARCHAR(255),
  file_size INTEGER,
  width INTEGER,
  height INTEGER,
  format VARCHAR(10),
  storage_provider VARCHAR(20) DEFAULT 'bos' CHECK (storage_provider IN ('bos', 'ipfs')),
  ipfs_cid VARCHAR(100),
  bos_object_key TEXT,
  sort_order INTEGER DEFAULT 0,
  is_primary BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_asset_images_asset_id ON asset_images(asset_id);
CREATE INDEX idx_asset_images_sort_order ON asset_images(asset_id, sort_order);

COMMENT ON TABLE asset_images IS '非遗作品图片表';

-- 5.3 作品视频
CREATE TABLE asset_videos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,
  video_url TEXT NOT NULL,
  thumbnail_url TEXT,
  original_filename VARCHAR(255),
  file_size INTEGER,
  duration INTEGER,
  width INTEGER,
  height INTEGER,
  format VARCHAR(10),
  storage_provider VARCHAR(20) DEFAULT 'bos',
  bos_object_key TEXT,
  sort_order INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_asset_videos_asset_id ON asset_videos(asset_id);

COMMENT ON TABLE asset_videos IS '非遗作品视频表';

-- 5.4 AI评估记录
CREATE TABLE asset_evaluations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,
  evaluation_type VARCHAR(50) NOT NULL
    CHECK (evaluation_type IN ('cultural_value', 'artistic_value', 'historical_value', 'comprehensive')),
  score DECIMAL(5, 2) NOT NULL CHECK (score >= 0 AND score <= 100),
  confidence DECIMAL(5, 2) CHECK (confidence >= 0 AND confidence <= 1),
  analysis JSONB,
  keywords TEXT[],
  ai_model VARCHAR(50) DEFAULT 'baidu_ai_evaluation',
  ai_version VARCHAR(20),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_asset_evaluations_asset_id ON asset_evaluations(asset_id);
CREATE INDEX idx_asset_evaluations_type ON asset_evaluations(evaluation_type);
CREATE INDEX idx_asset_evaluations_created_at ON asset_evaluations(created_at DESC);

COMMENT ON TABLE asset_evaluations IS 'AI评估记录表';

-- =============================================
-- 6. 区块链系统表
-- =============================================

-- 6.1 区块链记录
CREATE TABLE blockchain_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  asset_id UUID NOT NULL REFERENCES heritage_assets(id),
  owner_id UUID NOT NULL REFERENCES users(id),
  chain VARCHAR(20) NOT NULL DEFAULT 'polygon'
    CHECK (chain IN ('polygon', 'ethereum')),
  network VARCHAR(20) NOT NULL DEFAULT 'mainnet'
    CHECK (network IN ('mainnet', 'testnet', 'mumbai')),
  token_id VARCHAR(100) NOT NULL,
  contract_address VARCHAR(42) NOT NULL,
  metadata_uri TEXT NOT NULL,
  metadata_cid VARCHAR(100),
  image_cid VARCHAR(100),
  tx_hash VARCHAR(66) NOT NULL UNIQUE,
  block_number INTEGER,
  gas_used INTEGER DEFAULT 0,
  gas_price VARCHAR(50),
  gas_cost DECIMAL(30, 18) DEFAULT 0,
  owner_address VARCHAR(42) NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'confirmed', 'failed')),
  minted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ,
  metadata JSONB
);

CREATE INDEX idx_blockchain_records_asset_id ON blockchain_records(asset_id);
CREATE INDEX idx_blockchain_records_owner_id ON blockchain_records(owner_id);
CREATE INDEX idx_blockchain_records_chain_network ON blockchain_records(chain, network);
CREATE INDEX idx_blockchain_records_token_id ON blockchain_records(token_id);
CREATE INDEX idx_blockchain_records_contract_address ON blockchain_records(contract_address);
CREATE INDEX idx_blockchain_records_tx_hash ON blockchain_records(tx_hash);
CREATE INDEX idx_blockchain_records_owner_address ON blockchain_records(owner_address);
CREATE INDEX idx_blockchain_records_status ON blockchain_records(status);

CREATE UNIQUE INDEX idx_blockchain_records_unique_nft
  ON blockchain_records(chain, network, contract_address, token_id);

COMMENT ON TABLE blockchain_records IS '区块链NFT记录表';

-- 6.2 NFT交易记录
CREATE TABLE nft_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nft_id UUID NOT NULL REFERENCES blockchain_records(id),
  asset_id UUID NOT NULL REFERENCES heritage_assets(id),
  from_user_id UUID REFERENCES users(id),
  to_user_id UUID REFERENCES users(id),
  from_address VARCHAR(42) NOT NULL,
  to_address VARCHAR(42) NOT NULL,
  transaction_type VARCHAR(20) NOT NULL
    CHECK (transaction_type IN ('mint', 'transfer', 'sale', 'burn')),
  price DECIMAL(30, 18),
  currency VARCHAR(10) DEFAULT 'MATIC',
  price_usd DECIMAL(20, 2),
  royalty_amount DECIMAL(30, 18) DEFAULT 0,
  platform_fee DECIMAL(30, 18) DEFAULT 0,
  fund_contribution DECIMAL(30, 18) DEFAULT 0,
  chain VARCHAR(20) NOT NULL DEFAULT 'polygon',
  tx_hash VARCHAR(66) NOT NULL UNIQUE,
  block_number INTEGER,
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'confirmed', 'failed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ
);

CREATE INDEX idx_nft_transactions_nft_id ON nft_transactions(nft_id);
CREATE INDEX idx_nft_transactions_asset_id ON nft_transactions(asset_id);
CREATE INDEX idx_nft_transactions_from_user_id ON nft_transactions(from_user_id);
CREATE INDEX idx_nft_transactions_to_user_id ON nft_transactions(to_user_id);
CREATE INDEX idx_nft_transactions_type ON nft_transactions(transaction_type);
CREATE INDEX idx_nft_transactions_created_at ON nft_transactions(created_at DESC);
CREATE INDEX idx_nft_transactions_tx_hash ON nft_transactions(tx_hash);

COMMENT ON TABLE nft_transactions IS 'NFT交易记录表';

-- =============================================
-- 7. 传承基金系统表
-- =============================================

-- 7.1 基金交易
CREATE TABLE heritage_fund_transactions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  transaction_type VARCHAR(20) NOT NULL
    CHECK (transaction_type IN ('deposit', 'withdrawal', 'allocation', 'distribution')),
  user_id UUID REFERENCES users(id),
  nft_transaction_id UUID REFERENCES nft_transactions(id),
  amount DECIMAL(30, 18) NOT NULL,
  currency VARCHAR(10) DEFAULT 'MATIC',
  amount_usd DECIMAL(20, 2),
  from_address VARCHAR(42),
  to_address VARCHAR(42),
  chain VARCHAR(20) DEFAULT 'polygon',
  tx_hash VARCHAR(66),
  block_number INTEGER,
  description TEXT,
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'confirmed', 'failed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  confirmed_at TIMESTAMPTZ
);

CREATE INDEX idx_fund_transactions_user_id ON heritage_fund_transactions(user_id);
CREATE INDEX idx_fund_transactions_type ON heritage_fund_transactions(transaction_type);
CREATE INDEX idx_fund_transactions_created_at ON heritage_fund_transactions(created_at DESC);
CREATE INDEX idx_fund_transactions_tx_hash ON heritage_fund_transactions(tx_hash);

COMMENT ON TABLE heritage_fund_transactions IS '传承基金交易记录表';

-- 7.2 基金分配记录
CREATE TABLE fund_distributions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  recipient_user_id UUID NOT NULL REFERENCES users(id),
  recipient_address VARCHAR(42) NOT NULL,
  amount DECIMAL(30, 18) NOT NULL,
  currency VARCHAR(10) DEFAULT 'MATIC',
  reason TEXT,
  batch_id UUID,
  distribution_date DATE NOT NULL,
  fund_transaction_id UUID REFERENCES heritage_fund_transactions(id),
  tx_hash VARCHAR(66),
  status VARCHAR(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'processing', 'completed', 'failed')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  processed_at TIMESTAMPTZ,
  completed_at TIMESTAMPTZ
);

CREATE INDEX idx_fund_distributions_recipient ON fund_distributions(recipient_user_id);
CREATE INDEX idx_fund_distributions_batch ON fund_distributions(batch_id);
CREATE INDEX idx_fund_distributions_date ON fund_distributions(distribution_date DESC);
CREATE INDEX idx_fund_distributions_status ON fund_distributions(status);

COMMENT ON TABLE fund_distributions IS '传承基金分配记录表';

-- =============================================
-- 8. 标签系统
-- =============================================

-- 8.1 标签表
CREATE TABLE tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name VARCHAR(50) NOT NULL UNIQUE,
  name_en VARCHAR(50),
  usage_count INTEGER DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_tags_usage_count ON tags(usage_count DESC);

COMMENT ON TABLE tags IS '标签表';

-- 8.2 作品标签关联
CREATE TABLE asset_tags (
  asset_id UUID NOT NULL REFERENCES heritage_assets(id) ON DELETE CASCADE,
  tag_id UUID NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (asset_id, tag_id)
);

CREATE INDEX idx_asset_tags_tag_id ON asset_tags(tag_id);

COMMENT ON TABLE asset_tags IS '作品标签关联表';

-- =============================================
-- 9. 初始化完成标记
-- =============================================

CREATE TABLE schema_migrations (
  version VARCHAR(50) PRIMARY KEY,
  description TEXT,
  executed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO schema_migrations (version, description)
VALUES ('v1.0.0', 'Initial schema creation');

COMMENT ON TABLE schema_migrations IS 'Schema版本管理表';
