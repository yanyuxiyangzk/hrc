# API接口规范文档

基于Flutter DeFi+NFT应用的功能需求，设计完整的RESTful API接口规范，支持移动端、Web端和第三方应用集成。

## 📋 API设计原则

### RESTful设计规范
- **资源导向**: URL表示资源，HTTP方法表示操作
- **无状态**: 每个请求包含处理所需的所有信息
- **统一接口**: 标准化的HTTP方法和状态码
- **分层系统**: 客户端无需知道服务器架构细节

### API版本控制
```yaml
版本策略: URL路径版本控制
格式: /api/v{version}/{resource}
示例: /api/v1/users
当前版本: v1
版本兼容性: 向后兼容至少2个版本
```

### 通用响应格式
```json
{
  "success": true,
  "code": 200,
  "message": "操作成功",
  "data": {},
  "timestamp": "2024-01-15T10:30:00Z",
  "requestId": "req_1234567890"
}
```

## 🔐 认证与授权

### JWT认证机制
```yaml
认证流程:
  1. 客户端发送登录请求
  2. 服务器验证用户凭据
  3. 返回access_token和refresh_token
  4. 客户端在请求头中携带token
  5. 服务器验证token有效性

Token格式:
  Header: Authorization: Bearer {access_token}
  有效期: Access Token 2小时，Refresh Token 30天
  算法: HS256
```

### 权限控制
```yaml
权限级别:
  - public: 公开接口，无需认证
  - authenticated: 需要登录认证
  - verified: 需要身份验证
  - premium: 需要会员权限
  - admin: 需要管理员权限

权限标识:
  - user:read: 读取用户信息
  - user:write: 修改用户信息
  - wallet:read: 查看钱包信息
  - wallet:write: 钱包操作权限
  - trading:execute: 交易执行权限
  - nft:mint: NFT铸造权限
```

## 👤 用户服务API

### 用户注册
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "username": "user123",
  "email": "user@example.com",
  "password": "SecurePassword123",
  "phone": "+86-13800138000",
  "referralCode": "REF123456"
}
```

**响应示例**:
```json
{
  "success": true,
  "code": 201,
  "message": "注册成功",
  "data": {
    "userId": "usr_1234567890",
    "username": "user123",
    "email": "user@example.com",
    "status": "pending_verification",
    "createdAt": "2024-01-15T10:30:00Z"
  }
}
```

### 用户登录
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePassword123",
  "deviceId": "device_12345",
  "remember": true
}
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "message": "登录成功",
  "data": {
    "accessToken": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "refresh_token_here",
    "expiresIn": 7200,
    "tokenType": "Bearer",
    "user": {
      "id": "usr_1234567890",
      "username": "user123",
      "email": "user@example.com",
      "avatar": "https://avatar.url",
      "kycLevel": 2,
      "permissions": ["user:read", "wallet:read", "trading:execute"]
    }
  }
}
```

### 获取用户信息
```http
GET /api/v1/users/profile
Authorization: Bearer {access_token}
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "id": "usr_1234567890",
    "username": "user123",
    "email": "user@example.com",
    "phone": "+86-138****8000",
    "firstName": "张",
    "lastName": "三",
    "avatar": "https://avatar.url",
    "bio": "DeFi爱好者",
    "country": "CN",
    "kycLevel": 2,
    "accountLevel": "premium",
    "createdAt": "2024-01-01T00:00:00Z",
    "lastLoginAt": "2024-01-15T10:30:00Z",
    "preferences": {
      "language": "zh-CN",
      "currency": "CNY",
      "notifications": {
        "email": true,
        "push": true,
        "sms": false
      }
    }
  }
}
```

### 更新用户信息
```http
PUT /api/v1/users/profile
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "firstName": "张",
  "lastName": "三",
  "bio": "专业的DeFi投资者",
  "preferences": {
    "language": "zh-CN",
    "currency": "CNY"
  }
}
```

## 💰 钱包服务API

### 获取钱包列表
```http
GET /api/v1/wallets
Authorization: Bearer {access_token}
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "wallets": [
      {
        "id": "wal_1234567890",
        "address": "0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2",
        "network": "ethereum",
        "type": "hot",
        "isDefault": true,
        "name": "主钱包",
        "balance": {
          "totalValue": "12345.67",
          "currency": "USD"
        },
        "assets": [
          {
            "tokenAddress": "0x0000000000000000000000000000000000000000",
            "symbol": "ETH",
            "name": "Ethereum",
            "balance": "5.234567890123456789",
            "decimals": 18,
            "price": "2500.00",
            "value": "13086.42"
          },
          {
            "tokenAddress": "0xA0b86a33E6441b8b2F3B5FACA9c4B9F83F1f4D9A",
            "symbol": "SXC",
            "name": "苏绣币",
            "balance": "1000.000000000000000000",
            "decimals": 18,
            "price": "1.00",
            "value": "1000.00"
          }
        ],
        "createdAt": "2024-01-01T00:00:00Z"
      }
    ],
    "pagination": {
      "total": 1,
      "page": 1,
      "limit": 20
    }
  }
}
```

### 创建钱包
```http
POST /api/v1/wallets
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "network": "ethereum",
  "type": "hot",
  "name": "ETH钱包",
  "password": "wallet_password"
}
```

### 获取交易历史
```http
GET /api/v1/wallets/{walletId}/transactions?page=1&limit=20&type=all
Authorization: Bearer {access_token}
```

**查询参数**:
- `page`: 页码 (默认: 1)
- `limit`: 每页数量 (默认: 20, 最大: 100)
- `type`: 交易类型 (all, send, receive, swap, stake)
- `startDate`: 开始日期 (ISO 8601格式)
- `endDate`: 结束日期 (ISO 8601格式)
- `tokenSymbol`: 代币符号筛选

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "transactions": [
      {
        "id": "txn_1234567890",
        "txHash": "0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890",
        "type": "send",
        "status": "confirmed",
        "fromAddress": "0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2",
        "toAddress": "0x123456789abcdef123456789abcdef123456789a",
        "amount": "100.000000000000000000",
        "tokenSymbol": "SXC",
        "tokenName": "苏绣币",
        "gasUsed": "21000",
        "gasPrice": "20.000000000",
        "gasFee": "0.00042",
        "blockNumber": 18500000,
        "blockTimestamp": "2024-01-15T10:00:00Z",
        "confirmations": 12,
        "createdAt": "2024-01-15T10:00:00Z"
      }
    ],
    "pagination": {
      "total": 150,
      "page": 1,
      "limit": 20,
      "totalPages": 8
    },
    "summary": {
      "totalSent": "5000.00",
      "totalReceived": "12000.00",
      "totalFees": "15.67",
      "transactionCount": 150
    }
  }
}
```

### 发起转账
```http
POST /api/v1/wallets/{walletId}/transfer
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "toAddress": "0x123456789abcdef123456789abcdef123456789a",
  "amount": "100.0",
  "tokenSymbol": "SXC",
  "gasPrice": "20",
  "gasLimit": "21000",
  "memo": "转账备注"
}
```

## 📈 交易服务API

### 获取交易对列表
```http
GET /api/v1/trading/pairs
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "pairs": [
      {
        "symbol": "SXC/USDT",
        "baseAsset": "SXC",
        "quoteAsset": "USDT",
        "status": "trading",
        "price": "1.2345",
        "priceChange": "0.0123",
        "priceChangePercent": "1.01",
        "volume": "1234567.89",
        "high": "1.25",
        "low": "1.20",
        "openPrice": "1.22",
        "closePrice": "1.2345",
        "count": 15678,
        "minQty": "0.01",
        "maxQty": "1000000",
        "stepSize": "0.01",
        "minNotional": "10",
        "makerFee": "0.001",
        "takerFee": "0.002"
      }
    ]
  }
}
```

### 获取K线数据
```http
GET /api/v1/trading/klines?symbol=SXC/USDT&interval=1h&limit=100
```

**查询参数**:
- `symbol`: 交易对符号
- `interval`: 时间间隔 (1m, 5m, 15m, 30m, 1h, 4h, 1d, 1w, 1M)
- `limit`: 数据条数 (默认: 100, 最大: 1000)
- `startTime`: 开始时间戳 (毫秒)
- `endTime`: 结束时间戳 (毫秒)

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "klines": [
      [
        1704024000000,    // 开盘时间戳
        "1.2300",         // 开盘价
        "1.2400",         // 最高价
        "1.2200",         // 最低价
        "1.2345",         // 收盘价
        "123456.789",     // 成交量
        1704027599999,    // 收盘时间戳
        "152345.678",     // 成交额
        1234,             // 成交笔数
        "56789.123",      // 主动买入成交量
        "70123.456"       // 主动买入成交额
      ]
    ]
  }
}
```

### 获取订单簿
```http
GET /api/v1/trading/depth?symbol=SXC/USDT&limit=100
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "symbol": "SXC/USDT",
    "bids": [
      ["1.2340", "100.00"],    // [价格, 数量]
      ["1.2339", "150.50"],
      ["1.2338", "200.25"]
    ],
    "asks": [
      ["1.2345", "80.00"],
      ["1.2346", "120.75"],
      ["1.2347", "95.30"]
    ],
    "timestamp": 1704024000000
  }
}
```

### 创建订单
```http
POST /api/v1/trading/orders
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "symbol": "SXC/USDT",
  "side": "buy",
  "type": "limit",
  "quantity": "100.00",
  "price": "1.2300",
  "timeInForce": "GTC",
  "stopPrice": "1.2000",
  "icebergQty": "10.00"
}
```

### 获取订单历史
```http
GET /api/v1/trading/orders?symbol=SXC/USDT&status=all&page=1&limit=20
Authorization: Bearer {access_token}
```

## 🖼️ NFT服务API

### 获取NFT系列列表
```http
GET /api/v1/nft/collections?category=all&sort=volume&page=1&limit=20
```

**查询参数**:
- `category`: 分类筛选 (all, art, heritage, photography, music)
- `sort`: 排序方式 (volume, price, created, trending)
- `verified`: 是否只显示认证系列 (true, false)

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "collections": [
      {
        "id": "col_1234567890",
        "contractAddress": "0xabcdef1234567890abcdef1234567890abcdef12",
        "name": "苏绣艺术系列",
        "symbol": "SXART",
        "description": "传统苏绣工艺的数字化呈现",
        "coverImage": "https://images.example.com/collection-cover.jpg",
        "bannerImage": "https://images.example.com/collection-banner.jpg",
        "category": "heritage",
        "verified": true,
        "creator": {
          "id": "usr_creator123",
          "username": "苏绣大师",
          "avatar": "https://avatar.example.com/creator.jpg",
          "verified": true
        },
        "stats": {
          "totalSupply": 1000,
          "owners": 856,
          "floorPrice": "0.5",
          "totalVolume": "1234.56",
          "totalSales": 3456,
          "averagePrice": "0.89"
        },
        "royalty": {
          "percentage": 5.0,
          "recipient": "0x742F35Cc6334C4532C80B7FA4C4F1C4C0B48C6C2"
        },
        "createdAt": "2024-01-01T00:00:00Z"
      }
    ],
    "pagination": {
      "total": 250,
      "page": 1,
      "limit": 20,
      "totalPages": 13
    }
  }
}
```

### 获取NFT详情
```http
GET /api/v1/nft/items/{tokenId}
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "id": "nft_1234567890",
    "tokenId": "123",
    "contractAddress": "0xabcdef1234567890abcdef1234567890abcdef12",
    "name": "牡丹花开",
    "description": "精美的苏绣牡丹花图案，展现传统工艺之美",
    "image": "https://images.example.com/nft-123.jpg",
    "animationUrl": "https://videos.example.com/nft-123.mp4",
    "externalUrl": "https://heritage.example.com/artwork/123",
    "collection": {
      "id": "col_1234567890",
      "name": "苏绣艺术系列",
      "contractAddress": "0xabcdef1234567890abcdef1234567890abcdef12"
    },
    "creator": {
      "id": "usr_creator123",
      "username": "苏绣大师",
      "avatar": "https://avatar.example.com/creator.jpg"
    },
    "owner": {
      "id": "usr_owner456",
      "username": "收藏家",
      "avatar": "https://avatar.example.com/owner.jpg"
    },
    "attributes": [
      {
        "traitType": "工艺类型",
        "value": "苏绣",
        "rarity": 15.6
      },
      {
        "traitType": "图案",
        "value": "牡丹",
        "rarity": 8.3
      },
      {
        "traitType": "颜色",
        "value": "红色",
        "rarity": 25.7
      }
    ],
    "rarity": {
      "rank": 45,
      "score": 156.7,
      "total": 1000
    },
    "pricing": {
      "currentPrice": "1.5",
      "currency": "ETH",
      "usdPrice": "3750.00",
      "lastSalePrice": "1.2",
      "lastSaleDate": "2024-01-10T15:30:00Z"
    },
    "blockchain": {
      "network": "ethereum",
      "tokenStandard": "ERC-721",
      "mintTimestamp": "2024-01-01T00:00:00Z",
      "mintTransactionHash": "0xmint_hash_here"
    },
    "status": "listed",
    "createdAt": "2024-01-01T00:00:00Z",
    "updatedAt": "2024-01-15T10:30:00Z"
  }
}
```

### 铸造NFT
```http
POST /api/v1/nft/mint
Authorization: Bearer {access_token}
Content-Type: multipart/form-data

{
  "collectionId": "col_1234567890",
  "name": "新作品名称",
  "description": "作品描述",
  "image": (file),
  "attributes": [
    {
      "traitType": "工艺类型",
      "value": "苏绣"
    }
  ],
  "royaltyPercentage": 5.0,
  "price": "1.0",
  "currency": "ETH"
}
```

### 创建拍卖
```http
POST /api/v1/nft/auctions
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "nftItemId": "nft_1234567890",
  "startingPrice": "0.5",
  "reservePrice": "2.0",
  "currency": "ETH",
  "duration": 86400,
  "startTime": "2024-01-20T00:00:00Z"
}
```

## 💎 DeFi服务API

### 获取质押池列表
```http
GET /api/v1/defi/staking/pools
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "pools": [
      {
        "id": "pool_stable_sxc",
        "name": "苏绣币稳健质押",
        "tokenSymbol": "SXC",
        "tokenName": "苏绣币",
        "apy": "8.5",
        "lockPeriod": 30,
        "minStakeAmount": "100.0",
        "maxStakeAmount": "100000.0",
        "totalStaked": "5234567.89",
        "poolCapacity": "10000000.0",
        "availableCapacity": "4765432.11",
        "riskLevel": "low",
        "autoCompound": true,
        "status": "active",
        "features": [
          "每日收益发放",
          "灵活提取",
          "自动复投"
        ],
        "description": "适合稳健投资者的低风险质押产品",
        "startDate": "2024-01-01T00:00:00Z",
        "endDate": null
      },
      {
        "id": "pool_enhanced_multi",
        "name": "多币种增强质押",
        "tokenSymbol": "MULTI",
        "tokenName": "多币种组合",
        "apy": "12.8",
        "lockPeriod": 90,
        "minStakeAmount": "500.0",
        "maxStakeAmount": "50000.0",
        "totalStaked": "2345678.90",
        "poolCapacity": "5000000.0",
        "availableCapacity": "2654321.10",
        "riskLevel": "medium",
        "autoCompound": false,
        "status": "active",
        "features": [
          "周收益发放",
          "多币种分散风险",
          "专业策略管理"
        ],
        "description": "通过多币种组合降低风险的中等收益产品",
        "startDate": "2024-01-01T00:00:00Z",
        "endDate": "2024-12-31T23:59:59Z"
      }
    ]
  }
}
```

### 创建质押
```http
POST /api/v1/defi/staking
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "poolId": "pool_stable_sxc",
  "amount": "1000.0",
  "autoCompound": true
}
```

### 获取用户质押记录
```http
GET /api/v1/defi/staking/records?status=active&page=1&limit=20
Authorization: Bearer {access_token}
```

**响应示例**:
```json
{
  "success": true,
  "code": 200,
  "data": {
    "records": [
      {
        "id": "stake_1234567890",
        "pool": {
          "id": "pool_stable_sxc",
          "name": "苏绣币稳健质押",
          "tokenSymbol": "SXC",
          "apy": "8.5"
        },
        "stakedAmount": "1000.0",
        "currentValue": "1045.67",
        "accumulatedRewards": "45.67",
        "dailyRewards": "2.33",
        "startDate": "2024-01-01T00:00:00Z",
        "endDate": "2024-01-31T00:00:00Z",
        "status": "active",
        "autoCompound": true,
        "nextRewardDate": "2024-01-16T00:00:00Z",
        "canWithdraw": false,
        "penaltyFee": "0.0",
        "createdAt": "2024-01-01T00:00:00Z"
      }
    ],
    "summary": {
      "totalStaked": "5000.0",
      "totalValue": "5234.56",
      "totalRewards": "234.56",
      "dailyRewards": "12.45",
      "averageApy": "9.2"
    },
    "pagination": {
      "total": 5,
      "page": 1,
      "limit": 20
    }
  }
}
```

## 📊 数据分析API

### 获取市场统计
```http
GET /api/v1/analytics/market/stats
```

### 获取用户投资分析
```http
GET /api/v1/analytics/portfolio
Authorization: Bearer {access_token}
```

### 获取收益报告
```http
GET /api/v1/analytics/yield-report?period=30d
Authorization: Bearer {access_token}
```

## 🔔 通知服务API

### 获取通知列表
```http
GET /api/v1/notifications?type=all&status=unread&page=1&limit=20
Authorization: Bearer {access_token}
```

### 标记通知已读
```http
PUT /api/v1/notifications/{notificationId}/read
Authorization: Bearer {access_token}
```

### 更新通知设置
```http
PUT /api/v1/notifications/settings
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "email": {
    "enabled": true,
    "trading": true,
    "security": true,
    "marketing": false
  },
  "push": {
    "enabled": true,
    "priceAlert": true,
    "orderUpdate": true,
    "newMessage": false
  },
  "sms": {
    "enabled": false,
    "security": true,
    "trading": false
  }
}
```

## 📱 错误处理

### 错误码规范
```yaml
成功响应: 200-299
客户端错误: 400-499
服务器错误: 500-599

具体错误码:
  400: 请求参数错误
  401: 未授权访问
  403: 权限不足
  404: 资源不存在
  409: 资源冲突
  429: 请求频率过高
  500: 服务器内部错误
  502: 网关错误
  503: 服务不可用
```

### 错误响应格式
```json
{
  "success": false,
  "code": 400,
  "message": "请求参数错误",
  "error": {
    "type": "VALIDATION_ERROR",
    "details": [
      {
        "field": "email",
        "message": "邮箱格式不正确"
      }
    ]
  },
  "timestamp": "2024-01-15T10:30:00Z",
  "requestId": "req_1234567890"
}
```

## 📈 API限流

### 限流策略
```yaml
用户级别限流:
  - 未认证用户: 100次/小时
  - 普通用户: 1000次/小时
  - 会员用户: 5000次/小时
  - VIP用户: 10000次/小时

接口级别限流:
  - 交易接口: 10次/分钟
  - 查询接口: 60次/分钟
  - 上传接口: 5次/分钟

IP级别限流:
  - 全局限制: 10000次/小时
  - 登录接口: 10次/小时
  - 注册接口: 5次/小时
```

## 📋 API文档工具

### Swagger配置
```yaml
openapi: 3.0.0
info:
  title: HRC DeFi+NFT API
  version: 1.0.0
  description: 非遗文化DeFi+NFT平台API接口文档
  contact:
    name: API支持
    email: api-support@hrc.example.com
servers:
  - url: https://api.hrc.example.com/v1
    description: 生产环境
  - url: https://api-staging.hrc.example.com/v1
    description: 测试环境
```

这个API文档为Flutter应用提供了完整的后端接口规范，确保前后端开发的一致性和高效协作。