/**
 * HRC智能合约部署脚本
 * 部署顺序:
 * 1. HRCHeritageFund (传承基金)
 * 2. HRCHeritageNFT (非遗NFT主合约)
 *
 * 运行命令:
 * - 测试网: npx hardhat run scripts/deploy.js --network mumbai
 * - 主网: npx hardhat run scripts/deploy.js --network polygon
 */

const hre = require('hardhat');

async function main() {
  console.log('\n🚀 开始部署HRC智能合约到Polygon网络...\n');

  // 获取部署账户
  const [deployer] = await hre.ethers.getSigners();
  console.log('📋 部署账户:', deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log(
    '💰 账户余额:',
    hre.ethers.formatEther(balance),
    'MATIC\n'
  );

  // ============================================
  // Step 1: 部署传承基金合约
  // ============================================
  console.log('📦 Step 1: 部署HRCHeritageFund合约...');

  const HRCHeritageFund = await hre.ethers.getContractFactory('HRCHeritageFund');
  const fund = await HRCHeritageFund.deploy();

  await fund.waitForDeployment();
  const fundAddress = await fund.getAddress();

  console.log('✅ HRCHeritageFund已部署:', fundAddress);
  console.log('   交易哈希:', fund.deploymentTransaction().hash);
  console.log();

  // ============================================
  // Step 2: 部署NFT主合约
  // ============================================
  console.log('📦 Step 2: 部署HRCHeritageNFT合约...');

  const platformFeeRecipient = deployer.address; // 可修改为指定地址

  const HRCHeritageNFT = await hre.ethers.getContractFactory('HRCHeritageNFT');
  const nft = await HRCHeritageNFT.deploy(fundAddress, platformFeeRecipient);

  await nft.waitForDeployment();
  const nftAddress = await nft.getAddress();

  console.log('✅ HRCHeritageNFT已部署:', nftAddress);
  console.log('   交易哈希:', nft.deploymentTransaction().hash);
  console.log('   传承基金地址:', fundAddress);
  console.log('   平台手续费接收地址:', platformFeeRecipient);
  console.log();

  // ============================================
  // Step 3: 等待区块确认
  // ============================================
  console.log('⏳ 等待6个区块确认(用于合约验证)...');

  await fund.deploymentTransaction().wait(6);
  await nft.deploymentTransaction().wait(6);

  console.log('✅ 区块确认完成\n');

  // ============================================
  // Step 4: 验证合约(仅在非本地网络)
  // ============================================
  const network = await hre.ethers.provider.getNetwork();

  if (network.chainId !== 31337n) {
    console.log('🔍 在Polygonscan上验证合约...\n');

    try {
      // 验证HRCHeritageFund
      console.log('验证HRCHeritageFund...');
      await hre.run('verify:verify', {
        address: fundAddress,
        constructorArguments: [],
      });
      console.log('✅ HRCHeritageFund验证成功\n');
    } catch (error) {
      console.log('⚠️  HRCHeritageFund验证失败:', error.message);
      console.log('   可稍后手动验证\n');
    }

    try {
      // 验证HRCHeritageNFT
      console.log('验证HRCHeritageNFT...');
      await hre.run('verify:verify', {
        address: nftAddress,
        constructorArguments: [fundAddress, platformFeeRecipient],
      });
      console.log('✅ HRCHeritageNFT验证成功\n');
    } catch (error) {
      console.log('⚠️  HRCHeritageNFT验证失败:', error.message);
      console.log('   可稍后手动验证\n');
    }
  }

  // ============================================
  // Step 5: 生成部署摘要
  // ============================================
  console.log('═══════════════════════════════════════════════════════');
  console.log('🎉 部署完成!');
  console.log('═══════════════════════════════════════════════════════');
  console.log();
  console.log('📝 部署信息:');
  console.log('   网络:', network.name, `(Chain ID: ${network.chainId})`);
  console.log('   部署账户:', deployer.address);
  console.log();
  console.log('📋 合约地址:');
  console.log('   HRCHeritageFund:', fundAddress);
  console.log('   HRCHeritageNFT:', nftAddress);
  console.log();
  console.log('🔗 区块浏览器:');

  const explorerBase =
    network.chainId === 137n
      ? 'https://polygonscan.com'
      : 'https://mumbai.polygonscan.com';

  console.log('   传承基金:', `${explorerBase}/address/${fundAddress}`);
  console.log('   非遗NFT:', `${explorerBase}/address/${nftAddress}`);
  console.log();
  console.log('📌 下一步操作:');
  console.log('   1. 将合约地址更新到.env文件:');
  console.log(`      NFT_CONTRACT_ADDRESS=${nftAddress}`);
  console.log(`      HERITAGE_FUND_CONTRACT_ADDRESS=${fundAddress}`);
  console.log();
  console.log('   2. 在OpenSea上验证Collection:');

  const openseaBase =
    network.chainId === 137n
      ? 'https://opensea.io'
      : 'https://testnets.opensea.io';

  console.log(`      ${openseaBase}/assets/matic/${nftAddress}`);
  console.log();
  console.log('   3. 测试NFT铸造功能:');
  console.log('      npm run verify:baidu (验证后端服务)');
  console.log('      POST /api/nft/mint (调用铸造API)');
  console.log();
  console.log('═══════════════════════════════════════════════════════\n');

  // 保存部署信息到JSON文件
  const fs = require('fs');
  const deploymentInfo = {
    network: network.name,
    chainId: network.chainId.toString(),
    deployer: deployer.address,
    contracts: {
      HRCHeritageFund: fundAddress,
      HRCHeritageNFT: nftAddress,
    },
    timestamp: new Date().toISOString(),
  };

  const fileName = `deployment-${network.name}-${Date.now()}.json`;
  fs.writeFileSync(
    `./deployments/${fileName}`,
    JSON.stringify(deploymentInfo, null, 2)
  );

  console.log('💾 部署信息已保存到:', `deployments/${fileName}\n`);
}

// 执行部署
main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error('💥 部署失败:', error);
    process.exit(1);
  });
