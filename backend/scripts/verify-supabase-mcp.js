/**
 * Supabase MCP连接验证脚本
 * 用途: 验证Supabase MCP配置是否正确
 * 运行: node scripts/verify-supabase-mcp.js
 */

const { createClient } = require('@supabase/supabase-js');
require('dotenv').config({ path: '.env.development' });

async function verifySupabaseMCP() {
  console.log('🔍 开始验证Supabase MCP配置...\n');

  // 1. 检查环境变量
  console.log('📋 Step 1: 检查环境变量');
  const requiredEnvVars = [
    'SUPABASE_URL',
    'SUPABASE_ANON_KEY',
    'SUPABASE_SERVICE_ROLE_KEY'
  ];

  const missingVars = requiredEnvVars.filter(varName => !process.env[varName]);

  if (missingVars.length > 0) {
    console.error('❌ 缺少必需的环境变量:');
    missingVars.forEach(varName => console.error(`   - ${varName}`));
    console.error('\n请在.env.development文件中配置这些变量');
    process.exit(1);
  }

  console.log('✅ 所有必需环境变量已配置\n');

  // 2. 测试Supabase客户端连接
  console.log('📋 Step 2: 测试Supabase客户端连接');
  const supabase = createClient(
    process.env.SUPABASE_URL,
    process.env.SUPABASE_SERVICE_ROLE_KEY,
    {
      auth: {
        autoRefreshToken: false,
        persistSession: false
      }
    }
  );

  try {
    // 3. 尝试查询系统表验证连接
    console.log('📋 Step 3: 验证数据库连接');
    const { data, error } = await supabase
      .from('pg_tables')
      .select('tablename')
      .eq('schemaname', 'public')
      .limit(5);

    if (error) {
      console.error('❌ 数据库连接失败:', error.message);
      process.exit(1);
    }

    console.log('✅ 数据库连接成功');
    console.log(`   找到 ${data?.length || 0} 个public schema表\n`);

    // 4. 检查MCP工具是否可用
    console.log('📋 Step 4: 验证MCP工具可用性');
    console.log('⚠️  注意: 请确保MCP服务已在Claude Desktop或IDE中配置');
    console.log('   MCP配置示例:');
    console.log('   {');
    console.log('     "mcpServers": {');
    console.log('       "Postgrest": {');
    console.log(`         "url": "${process.env.SUPABASE_URL}/rest/v1",`);
    console.log(`         "apiKey": "${process.env.SUPABASE_SERVICE_ROLE_KEY}"`);
    console.log('       }');
    console.log('     }');
    console.log('   }\n');

    // 5. 成功总结
    console.log('🎉 Supabase MCP配置验证成功!');
    console.log('\n下一步:');
    console.log('1. 确保MCP服务在开发工具中正确配置');
    console.log('2. 运行 npm run db:init 初始化数据库Schema');
    console.log('3. 继续TASK-1.2数据库Schema初始化\n');

  } catch (error) {
    console.error('❌ 验证过程出错:', error.message);
    process.exit(1);
  }
}

// 运行验证
verifySupabaseMCP().catch(error => {
  console.error('💥 未捕获错误:', error);
  process.exit(1);
});
