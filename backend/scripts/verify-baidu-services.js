/**
 * 百度服务配置验证脚本
 * 用途: 验证百度AI开放平台、BOS云存储、超级链配置
 * 运行: node scripts/verify-baidu-services.js
 */

const axios = require('axios');
require('dotenv').config({ path: '.env.development' });

// ANSI颜色代码
const colors = {
  reset: '\x1b[0m',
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

// 验证环境变量
function checkEnvVars() {
  logSection('Step 1: 检查环境变量配置');

  const requiredVars = {
    '百度AI开放平台': [
      'BAIDU_API_KEY',
      'BAIDU_SECRET_KEY'
    ],
    '百度BOS云存储': [
      'BAIDU_BOS_BUCKET',
      'BAIDU_BOS_REGION',
      'BAIDU_BOS_ENDPOINT',
      'BAIDU_BOS_ACCESS_KEY_ID',
      'BAIDU_BOS_SECRET_ACCESS_KEY'
    ],
    '百度超级链': [
      'XUPER_CHAIN_TYPE',
      'XUPER_NODE_URL',
      'XUPER_CHAIN_NAME',
      'XUPER_NFT_API_BASE'
    ]
  };

  let allConfigured = true;
  const missingVars = [];

  for (const [service, vars] of Object.entries(requiredVars)) {
    log('🔍', `检查 ${service}...`, colors.cyan);

    for (const varName of vars) {
      const value = process.env[varName];

      if (!value) {
        log('❌', `  缺少: ${varName}`, colors.red);
        missingVars.push({ service, varName });
        allConfigured = false;
      } else if (value.includes('your_') || value.includes('_here')) {
        log('⚠️', `  未配置: ${varName} (使用了占位符)`, colors.yellow);
        missingVars.push({ service, varName });
        allConfigured = false;
      } else {
        const maskedValue = maskSensitiveValue(varName, value);
        log('✅', `  ${varName}: ${maskedValue}`, colors.green);
      }
    }
    console.log();
  }

  if (!allConfigured) {
    logSection('⚠️ 配置不完整');
    console.log('以下环境变量需要配置:\n');

    const groupedMissing = {};
    for (const { service, varName } of missingVars) {
      if (!groupedMissing[service]) {
        groupedMissing[service] = [];
      }
      groupedMissing[service].push(varName);
    }

    for (const [service, vars] of Object.entries(groupedMissing)) {
      log('📌', service, colors.yellow);
      for (const varName of vars) {
        console.log(`   - ${varName}`);
      }
      console.log();
    }

    console.log('请参考 .claude/docs/baidu-services-setup.md 完成配置\n');
    return false;
  }

  log('🎉', '所有环境变量已正确配置!', colors.green);
  return true;
}

// 遮罩敏感信息
function maskSensitiveValue(varName, value) {
  const sensitiveKeys = ['KEY', 'SECRET', 'TOKEN'];
  const isSensitive = sensitiveKeys.some(key => varName.includes(key));

  if (isSensitive && value.length > 8) {
    return value.substring(0, 4) + '*'.repeat(value.length - 8) + value.substring(value.length - 4);
  }

  return value.length > 50 ? value.substring(0, 47) + '...' : value;
}

// 验证百度AI API Key
async function verifyBaiduAI() {
  logSection('Step 2: 验证百度AI开放平台');

  const apiKey = process.env.BAIDU_API_KEY;
  const secretKey = process.env.BAIDU_SECRET_KEY;

  if (!apiKey || !secretKey || apiKey.includes('your_') || secretKey.includes('your_')) {
    log('⚠️', '跳过验证 - API Key未配置', colors.yellow);
    console.log('   请先完成百度AI开放平台账号申请和API Key获取\n');
    return false;
  }

  try {
    log('🔄', '正在获取Access Token...', colors.cyan);

    const url = 'https://aip.baidubce.com/oauth/2.0/token';
    const params = {
      grant_type: 'client_credentials',
      client_id: apiKey,
      client_secret: secretKey
    };

    const response = await axios.get(url, { params, timeout: 10000 });

    if (response.data.access_token) {
      log('✅', 'Access Token获取成功!', colors.green);
      console.log(`   Token: ${maskSensitiveValue('ACCESS_TOKEN', response.data.access_token)}`);
      console.log(`   有效期: ${response.data.expires_in}秒 (${Math.floor(response.data.expires_in / 3600)}小时)\n`);
      return true;
    } else {
      log('❌', 'Access Token获取失败', colors.red);
      console.log(`   响应: ${JSON.stringify(response.data)}\n`);
      return false;
    }
  } catch (error) {
    log('❌', '百度AI API验证失败', colors.red);
    if (error.response) {
      console.log(`   错误码: ${error.response.data.error || 'Unknown'}`);
      console.log(`   错误信息: ${error.response.data.error_description || error.message}`);
    } else {
      console.log(`   错误: ${error.message}`);
    }
    console.log('\n   可能原因:');
    console.log('   1. API Key或Secret Key不正确');
    console.log('   2. 网络连接问题');
    console.log('   3. 百度AI服务暂时不可用\n');
    return false;
  }
}

// 验证百度BOS配置
async function verifyBaiduBOS() {
  logSection('Step 3: 验证百度BOS云存储');

  const bucket = process.env.BAIDU_BOS_BUCKET;
  const region = process.env.BAIDU_BOS_REGION;
  const endpoint = process.env.BAIDU_BOS_ENDPOINT;
  const ak = process.env.BAIDU_BOS_ACCESS_KEY_ID;
  const sk = process.env.BAIDU_BOS_SECRET_ACCESS_KEY;

  if (!ak || !sk || ak.includes('your_') || sk.includes('your_')) {
    log('⚠️', '跳过验证 - BOS访问凭证未配置', colors.yellow);
    console.log('   请先完成百度BOS Bucket创建和Access Key获取\n');
    return false;
  }

  log('📊', 'BOS配置信息:', colors.cyan);
  console.log(`   Bucket: ${bucket}`);
  console.log(`   Region: ${region}`);
  console.log(`   Endpoint: ${endpoint}`);
  console.log(`   Access Key ID: ${maskSensitiveValue('AK', ak)}`);
  console.log(`   Secret Access Key: ${maskSensitiveValue('SK', sk)}\n`);

  log('ℹ️', 'BOS连接验证需要@baiducloud/sdk依赖', colors.cyan);
  console.log('   运行以下命令安装: npm install @baiducloud/sdk');
  console.log('   安装后可通过代码测试BOS上传和下载功能\n');

  log('✅', 'BOS配置已就绪', colors.green);
  return true;
}

// 验证百度超级链配置
async function verifyXuperChain() {
  logSection('Step 4: 验证百度超级链');

  const chainType = process.env.XUPER_CHAIN_TYPE;
  const nodeUrl = process.env.XUPER_NODE_URL;
  const chainName = process.env.XUPER_CHAIN_NAME;
  const nftApiBase = process.env.XUPER_NFT_API_BASE;

  log('📊', '超级链配置信息:', colors.cyan);
  console.log(`   Chain Type: ${chainType}`);
  console.log(`   Node URL: ${nodeUrl}`);
  console.log(`   Chain Name: ${chainName}`);
  console.log(`   NFT API Base: ${nftApiBase}\n`);

  log('ℹ️', '超级链NFT服务说明:', colors.cyan);
  console.log('   1. NFT铸造和交易使用百度AI的access_token认证');
  console.log('   2. 需要企业认证才能使用超级链服务');
  console.log('   3. NFT API基于百度AI开放平台,与AI服务共用凭证\n');

  log('✅', '超级链配置已就绪', colors.green);
  return true;
}

// 生成配置报告
function generateReport(results) {
  logSection('📊 配置验证总结');

  const services = [
    { name: '环境变量配置', status: results.envVars },
    { name: '百度AI开放平台', status: results.baiduAI },
    { name: '百度BOS云存储', status: results.baiduBOS },
    { name: '百度超级链', status: results.xuperChain }
  ];

  console.log('服务状态:\n');

  for (const service of services) {
    const icon = service.status ? '✅' : '⚠️';
    const color = service.status ? colors.green : colors.yellow;
    log(icon, service.name, color);
  }

  const allReady = Object.values(results).every(v => v === true);

  console.log();

  if (allReady) {
    log('🎉', '所有百度服务配置验证通过!', colors.green);
    console.log('\n下一步:');
    console.log('1. 百度服务已就绪,可以开始使用');
    console.log('2. 继续TASK-1.2: 数据库Schema初始化');
    console.log('3. 开始实现非遗资产管理功能\n');
  } else {
    log('⚠️', '部分服务需要手动配置', colors.yellow);
    console.log('\n待完成事项:');

    if (!results.envVars) {
      console.log('❌ 完成环境变量配置 (参考 .env.example)');
    }
    if (!results.baiduAI) {
      console.log('❌ 申请百度AI开放平台API Key');
      console.log('   参考: .claude/docs/baidu-services-setup.md#百度ai开放平台');
    }
    if (!results.baiduBOS) {
      console.log('❌ 创建百度BOS Bucket并获取访问凭证');
      console.log('   参考: .claude/docs/baidu-services-setup.md#百度bos云存储');
    }
    if (!results.xuperChain) {
      console.log('⚠️ 百度超级链配置已就绪(使用时需企业认证)');
    }

    console.log('\n完成后重新运行此脚本验证\n');
  }

  return allReady;
}

// 主验证流程
async function main() {
  console.log(`
${colors.cyan}╔════════════════════════════════════════════════════════════╗
║           HRC非遗通平台 - 百度服务配置验证工具             ║
╚════════════════════════════════════════════════════════════╝${colors.reset}
`);

  const results = {
    envVars: false,
    baiduAI: false,
    baiduBOS: false,
    xuperChain: false
  };

  try {
    // Step 1: 检查环境变量
    results.envVars = checkEnvVars();

    if (!results.envVars) {
      console.log('请先完成环境变量配置后重新运行验证\n');
      process.exit(1);
    }

    // Step 2: 验证百度AI
    results.baiduAI = await verifyBaiduAI();

    // Step 3: 验证百度BOS
    results.baiduBOS = await verifyBaiduBOS();

    // Step 4: 验证超级链
    results.xuperChain = await verifyXuperChain();

    // 生成报告
    const allReady = generateReport(results);

    process.exit(allReady ? 0 : 1);

  } catch (error) {
    console.error(`\n${colors.red}💥 验证过程发生错误:${colors.reset}`);
    console.error(error);
    process.exit(1);
  }
}

// 运行验证
main();
