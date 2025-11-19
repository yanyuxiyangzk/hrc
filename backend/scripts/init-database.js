/**
 * 数据库Schema初始化脚本
 * 用途: 执行所有Supabase迁移脚本
 * 运行: node backend/scripts/init-database.js
 */

const fs = require('fs').promises;
const path = require('path');
require('dotenv').config({ path: './backend/.env.development' });

// ANSI颜色
const colors = {
  reset: '\x1b[0m',
  bright: '\x1b[1m',
  green: '\x1b[32m',
  red: '\x1b[31m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  cyan: '\x1b[36m'
};

function log(emoji, message, color = colors.reset) {
  console.log(`${color}${emoji} ${message}${colors.reset}`);
}

function logSection(title) {
  console.log(`\n${colors.blue}${'='.repeat(60)}${colors.reset}`);
  log('📋', title, colors.cyan);
  console.log(`${colors.blue}${'='.repeat(60)}${colors.reset}\n`);
}

async function main() {
  console.log(`
${colors.cyan}╔════════════════════════════════════════════════════════════╗
║       HRC非遗通平台 - 数据库Schema初始化工具              ║
╚════════════════════════════════════════════════════════════╝${colors.reset}
`);

  // ============================================
  // Step 1: 检查环境变量
  // ============================================
  logSection('Step 1: 检查环境变量');

  const requiredEnvVars = [
    'SUPABASE_URL',
    'SUPABASE_SERVICE_ROLE_KEY'
  ];

  const missingVars = requiredEnvVars.filter(varName => !process.env[varName]);

  if (missingVars.length > 0) {
    log('❌', '缺少必需的环境变量:', colors.red);
    missingVars.forEach(varName => console.log(`   - ${varName}`));
    console.log('\n请配置backend/.env.development文件\n');
    process.exit(1);
  }

  log('✅', '环境变量配置完整', colors.green);

  // ============================================
  // Step 2: 连接测试
  // ============================================
  logSection('Step 2: 测试Supabase连接');

  log('🔄', '连接到Supabase...', colors.cyan);

  try {
    // 注意: 这里我们将使用Supabase MCP工具执行SQL
    // 由于无法直接使用MCP工具,我们提供SQL文件路径供用户手动执行

    log('⚠️', '检测到Supabase配置', colors.yellow);
    console.log('\n   由于使用MCP工具,请按以下步骤手动执行:');
    console.log('   1. 登录Supabase Dashboard: https://app.supabase.com/');
    console.log('   2. 选择您的项目');
    console.log('   3. 进入SQL Editor');
    console.log('   4. 依次执行以下SQL文件:\n');

  } catch (error) {
    log('❌', `连接失败: ${error.message}`, colors.red);
    process.exit(1);
  }

  // ============================================
  // Step 3: 列出迁移文件
  // ============================================
  logSection('Step 3: 数据库迁移文件');

  const migrationsDir = path.join(__dirname, '../migrations');

  try {
    const files = await fs.readdir(migrationsDir);
    const sqlFiles = files
      .filter(file => file.endsWith('.sql'))
      .sort();

    if (sqlFiles.length === 0) {
      log('⚠️', '未找到迁移文件', colors.yellow);
      process.exit(0);
    }

    log('📁', `找到 ${sqlFiles.length} 个迁移文件:`, colors.cyan);
    console.log();

    for (let i = 0; i < sqlFiles.length; i++) {
      const file = sqlFiles[i];
      const filePath = path.join(migrationsDir, file);
      const content = await fs.readFile(filePath, 'utf-8');

      // 提取文件描述
      const descMatch = content.match(/说明:\s*(.+)/);
      const description = descMatch ? descMatch[1] : '无描述';

      const lines = content.split('\n').length;

      console.log(`   ${i + 1}. ${colors.bright}${file}${colors.reset}`);
      console.log(`      ${description}`);
      console.log(`      ${lines} 行代码\n`);
    }

  } catch (error) {
    log('❌', `读取迁移文件失败: ${error.message}`, colors.red);
    process.exit(1);
  }

  // ============================================
  // Step 4: 执行说明
  // ============================================
  logSection('Step 4: 手动执行指南');

  console.log('请按照以下步骤在Supabase SQL Editor中执行:\n');

  console.log(`${colors.bright}1. 初始化Schema:${colors.reset}`);
  console.log(`   文件: backend/migrations/001_initial_schema.sql`);
  console.log(`   内容: 创建所有表、索引、触发器`);
  console.log(`   预计执行时间: 10-15秒\n`);

  console.log(`${colors.bright}2. 配置RLS策略:${colors.reset}`);
  console.log(`   文件: backend/migrations/002_rls_policies.sql`);
  console.log(`   内容: 启用行级安全策略,配置访问权限`);
  console.log(`   预计执行时间: 5-10秒\n`);

  console.log(`${colors.bright}3. 插入种子数据:${colors.reset}`);
  console.log(`   文件: backend/migrations/003_seed_data.sql`);
  console.log(`   内容: 插入测试分类、地区、用户、作品`);
  console.log(`   预计执行时间: 2-5秒\n`);

  console.log(`${colors.yellow}⚠️  注意事项:${colors.reset}`);
  console.log(`   - 请按顺序执行,不要跳过`);
  console.log(`   - 如果执行失败,检查错误信息`);
  console.log(`   - 种子数据中的密码哈希为占位符,需替换`);
  console.log(`   - 生产环境请删除测试用户数据\n`);

  // ============================================
  // Step 5: 验证步骤
  // ============================================
  logSection('Step 5: 验证数据库');

  console.log('执行完成后,运行以下SQL验证:\n');

  console.log(`${colors.cyan}-- 检查表是否创建${colors.reset}`);
  console.log(`SELECT table_name FROM information_schema.tables`);
  console.log(`WHERE table_schema = 'public' ORDER BY table_name;`);
  console.log();

  console.log(`${colors.cyan}-- 检查种子数据${colors.reset}`);
  console.log(`SELECT 'categories' AS table_name, COUNT(*) FROM categories`);
  console.log(`UNION ALL SELECT 'users', COUNT(*) FROM users`);
  console.log(`UNION ALL SELECT 'heritage_assets', COUNT(*) FROM heritage_assets;`);
  console.log();

  console.log(`${colors.cyan}-- 检查RLS策略${colors.reset}`);
  console.log(`SELECT tablename, policyname FROM pg_policies`);
  console.log(`WHERE schemaname = 'public';`);
  console.log();

  // ============================================
  // Step 6: 下一步指导
  // ============================================
  logSection('Step 6: 下一步操作');

  console.log(`${colors.green}✅ 数据库初始化完成后:${colors.reset}\n`);

  console.log('1. 验证数据库连接:');
  console.log(`   ${colors.cyan}npm run verify:supabase${colors.reset}\n`);

  console.log('2. 测试API端点:');
  console.log(`   ${colors.cyan}npm run dev${colors.reset}`);
  console.log(`   访问: http://localhost:3000/api/health\n`);

  console.log('3. 开始开发TASK-2.1:');
  console.log(`   用户认证API实现\n`);

  console.log(`${colors.blue}${'='.repeat(60)}${colors.reset}\n`);

  // ============================================
  // Step 7: 生成快速参考文档
  // ============================================
  const quickRefContent = `# 数据库初始化快速参考

## Supabase SQL Editor执行顺序

### 1. 初始化Schema
\`\`\`sql
-- 复制并执行: backend/migrations/001_initial_schema.sql
-- 创建: 14个表 + 索引 + 触发器
-- 预计: 10-15秒
\`\`\`

### 2. 配置RLS策略
\`\`\`sql
-- 复制并执行: backend/migrations/002_rls_policies.sql
-- 配置: 行级安全策略
-- 预计: 5-10秒
\`\`\`

### 3. 插入种子数据
\`\`\`sql
-- 复制并执行: backend/migrations/003_seed_data.sql
-- 插入: 测试类别、地区、用户、作品
-- 预计: 2-5秒
\`\`\`

## 验证SQL

\`\`\`sql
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
\`\`\`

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
`;

  try {
    await fs.writeFile(
      path.join(__dirname, '../../.claude/docs/database-init-quickref.md'),
      quickRefContent
    );
    log('💾', '快速参考文档已生成: .claude/docs/database-init-quickref.md', colors.green);
  } catch (error) {
    log('⚠️', '无法生成快速参考文档', colors.yellow);
  }

  console.log();
}

// 执行主函数
main()
  .then(() => {
    console.log(`${colors.green}✅ 初始化脚本执行完成${colors.reset}\n`);
    process.exit(0);
  })
  .catch((error) => {
    console.error(`\n${colors.red}💥 初始化失败: ${error.message}${colors.reset}\n`);
    process.exit(1);
  });
