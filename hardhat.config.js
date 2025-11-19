/**
 * Hardhat配置文件
 * HRC非遗通平台 - Polygon智能合约开发配置
 */

require('@nomicfoundation/hardhat-toolbox');
require('@nomiclabs/hardhat-ethers');
require('@nomiclabs/hardhat-etherscan');
require('dotenv').config({ path: './backend/.env.development' });

const POLYGON_RPC_URL = process.env.POLYGON_RPC_URL || 'https://polygon-mumbai.g.alchemy.com/v2/YOUR-API-KEY';
const DEPLOYER_PRIVATE_KEY = process.env.DEPLOYER_PRIVATE_KEY || '0x0000000000000000000000000000000000000000000000000000000000000000';
const POLYGONSCAN_API_KEY = process.env.POLYGONSCAN_API_KEY || '';

/** @type import('hardhat/config').HardhatUserConfig */
module.exports = {
  solidity: {
    version: '0.8.20',
    settings: {
      optimizer: {
        enabled: true,
        runs: 200,
      },
    },
  },

  networks: {
    // Polygon Mumbai测试网
    mumbai: {
      url: POLYGON_RPC_URL,
      accounts: DEPLOYER_PRIVATE_KEY !== '0x0000000000000000000000000000000000000000000000000000000000000000'
        ? [DEPLOYER_PRIVATE_KEY]
        : [],
      chainId: 80001,
      gasPrice: 'auto',
    },

    // Polygon主网
    polygon: {
      url: process.env.POLYGON_NETWORK === 'mainnet'
        ? process.env.POLYGON_RPC_URL
        : POLYGON_RPC_URL,
      accounts: DEPLOYER_PRIVATE_KEY !== '0x0000000000000000000000000000000000000000000000000000000000000000'
        ? [DEPLOYER_PRIVATE_KEY]
        : [],
      chainId: 137,
      gasPrice: 'auto',
    },

    // 本地Hardhat网络(用于测试)
    hardhat: {
      chainId: 31337,
    },
  },

  // Polygonscan合约验证配置
  etherscan: {
    apiKey: {
      polygon: POLYGONSCAN_API_KEY,
      polygonMumbai: POLYGONSCAN_API_KEY,
    },
  },

  // 路径配置
  paths: {
    sources: './contracts',
    tests: './test/contracts',
    cache: './cache',
    artifacts: './artifacts',
  },

  // Gas报告配置
  gasReporter: {
    enabled: process.env.REPORT_GAS === 'true',
    currency: 'USD',
    coinmarketcap: process.env.COINMARKETCAP_API_KEY,
  },
};
