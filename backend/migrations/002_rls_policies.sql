-- =============================================
-- HRC非遗通平台 - RLS (Row Level Security) 策略
-- 版本: v1.0
-- 说明: Supabase行级安全策略配置
-- =============================================

-- =============================================
-- 1. 启用RLS
-- =============================================

ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_wallets ENABLE ROW LEVEL SECURITY;
ALTER TABLE heritage_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE asset_images ENABLE ROW LEVEL SECURITY;
ALTER TABLE asset_videos ENABLE ROW LEVEL SECURITY;
ALTER TABLE blockchain_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE nft_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE heritage_fund_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE fund_distributions ENABLE ROW LEVEL SECURITY;

-- =============================================
-- 2. users表RLS策略
-- =============================================

-- 用户可以查看所有公开用户信息(除密码外)
CREATE POLICY "Users are viewable by everyone"
  ON users FOR SELECT
  USING (true);

-- 用户只能更新自己的信息
CREATE POLICY "Users can update their own profile"
  ON users FOR UPDATE
  USING (auth.uid() = id);

-- 新用户可以注册
CREATE POLICY "Users can insert their own profile"
  ON users FOR INSERT
  WITH CHECK (auth.uid() = id);

-- 管理员可以查看所有信息
CREATE POLICY "Admins can view all users"
  ON users FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- =============================================
-- 3. user_profiles表RLS策略
-- =============================================

-- 用户资料公开可见
CREATE POLICY "Profiles are viewable by everyone"
  ON user_profiles FOR SELECT
  USING (true);

-- 用户只能更新自己的资料
CREATE POLICY "Users can update own profile"
  ON user_profiles FOR UPDATE
  USING (auth.uid() = user_id);

-- 用户可以创建自己的资料
CREATE POLICY "Users can insert own profile"
  ON user_profiles FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- =============================================
-- 4. user_wallets表RLS策略
-- =============================================

-- 用户只能查看自己的钱包
CREATE POLICY "Users can view own wallets"
  ON user_wallets FOR SELECT
  USING (auth.uid() = user_id);

-- 用户只能添加自己的钱包
CREATE POLICY "Users can insert own wallets"
  ON user_wallets FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- 用户只能更新自己的钱包
CREATE POLICY "Users can update own wallets"
  ON user_wallets FOR UPDATE
  USING (auth.uid() = user_id);

-- 用户只能删除自己的钱包
CREATE POLICY "Users can delete own wallets"
  ON user_wallets FOR DELETE
  USING (auth.uid() = user_id);

-- =============================================
-- 5. heritage_assets表RLS策略
-- =============================================

-- 所有人可以查看已审核通过的作品
CREATE POLICY "Approved assets are viewable by everyone"
  ON heritage_assets FOR SELECT
  USING (
    status = 'approved'
    OR creator_id = auth.uid()
    OR EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- 创建者可以创建作品
CREATE POLICY "Creators can insert their assets"
  ON heritage_assets FOR INSERT
  WITH CHECK (
    auth.uid() = creator_id
    AND EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type IN ('inheritor', 'collector', 'admin')
    )
  );

-- 创建者可以更新自己的作品
CREATE POLICY "Creators can update own assets"
  ON heritage_assets FOR UPDATE
  USING (
    auth.uid() = creator_id
    OR EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- 创建者可以删除自己的作品(软删除)
CREATE POLICY "Creators can delete own assets"
  ON heritage_assets FOR DELETE
  USING (
    auth.uid() = creator_id
    OR EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- =============================================
-- 6. asset_images和asset_videos表RLS策略
-- =============================================

-- 公开作品的图片/视频可见
CREATE POLICY "Asset images are viewable with assets"
  ON asset_images FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = asset_images.asset_id
      AND (status = 'approved' OR creator_id = auth.uid())
    )
  );

CREATE POLICY "Asset videos are viewable with assets"
  ON asset_videos FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = asset_videos.asset_id
      AND (status = 'approved' OR creator_id = auth.uid())
    )
  );

-- 创建者可以添加图片/视频
CREATE POLICY "Creators can insert asset images"
  ON asset_images FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = asset_images.asset_id
      AND creator_id = auth.uid()
    )
  );

CREATE POLICY "Creators can insert asset videos"
  ON asset_videos FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = asset_videos.asset_id
      AND creator_id = auth.uid()
    )
  );

-- 创建者可以更新/删除图片/视频
CREATE POLICY "Creators can update asset images"
  ON asset_images FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = asset_images.asset_id
      AND creator_id = auth.uid()
    )
  );

CREATE POLICY "Creators can delete asset images"
  ON asset_images FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = asset_images.asset_id
      AND creator_id = auth.uid()
    )
  );

-- =============================================
-- 7. blockchain_records表RLS策略
-- =============================================

-- NFT记录公开可见
CREATE POLICY "Blockchain records are viewable by everyone"
  ON blockchain_records FOR SELECT
  USING (true);

-- 只有系统可以插入NFT记录(通过Service Role)
-- 普通用户无INSERT权限

-- NFT所有者可以查看详细信息
CREATE POLICY "NFT owners can view details"
  ON blockchain_records FOR SELECT
  USING (
    auth.uid() = owner_id
    OR EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = blockchain_records.asset_id
      AND creator_id = auth.uid()
    )
  );

-- =============================================
-- 8. nft_transactions表RLS策略
-- =============================================

-- 交易记录公开可见
CREATE POLICY "NFT transactions are viewable by everyone"
  ON nft_transactions FOR SELECT
  USING (true);

-- 交易参与者可以查看详细信息
CREATE POLICY "Transaction parties can view details"
  ON nft_transactions FOR SELECT
  USING (
    auth.uid() = from_user_id
    OR auth.uid() = to_user_id
  );

-- =============================================
-- 9. heritage_fund_transactions表RLS策略
-- =============================================

-- 用户可以查看自己的基金交易
CREATE POLICY "Users can view own fund transactions"
  ON heritage_fund_transactions FOR SELECT
  USING (
    auth.uid() = user_id
    OR EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- 管理员可以查看所有基金交易
CREATE POLICY "Admins can view all fund transactions"
  ON heritage_fund_transactions FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- =============================================
-- 10. fund_distributions表RLS策略
-- =============================================

-- 用户可以查看自己的分配记录
CREATE POLICY "Users can view own distributions"
  ON fund_distributions FOR SELECT
  USING (
    auth.uid() = recipient_user_id
    OR EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- 管理员可以创建分配记录
CREATE POLICY "Admins can insert distributions"
  ON fund_distributions FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- =============================================
-- 11. categories和regions表RLS策略
-- =============================================

-- 分类和地区公开可见
CREATE POLICY "Categories are viewable by everyone"
  ON categories FOR SELECT
  USING (true);

CREATE POLICY "Regions are viewable by everyone"
  ON regions FOR SELECT
  USING (true);

-- 只有管理员可以修改分类和地区
CREATE POLICY "Admins can manage categories"
  ON categories FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

CREATE POLICY "Admins can manage regions"
  ON regions FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE id = auth.uid()
      AND user_type = 'admin'
    )
  );

-- =============================================
-- 12. tags表RLS策略
-- =============================================

-- 标签公开可见
CREATE POLICY "Tags are viewable by everyone"
  ON tags FOR SELECT
  USING (true);

-- 认证用户可以创建标签
CREATE POLICY "Authenticated users can create tags"
  ON tags FOR INSERT
  WITH CHECK (auth.uid() IS NOT NULL);

-- asset_tags关联表
CREATE POLICY "Asset tags are viewable by everyone"
  ON asset_tags FOR SELECT
  USING (true);

CREATE POLICY "Creators can manage asset tags"
  ON asset_tags FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM heritage_assets
      WHERE id = asset_tags.asset_id
      AND creator_id = auth.uid()
    )
  );

-- =============================================
-- 13. 记录RLS策略版本
-- =============================================

INSERT INTO schema_migrations (version, description)
VALUES ('v1.0.1', 'RLS policies created');

COMMENT ON SCHEMA public IS 'HRC非遗通平台数据库 - RLS已启用';
