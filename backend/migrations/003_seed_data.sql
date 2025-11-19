-- =============================================
-- HRC非遗通平台 - 种子数据
-- 版本: v1.0
-- 说明: 初始化测试数据
-- =============================================

-- =============================================
-- 1. 非遗类别种子数据
-- =============================================

INSERT INTO categories (id, name, name_en, description, sort_order) VALUES
-- 顶级类别
('11111111-1111-1111-1111-111111111101', '民间文学', 'Folk Literature', '包括神话、传说、故事、歌谣等', 1),
('11111111-1111-1111-1111-111111111102', '传统音乐', 'Traditional Music', '包括民间音乐、宗教音乐、传统器乐等', 2),
('11111111-1111-1111-1111-111111111103', '传统舞蹈', 'Traditional Dance', '包括民间舞蹈、宫廷舞蹈、宗教舞蹈等', 3),
('11111111-1111-1111-1111-111111111104', '传统戏剧', 'Traditional Drama', '包括地方戏曲、曲艺等', 4),
('11111111-1111-1111-1111-111111111105', '曲艺', 'Quyi', '包括说书、评弹、相声等', 5),
('11111111-1111-1111-1111-111111111106', '传统体育、游艺与杂技', 'Traditional Sports', '包括武术、竞技、杂技等', 6),
('11111111-1111-1111-1111-111111111107', '传统美术', 'Traditional Fine Arts', '包括绘画、雕塑、剪纸等', 7),
('11111111-1111-1111-1111-111111111108', '传统技艺', 'Traditional Craftsmanship', '包括纺织、编织、制茶等', 8),
('11111111-1111-1111-1111-111111111109', '传统医药', 'Traditional Medicine', '包括中医、藏医、蒙医等', 9),
('11111111-1111-1111-1111-111111111110', '民俗', 'Folk Customs', '包括节庆、礼仪、信仰等', 10);

-- 二级类别示例(传统技艺的子类)
INSERT INTO categories (id, name, name_en, parent_id, sort_order) VALUES
('22222222-2222-2222-2222-222222222201', '刺绣', 'Embroidery', '11111111-1111-1111-1111-111111111108', 1),
('22222222-2222-2222-2222-222222222202', '陶瓷制作', 'Ceramics', '11111111-1111-1111-1111-111111111108', 2),
('22222222-2222-2222-2222-222222222203', '木雕', 'Wood Carving', '11111111-1111-1111-1111-111111111108', 3),
('22222222-2222-2222-2222-222222222204', '银饰锻造', 'Silver Smithing', '11111111-1111-1111-1111-111111111108', 4),
('22222222-2222-2222-2222-222222222205', '蜡染', 'Batik', '11111111-1111-1111-1111-111111111108', 5),
('22222222-2222-2222-2222-222222222206', '剪纸', 'Paper Cutting', '11111111-1111-1111-1111-111111111107', 6);

-- =============================================
-- 2. 地区种子数据(示例省市)
-- =============================================

-- 省级
INSERT INTO regions (id, name, code, level, sort_order) VALUES
('33333333-3333-3333-3333-333333333301', '贵州省', '520000', 1, 1),
('33333333-3333-3333-3333-333333333302', '云南省', '530000', 1, 2),
('33333333-3333-3333-3333-333333333303', '四川省', '510000', 1, 3),
('33333333-3333-3333-3333-333333333304', '浙江省', '330000', 1, 4),
('33333333-3333-3333-3333-333333333305', '江苏省', '320000', 1, 5);

-- 市级(贵州省下辖)
INSERT INTO regions (id, name, code, parent_id, level, sort_order) VALUES
('44444444-4444-4444-4444-444444444401', '贵阳市', '520100', '33333333-3333-3333-3333-333333333301', 2, 1),
('44444444-4444-4444-4444-444444444402', '黔东南苗族侗族自治州', '522600', '33333333-3333-3333-3333-333333333301', 2, 2),
('44444444-4444-4444-4444-444444444403', '黔南布依族苗族自治州', '522700', '33333333-3333-3333-3333-333333333301', 2, 3);

-- =============================================
-- 3. 标签种子数据
-- =============================================

INSERT INTO tags (id, name, name_en, usage_count) VALUES
('55555555-5555-5555-5555-555555555501', '国家级非遗', 'National Intangible Heritage', 0),
('55555555-5555-5555-5555-555555555502', '省级非遗', 'Provincial Intangible Heritage', 0),
('55555555-5555-5555-5555-555555555503', '手工制作', 'Handmade', 0),
('55555555-5555-5555-5555-555555555504', '传统工艺', 'Traditional Craft', 0),
('55555555-5555-5555-5555-555555555505', '少数民族', 'Ethnic Minority', 0),
('55555555-5555-5555-5555-555555555506', '苗族文化', 'Miao Culture', 0),
('55555555-5555-5555-5555-555555555507', '侗族文化', 'Dong Culture', 0),
('55555555-5555-5555-5555-555555555508', '精美工艺', 'Exquisite Craftsmanship', 0),
('55555555-5555-5555-5555-555555555509', '文化遗产', 'Cultural Heritage', 0),
('55555555-5555-5555-5555-555555555510', '传统艺术', 'Traditional Art', 0);

-- =============================================
-- 4. 测试用户(注意:实际生产环境不应使用)
-- =============================================

-- 管理员用户
INSERT INTO users (id, email, username, password_hash, full_name, user_type, status, is_email_verified)
VALUES (
  '66666666-6666-6666-6666-666666666601',
  'admin@hrcplatform.com',
  'admin',
  '$2a$10$abcdefghijklmnopqrstuvwxyz123456', -- 占位密码哈希,实际应用需替换
  '系统管理员',
  'admin',
  'active',
  true
);

-- 传承人用户1
INSERT INTO users (id, email, username, password_hash, full_name, user_type, status, is_email_verified)
VALUES (
  '66666666-6666-6666-6666-666666666602',
  'inheritor1@example.com',
  'miao_artist_zhang',
  '$2a$10$abcdefghijklmnopqrstuvwxyz123456',
  '张明华',
  'inheritor',
  'active',
  true
);

-- 传承人用户1的详细资料
INSERT INTO user_profiles (
  user_id,
  gender,
  province,
  city,
  heritage_category,
  heritage_skill,
  certification_level,
  certification_date,
  bio
) VALUES (
  '66666666-6666-6666-6666-666666666602',
  'male',
  '贵州省',
  '黔东南苗族侗族自治州',
  '银饰锻造',
  '苗族银饰制作技艺',
  '国家级非遗传承人',
  '2018-06-15',
  '从事苗族银饰制作30余年,擅长传统錾刻和拉丝工艺,作品多次获得国家级奖项。'
);

-- 传承人用户2
INSERT INTO users (id, email, username, password_hash, full_name, user_type, status, is_email_verified)
VALUES (
  '66666666-6666-6666-6666-666666666603',
  'inheritor2@example.com',
  'batik_artist_li',
  '$2a$10$abcdefghijklmnopqrstuvwxyz123456',
  '李秀兰',
  'inheritor',
  'active',
  true
);

-- 传承人用户2的详细资料
INSERT INTO user_profiles (
  user_id,
  gender,
  province,
  city,
  heritage_category,
  heritage_skill,
  certification_level,
  certification_date,
  bio
) VALUES (
  '66666666-6666-6666-6666-666666666603',
  'female',
  '贵州省',
  '黔南布依族苗族自治州',
  '蜡染',
  '布依族蜡染技艺',
  '省级非遗传承人',
  '2020-03-20',
  '家族第四代蜡染传承人,创新融合传统图案与现代设计理念。'
);

-- 收藏家用户
INSERT INTO users (id, email, username, password_hash, full_name, user_type, status, is_email_verified)
VALUES (
  '66666666-6666-6666-6666-666666666604',
  'collector@example.com',
  'heritage_collector',
  '$2a$10$abcdefghijklmnopqrstuvwxyz123456',
  '王建国',
  'collector',
  'active',
  true
);

-- 普通观众
INSERT INTO users (id, email, username, password_hash, full_name, user_type, status, is_email_verified)
VALUES (
  '66666666-6666-6666-6666-666666666605',
  'viewer@example.com',
  'culture_enthusiast',
  '$2a$10$abcdefghijklmnopqrstuvwxyz123456',
  '刘芳',
  'viewer',
  'active',
  true
);

-- =============================================
-- 5. 示例非遗作品
-- =============================================

-- 作品1: 苗族银饰
INSERT INTO heritage_assets (
  id,
  creator_id,
  category_id,
  region_id,
  title,
  description,
  artist_name,
  creation_year,
  materials,
  techniques,
  cultural_significance,
  ai_overall_score,
  primary_image_url,
  status,
  is_for_sale,
  price,
  currency
) VALUES (
  '77777777-7777-7777-7777-777777777701',
  '66666666-6666-6666-6666-666666666602',
  '22222222-2222-2222-2222-222222222204',
  '44444444-4444-4444-4444-444444444402',
  '龙凤呈祥银饰套装',
  '这套银饰采用传统苗族工艺制作,包含银冠、项圈、手镯等多件饰品。图案以龙凤为主题,寓意吉祥如意。每件作品都经过錾刻、拉丝、焊接等30余道工序精心打造,工艺精湛,具有极高的艺术价值和收藏价值。',
  '张明华',
  2024,
  '999纯银',
  '錾刻、拉丝、焊接、抛光',
  '苗族银饰是苗族文化的重要载体,龙凤图案在苗族文化中象征着美好的祝愿和对生活的向往。这套作品完美展现了苗族银饰制作的精湛技艺。',
  92.5,
  'https://example.com/placeholder-silver-jewelry.jpg',
  'approved',
  true,
  15000.00,
  'CNY'
);

-- 作品2: 布依族蜡染
INSERT INTO heritage_assets (
  id,
  creator_id,
  category_id,
  region_id,
  title,
  description,
  artist_name,
  creation_year,
  materials,
  techniques,
  cultural_significance,
  ai_overall_score,
  primary_image_url,
  status,
  is_for_sale,
  price,
  currency
) VALUES (
  '77777777-7777-7777-7777-777777777702',
  '66666666-6666-6666-6666-666666666603',
  '22222222-2222-2222-2222-222222222205',
  '44444444-4444-4444-4444-444444444403',
  '山水田园蜡染画卷',
  '采用传统布依族蜡染技艺创作的大幅画卷,描绘了布依族村寨的田园风光。作品使用天然蓝靛染料,经过多次浸染、脱蜡,呈现出深浅不一的蓝色层次,画面细腻生动。',
  '李秀兰',
  2024,
  '纯棉布、蜂蜡、天然蓝靛',
  '点蜡、浸染、脱蜡、晾晒',
  '蜡染是布依族重要的传统技艺,图案中蕴含着布依族人对自然的崇敬和对美好生活的追求。',
  88.0,
  'https://example.com/placeholder-batik.jpg',
  'approved',
  true,
  8000.00,
  'CNY'
);

-- 为作品添加标签
INSERT INTO asset_tags (asset_id, tag_id) VALUES
('77777777-7777-7777-7777-777777777701', '55555555-5555-5555-5555-555555555501'), -- 国家级非遗
('77777777-7777-7777-7777-777777777701', '55555555-5555-5555-5555-555555555503'), -- 手工制作
('77777777-7777-7777-7777-777777777701', '55555555-5555-5555-5555-555555555506'), -- 苗族文化
('77777777-7777-7777-7777-777777777701', '55555555-5555-5555-5555-555555555508'), -- 精美工艺
('77777777-7777-7777-7777-777777777702', '55555555-5555-5555-5555-555555555502'), -- 省级非遗
('77777777-7777-7777-7777-777777777702', '55555555-5555-5555-5555-555555555503'), -- 手工制作
('77777777-7777-7777-7777-777777777702', '55555555-5555-5555-5555-555555555510'); -- 传统艺术

-- 更新标签使用次数
UPDATE tags SET usage_count = usage_count + 1
WHERE id IN (
  '55555555-5555-5555-5555-555555555501',
  '55555555-5555-5555-5555-555555555502',
  '55555555-5555-5555-5555-555555555503',
  '55555555-5555-5555-5555-555555555506',
  '55555555-5555-5555-5555-555555555508',
  '55555555-5555-5555-5555-555555555510'
);

-- =============================================
-- 6. 记录种子数据版本
-- =============================================

INSERT INTO schema_migrations (version, description)
VALUES ('v1.0.2', 'Seed data inserted');

-- =============================================
-- 7. 统计信息
-- =============================================

SELECT '种子数据插入完成' AS status;

SELECT
  'categories' AS table_name,
  COUNT(*) AS record_count
FROM categories
UNION ALL
SELECT 'regions', COUNT(*) FROM regions
UNION ALL
SELECT 'tags', COUNT(*) FROM tags
UNION ALL
SELECT 'users', COUNT(*) FROM users
UNION ALL
SELECT 'user_profiles', COUNT(*) FROM user_profiles
UNION ALL
SELECT 'heritage_assets', COUNT(*) FROM heritage_assets
UNION ALL
SELECT 'asset_tags', COUNT(*) FROM asset_tags;
