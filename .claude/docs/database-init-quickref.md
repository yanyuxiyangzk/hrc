# 数据库初始化快速参考

## Supabase SQL Editor执行顺序

### 1. 初始化Schema
```sql
-- 复制并执行: backend/migrations/001_initial_schema.sql
-- 创建: 14个表 + 索引 + 触发器
-- 预计: 10-15秒
```

### 2. 配置RLS策略
```sql
-- 复制并执行: backend/migrations/002_rls_policies.sql
-- 配置: 行级安全策略
-- 预计: 5-10秒
```

### 3. 插入种子数据
```sql
-- 复制并执行: backend/migrations/003_seed_data.sql
-- 插入: 测试类别、地区、用户、作品
-- 预计: 2-5秒
```

## 验证SQL

```sql
-- 检查表结构
SELECT table_name, table_type
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;

-- 检查数据
SELECT 'categories' AS table, COUNT(*) FROM categories
UNION ALL SELECT 'users', COUNT(*) FROM users
UNION ALL SELECT 'heritage_assets', COUNT(*) FROM heritage_assets;

-- 检查RLS
SELECT tablename, policyname, permissive, roles, qual
FROM pg_policies
WHERE schemaname = 'public'
ORDER BY tablename, policyname;
```

## 常见问题

**Q: 执行失败怎么办?**
A: 检查错误信息,可能需要删除已创建的表后重新执行

**Q: 如何重置数据库?**
A: 在SQL Editor中执行DROP TABLE命令删除所有表,然后重新执行迁移

**Q: 生产环境注意什么?**
A:
- 不要执行003_seed_data.sql(测试数据)
- 修改种子用户的密码
- 检查RLS策略是否符合安全要求

## 下一步

- [ ] 执行完所有迁移脚本
- [ ] 验证数据完整性
- [ ] 运行npm run verify:supabase
- [ ] 开始TASK-2.1用户认证API开发
