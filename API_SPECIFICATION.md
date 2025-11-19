# HRC非遗通API接口规范文档

> **文档状态**：已发布
> **版本号**：v1.0
> **创建日期**：2025-09-20
> **最后更新**：2025-09-20
> **负责人**：API架构师
> **审核人**：技术总监

## 📋 文档概述

本文档定义了HRC非遗通平台的完整API接口规范，包括RESTful API设计标准、核心业务接口、区块链交互接口、第三方服务接口，为前后端开发提供统一的接口契约。

## 🎯 目标读者

- **主要用户**：前端开发工程师、后端开发工程师、测试工程师、第三方集成开发者
- **使用场景**：接口开发、接口测试、系统集成、API文档查询
- **前置知识**：RESTful API设计、HTTP协议、JSON数据格式、区块链技术基础

---

## 🏗️ API设计规范

### 基础规范

#### 协议与域名
```
开发环境：https://dev-api.hrc-heritage.com
测试环境：https://test-api.hrc-heritage.com
生产环境：https://api.hrc-heritage.com

协议：HTTPS（强制）
端口：443
版本：/api/v1/
```

#### RESTful设计原则
```
HTTP方法使用规范：
├── GET：查询数据，幂等操作
├── POST：创建资源，非幂等操作
├── PUT：完整更新资源，幂等操作
├── PATCH：部分更新资源，幂等操作
├── DELETE：删除资源，幂等操作
└── OPTIONS：获取支持的HTTP方法

URL设计规范：
├── 使用复数名词：/api/v1/users、/api/v1/assets
├── 层级关系：/api/v1/users/{userId}/assets
├── 查询参数：/api/v1/assets?category=suzhou_embroidery&page=1
├── 避免动词：使用HTTP方法表达动作
└── 小写字母：使用小写字母和下划线
```

### 统一响应格式

#### 成功响应格式
```typescript
interface ApiResponse<T> {
  code: number;           // 业务状态码
  message: string;        // 响应消息
  data: T;               // 响应数据
  timestamp: number;      // 响应时间戳
  request_id: string;     // 请求唯一标识
  version: string;        // API版本
}

// 示例
{
  "code": 200,
  "message": "success",
  "data": {
    "user_id": "uuid-1234",
    "username": "alice"
  },
  "timestamp": 1632150000000,
  "request_id": "req_abc123",
  "version": "v1.0"
}
```

#### 分页响应格式
```typescript
interface PaginatedResponse<T> {
  list: T[];
  pagination: {
    page: number;         // 当前页码
    size: number;         // 每页大小
    total: number;        // 总记录数
    total_pages: number;  // 总页数
    has_next: boolean;    // 是否有下一页
    has_prev: boolean;    // 是否有上一页
  };
}

// 示例
{
  "code": 200,
  "message": "success",
  "data": {
    "list": [...],
    "pagination": {
      "page": 1,
      "size": 20,
      "total": 100,
      "total_pages": 5,
      "has_next": true,
      "has_prev": false
    }
  }
}
```

#### 错误响应格式
```typescript
interface ErrorResponse {
  code: number;           // 错误状态码
  message: string;        // 错误消息
  error: {
    type: string;         // 错误类型
    details: string;      // 详细错误信息
    field?: string;       // 错误字段（表单验证）
    trace_id?: string;    // 错误追踪ID
  };
  timestamp: number;
  request_id: string;
}

// 示例
{
  "code": 400,
  "message": "Invalid request parameters",
  "error": {
    "type": "VALIDATION_ERROR",
    "details": "Phone number format is invalid",
    "field": "phone",
    "trace_id": "trace_xyz789"
  },
  "timestamp": 1632150000000,
  "request_id": "req_abc123"
}
```

### 状态码规范

#### HTTP状态码
```
成功响应：
├── 200 OK：请求成功
├── 201 Created：资源创建成功
├── 202 Accepted：请求已接受，异步处理
├── 204 No Content：请求成功，无返回内容
└── 206 Partial Content：部分内容返回

客户端错误：
├── 400 Bad Request：请求参数错误
├── 401 Unauthorized：未认证
├── 403 Forbidden：权限不足
├── 404 Not Found：资源不存在
├── 405 Method Not Allowed：方法不被允许
├── 409 Conflict：资源冲突
├── 422 Unprocessable Entity：请求格式正确但语义错误
└── 429 Too Many Requests：请求频率限制

服务端错误：
├── 500 Internal Server Error：服务器内部错误
├── 502 Bad Gateway：网关错误
├── 503 Service Unavailable：服务不可用
└── 504 Gateway Timeout：网关超时
```

#### 业务状态码
```
成功状态码（200-299）：
├── 200：操作成功
├── 201：创建成功
├── 202：请求已接受
└── 204：删除成功

客户端错误（400-499）：
├── 400：请求参数错误
├── 401：未登录或token过期
├── 403：权限不足
├── 404：资源不存在
├── 409：资源冲突
├── 422：数据验证失败
└── 429：请求过于频繁

服务端错误（500-599）：
├── 500：服务器内部错误
├── 501：功能未实现
├── 502：第三方服务错误
└── 503：服务暂时不可用

业务错误（1000-9999）：
├── 1001：用户不存在
├── 1002：密码错误
├── 1003：账号已被冻结
├── 2001：资产不存在
├── 2002：资产状态错误
├── 3001：余额不足
├── 3002：交易失败
└── ...
```

### 认证与授权

#### JWT认证机制
```typescript
// 请求头格式
Authorization: Bearer <access_token>
Content-Type: application/json

// JWT Payload结构
interface JWTPayload {
  user_id: string;
  user_type: 'normal' | 'inheritor' | 'investor' | 'expert' | 'operator';
  kyc_status: 'none' | 'pending' | 'approved' | 'rejected';
  permissions: string[];
  iat: number;  // 签发时间
  exp: number;  // 过期时间
  jti: string;  // JWT ID
}
```

#### 权限验证
```typescript
// 权限验证响应
{
  "code": 403,
  "message": "Insufficient permissions",
  "error": {
    "type": "PERMISSION_DENIED",
    "details": "User does not have permission to access this resource",
    "required_permission": "asset:create"
  }
}
```

### 请求限制

#### 频率限制
```
限制规则：
├── 未认证用户：100次/小时
├── 普通用户：1000次/小时
├── 认证用户：5000次/小时
├── 投资者用户：10000次/小时
└── API专用：50000次/小时

响应头：
├── X-RateLimit-Limit：限制总数
├── X-RateLimit-Remaining：剩余次数
├── X-RateLimit-Reset：重置时间
└── Retry-After：重试等待时间（超限时）
```

#### 请求大小限制
```
大小限制：
├── GET请求：URL长度 ≤ 2048字符
├── POST/PUT请求体：≤ 10MB
├── 文件上传：≤ 100MB
├── 图片上传：≤ 10MB（单张）
└── 批量操作：≤ 100条记录
```

---

## 👤 用户认证服务API

### 用户注册

#### 手机号注册
```http
POST /api/v1/auth/register
Content-Type: application/json

{
  "phone": "13800138000",
  "password": "password123",
  "verify_code": "123456",
  "user_type": "normal",
  "nickname": "用户昵称",
  "invitation_code": "INV123456"
}
```

**响应示例**：
```json
{
  "code": 201,
  "message": "注册成功",
  "data": {
    "user_id": "usr_1234567890",
    "access_token": "eyJhbGciOiJIUzI1NiIs...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
    "expires_in": 3600,
    "user_info": {
      "user_id": "usr_1234567890",
      "phone": "13800138000",
      "nickname": "用户昵称",
      "user_type": "normal",
      "kyc_status": "none",
      "avatar_url": null,
      "created_at": "2025-09-20T10:00:00Z"
    }
  },
  "timestamp": 1632150000000,
  "request_id": "req_register_001"
}
```

### 用户登录

#### 密码登录
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "phone": "13800138000",
  "password": "password123",
  "device_info": {
    "device_id": "device123",
    "device_type": "mobile",
    "os": "iOS 15.0",
    "app_version": "1.0.0"
  }
}
```

**响应示例**：
```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiIs...",
    "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
    "expires_in": 3600,
    "user_info": {
      "user_id": "usr_1234567890",
      "phone": "13800138000",
      "nickname": "用户昵称",
      "avatar_url": "https://cdn.example.com/avatar.jpg",
      "user_type": "normal",
      "kyc_status": "approved",
      "permissions": ["trade:buy", "trade:sell"],
      "last_login_at": "2025-09-20T09:00:00Z"
    }
  }
}
```

#### 验证码登录
```http
POST /api/v1/auth/login/sms
Content-Type: application/json

{
  "phone": "13800138000",
  "verify_code": "123456"
}
```

### 发送验证码

#### 注册验证码
```http
POST /api/v1/auth/verify-code/register
Content-Type: application/json

{
  "phone": "13800138000",
  "captcha": "abc123"
}
```

**响应示例**：
```json
{
  "code": 200,
  "message": "验证码发送成功",
  "data": {
    "send_time": "2025-09-20T10:00:00Z",
    "expires_in": 300,
    "next_send_time": "2025-09-20T10:01:00Z"
  }
}
```

### Token刷新

```http
POST /api/v1/auth/refresh
Content-Type: application/json
Authorization: Bearer <refresh_token>

{
  "refresh_token": "eyJhbGciOiJIUzI1NiIs..."
}
```

### 用户注销

```http
POST /api/v1/auth/logout
Authorization: Bearer <access_token>
```

---

## 👤 用户管理服务API

### 获取用户信息

#### 获取个人信息
```http
GET /api/v1/users/profile
Authorization: Bearer <access_token>
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "user_id": "usr_1234567890",
    "phone": "13800138000",
    "email": "user@example.com",
    "nickname": "用户昵称",
    "real_name": "张三",
    "avatar_url": "https://cdn.example.com/avatar.jpg",
    "user_type": "inheritor",
    "kyc_status": "approved",
    "certification_info": {
      "level": "national",
      "category": "suzhou_embroidery",
      "certificate_number": "CERT123456",
      "approved_at": "2025-09-15T10:00:00Z"
    },
    "stats": {
      "assets_count": 15,
      "transactions_count": 32,
      "total_revenue": 150000.50
    },
    "created_at": "2025-01-01T00:00:00Z",
    "updated_at": "2025-09-20T10:00:00Z"
  }
}
```

#### 获取其他用户公开信息
```http
GET /api/v1/users/{userId}/public
```

### 更新用户信息

#### 更新基础信息
```http
PUT /api/v1/users/profile
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "nickname": "新昵称",
  "email": "newemail@example.com",
  "bio": "个人简介",
  "location": "苏州市",
  "website": "https://www.example.com"
}
```

#### 上传头像
```http
POST /api/v1/users/avatar
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

avatar: <image_file>
```

### 实名认证

#### 提交实名认证
```http
POST /api/v1/users/kyc/identity
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "real_name": "张三",
  "id_number": "110101199001011234",
  "id_front_image": "https://cdn.example.com/id_front.jpg",
  "id_back_image": "https://cdn.example.com/id_back.jpg",
  "face_image": "https://cdn.example.com/face.jpg"
}
```

#### 传承人认证
```http
POST /api/v1/users/kyc/inheritor
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "category": "suzhou_embroidery",
  "level": "provincial",
  "certificate_images": [
    "https://cdn.example.com/cert1.jpg",
    "https://cdn.example.com/cert2.jpg"
  ],
  "representative_works": [
    {
      "name": "作品名称",
      "description": "作品描述",
      "images": ["https://cdn.example.com/work1.jpg"]
    }
  ],
  "heritage_background": "传承背景介绍",
  "teaching_experience": "教学经历"
}
```

### 安全设置

#### 修改密码
```http
PUT /api/v1/users/password
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "old_password": "oldpassword123",
  "new_password": "newpassword123",
  "verify_code": "123456"
}
```

#### 设置交易密码
```http
PUT /api/v1/users/trade-password
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "trade_password": "123456",
  "verify_code": "654321"
}
```

---

## 🎨 资产管理服务API

### 资产查询

#### 获取资产列表
```http
GET /api/v1/assets?page=1&size=20&category=suzhou_embroidery&sort=created_at&order=desc&min_price=100&max_price=10000&status=trading
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "list": [
      {
        "id": "asset_1234567890",
        "name": "手工苏绣屏风",
        "category": "suzhou_embroidery",
        "description": "清代传承工艺精品",
        "images": [
          "https://cdn.example.com/asset1_main.jpg",
          "https://cdn.example.com/asset1_detail1.jpg"
        ],
        "price": 5000.00,
        "currency": "SX_COIN",
        "status": "trading",
        "owner": {
          "user_id": "usr_owner123",
          "nickname": "传承人张师傅",
          "avatar_url": "https://cdn.example.com/owner_avatar.jpg",
          "certification": {
            "level": "national",
            "verified": true
          }
        },
        "evaluation": {
          "score": 9.2,
          "cultural_value": 9.5,
          "artistic_value": 9.0,
          "craft_value": 9.3,
          "market_value": 8.8
        },
        "blockchain_info": {
          "token_id": "12345",
          "contract_address": "0x1234567890abcdef",
          "chain": "polygon"
        },
        "stats": {
          "view_count": 1250,
          "like_count": 89,
          "comment_count": 15
        },
        "created_at": "2025-09-15T10:00:00Z",
        "updated_at": "2025-09-20T10:00:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "total": 150,
      "total_pages": 8,
      "has_next": true,
      "has_prev": false
    }
  }
}
```

#### 获取资产详情
```http
GET /api/v1/assets/{assetId}
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "id": "asset_1234567890",
    "name": "手工苏绣屏风",
    "category": "suzhou_embroidery",
    "description": "清代传承工艺精品...",
    "detailed_description": "详细的文化背景介绍...",
    "metadata": {
      "material": "真丝",
      "size": "120x80x3cm",
      "weight": "2.5kg",
      "age": "150年",
      "heritage_level": "省级",
      "production_year": "1870年代",
      "preservation_condition": "完好"
    },
    "images": [
      {
        "url": "https://cdn.example.com/asset1_main.jpg",
        "type": "main",
        "description": "主图"
      },
      {
        "url": "https://cdn.example.com/asset1_detail1.jpg",
        "type": "detail",
        "description": "细节图1"
      }
    ],
    "price_info": {
      "current_price": 5000.00,
      "currency": "SX_COIN",
      "price_history": [
        {
          "price": 4800.00,
          "date": "2025-09-15T10:00:00Z"
        }
      ],
      "price_trend": "rising"
    },
    "evaluation_detail": {
      "overall_score": 9.2,
      "evaluation_date": "2025-09-10T10:00:00Z",
      "evaluators": [
        {
          "expert_id": "exp_123",
          "name": "李教授",
          "score": 9.3
        }
      ],
      "criteria_scores": {
        "cultural_value": 9.5,
        "artistic_value": 9.0,
        "craft_value": 9.3,
        "market_value": 8.8,
        "rarity_bonus": 0.2
      },
      "evaluation_report": "评估报告详细内容..."
    },
    "blockchain_info": {
      "token_id": "12345",
      "contract_address": "0x1234567890abcdef",
      "chain": "polygon",
      "tx_hash": "0xabcdef1234567890",
      "ipfs_hash": "QmHash123456",
      "mint_date": "2025-09-12T10:00:00Z"
    },
    "trading_info": {
      "is_for_sale": true,
      "listing_type": "fixed_price",
      "royalty_rate": 0.05,
      "trading_history": [
        {
          "tx_id": "tx_123",
          "type": "mint",
          "price": 0,
          "from": null,
          "to": "usr_owner123",
          "date": "2025-09-12T10:00:00Z"
        }
      ]
    },
    "owner_info": {
      "user_id": "usr_owner123",
      "nickname": "传承人张师傅",
      "real_name": "张某某",
      "avatar_url": "https://cdn.example.com/owner_avatar.jpg",
      "certification": {
        "type": "inheritor",
        "level": "national",
        "category": "suzhou_embroidery",
        "verified": true,
        "verified_at": "2025-01-15T10:00:00Z"
      },
      "stats": {
        "total_assets": 25,
        "total_sales": 15,
        "avg_rating": 4.8
      }
    }
  }
}
```

### 资产创建

#### 创建资产申请
```http
POST /api/v1/assets
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "name": "手工苏绣屏风",
  "category": "suzhou_embroidery",
  "description": "清代传承工艺精品",
  "detailed_description": "详细的文化背景和制作工艺介绍...",
  "metadata": {
    "material": "真丝",
    "size": "120x80x3cm",
    "weight": "2.5kg",
    "age": "150年",
    "heritage_level": "省级",
    "production_year": "1870年代",
    "preservation_condition": "完好"
  },
  "images": [
    "https://cdn.example.com/upload/temp1.jpg",
    "https://cdn.example.com/upload/temp2.jpg"
  ],
  "initial_price": 5000.00,
  "currency": "SX_COIN",
  "royalty_rate": 0.05
}
```

**响应示例**：
```json
{
  "code": 201,
  "message": "资产创建成功",
  "data": {
    "asset_id": "asset_1234567890",
    "status": "draft",
    "next_steps": [
      "完善资产信息",
      "预约物联网数据采集",
      "等待AI评估",
      "专家评估",
      "区块链上链"
    ],
    "estimated_completion_time": "15-20个工作日",
    "created_at": "2025-09-20T10:00:00Z"
  }
}
```

### 文件上传

#### 图片上传
```http
POST /api/v1/assets/upload/image
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

file: <image_file>
type: main|detail|certificate|process
description: 图片描述
```

**响应示例**：
```json
{
  "code": 200,
  "message": "上传成功",
  "data": {
    "file_id": "file_1234567890",
    "original_name": "suzhou_embroidery.jpg",
    "file_url": "https://cdn.example.com/upload/temp1.jpg",
    "file_size": 2048576,
    "file_type": "image/jpeg",
    "width": 1920,
    "height": 1080,
    "upload_time": "2025-09-20T10:00:00Z",
    "expires_at": "2025-09-27T10:00:00Z"
  }
}
```

### 资产评估

#### 申请专家评估
```http
POST /api/v1/assets/{assetId}/evaluation
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "evaluation_type": "comprehensive",
  "preferred_experts": ["exp_123", "exp_456"],
  "urgency": "normal",
  "notes": "评估特别要求"
}
```

#### 获取评估进度
```http
GET /api/v1/assets/{assetId}/evaluation/status
Authorization: Bearer <access_token>
```

---

## 💰 交易服务API

### 订单管理

#### 创建购买订单
```http
POST /api/v1/orders
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "asset_id": "asset_1234567890",
  "order_type": "buy",
  "quantity": 1,
  "price": 5000.00,
  "currency": "SX_COIN",
  "payment_method": "wallet_balance"
}
```

**响应示例**：
```json
{
  "code": 201,
  "message": "订单创建成功",
  "data": {
    "order_id": "order_1234567890",
    "asset_id": "asset_1234567890",
    "order_type": "buy",
    "quantity": 1,
    "unit_price": 5000.00,
    "total_amount": 5000.00,
    "currency": "SX_COIN",
    "fee_info": {
      "platform_fee": 10.00,
      "gas_fee": 2.50,
      "total_fee": 12.50
    },
    "final_amount": 5012.50,
    "status": "pending_payment",
    "expires_at": "2025-09-20T11:00:00Z",
    "created_at": "2025-09-20T10:00:00Z"
  }
}
```

#### 确认支付订单
```http
POST /api/v1/orders/{orderId}/pay
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "payment_method": "wallet_balance",
  "trade_password": "123456"
}
```

#### 获取订单详情
```http
GET /api/v1/orders/{orderId}
Authorization: Bearer <access_token>
```

#### 取消订单
```http
PUT /api/v1/orders/{orderId}/cancel
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "reason": "change_mind",
  "note": "临时改变主意"
}
```

### 交易历史

#### 获取交易记录
```http
GET /api/v1/transactions?page=1&size=20&type=all&status=completed&start_date=2025-09-01&end_date=2025-09-20
Authorization: Bearer <access_token>
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "list": [
      {
        "transaction_id": "tx_1234567890",
        "order_id": "order_1234567890",
        "type": "asset_purchase",
        "asset_info": {
          "asset_id": "asset_1234567890",
          "name": "手工苏绣屏风",
          "images": ["https://cdn.example.com/asset1_thumb.jpg"]
        },
        "counterpart": {
          "user_id": "usr_seller123",
          "nickname": "传承人张师傅",
          "avatar_url": "https://cdn.example.com/seller_avatar.jpg"
        },
        "amount_info": {
          "quantity": 1,
          "unit_price": 5000.00,
          "total_amount": 5000.00,
          "currency": "SX_COIN",
          "fee": 12.50,
          "final_amount": 5012.50
        },
        "blockchain_info": {
          "tx_hash": "0xabcdef1234567890",
          "block_number": 12345678,
          "gas_used": 150000,
          "gas_price": "20000000000"
        },
        "status": "completed",
        "created_at": "2025-09-20T10:00:00Z",
        "completed_at": "2025-09-20T10:05:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "total": 50,
      "total_pages": 3,
      "has_next": true,
      "has_prev": false
    }
  }
}
```

### 市场数据

#### 获取市场统计
```http
GET /api/v1/market/stats?period=24h&category=suzhou_embroidery
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "period": "24h",
    "category": "suzhou_embroidery",
    "stats": {
      "total_volume": 125000.50,
      "total_transactions": 48,
      "average_price": 2604.18,
      "price_change": {
        "amount": 156.30,
        "percentage": 6.39
      },
      "top_sale": {
        "asset_id": "asset_9876543210",
        "name": "明代苏绣龙袍",
        "price": 25000.00
      },
      "active_assets": 1250,
      "active_users": 892
    },
    "price_chart": [
      {
        "timestamp": 1632110400000,
        "price": 2500.00,
        "volume": 5200.00
      }
    ]
  }
}
```

---

## 💳 钱包服务API

### 钱包查询

#### 获取钱包余额
```http
GET /api/v1/wallets/balance
Authorization: Bearer <access_token>
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "wallets": [
      {
        "currency": "USDT",
        "balance": 10000.50,
        "frozen_balance": 500.00,
        "available_balance": 9500.50,
        "address": "0x1234567890abcdef1234567890abcdef12345678",
        "network": "polygon"
      },
      {
        "currency": "SX_COIN",
        "balance": 250.75,
        "frozen_balance": 0.00,
        "available_balance": 250.75,
        "address": "0xabcdef1234567890abcdef1234567890abcdef12",
        "network": "polygon"
      }
    ],
    "total_value_usd": 10585.75,
    "updated_at": "2025-09-20T10:00:00Z"
  }
}
```

#### 获取钱包地址
```http
GET /api/v1/wallets/address/{currency}
Authorization: Bearer <access_token>
```

### 转账功能

#### 发起转账
```http
POST /api/v1/wallets/transfer
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "currency": "SX_COIN",
  "to_address": "0xrecipient1234567890abcdef1234567890abcdef",
  "amount": 100.00,
  "note": "转账备注",
  "trade_password": "123456"
}
```

**响应示例**：
```json
{
  "code": 200,
  "message": "转账成功",
  "data": {
    "transaction_id": "transfer_1234567890",
    "from_address": "0x1234567890abcdef1234567890abcdef12345678",
    "to_address": "0xrecipient1234567890abcdef1234567890abcdef",
    "currency": "SX_COIN",
    "amount": 100.00,
    "fee": 0.50,
    "tx_hash": "0xtransfer123456789abcdef",
    "status": "pending",
    "estimated_confirmation_time": "2-5分钟",
    "created_at": "2025-09-20T10:00:00Z"
  }
}
```

### 充值提现

#### 获取充值地址
```http
GET /api/v1/wallets/deposit/{currency}
Authorization: Bearer <access_token>
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "currency": "USDT",
    "network": "polygon",
    "address": "0x1234567890abcdef1234567890abcdef12345678",
    "qr_code": "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=0x1234567890abcdef1234567890abcdef12345678",
    "min_deposit": 10.00,
    "fee": 0.00,
    "confirmation_blocks": 12,
    "estimated_arrival_time": "2-5分钟"
  }
}
```

#### 申请提现
```http
POST /api/v1/wallets/withdraw
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "currency": "USDT",
  "amount": 1000.00,
  "to_address": "0xrecipient1234567890abcdef1234567890abcdef",
  "network": "polygon",
  "trade_password": "123456",
  "verify_code": "123456"
}
```

### 交易记录

#### 获取钱包记录
```http
GET /api/v1/wallets/records?page=1&size=20&type=all&currency=USDT&start_date=2025-09-01&end_date=2025-09-20
Authorization: Bearer <access_token>
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "list": [
      {
        "record_id": "record_1234567890",
        "type": "deposit",
        "currency": "USDT",
        "amount": 1000.00,
        "fee": 0.00,
        "balance_before": 9000.50,
        "balance_after": 10000.50,
        "from_address": "0xexternal1234567890abcdef1234567890abcdef",
        "to_address": "0x1234567890abcdef1234567890abcdef12345678",
        "tx_hash": "0xdeposit123456789abcdef",
        "status": "completed",
        "confirmation_blocks": "12/12",
        "note": "外部充值",
        "created_at": "2025-09-20T09:00:00Z",
        "completed_at": "2025-09-20T09:05:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "total": 25,
      "total_pages": 2,
      "has_next": true,
      "has_prev": false
    }
  }
}
```

---

## 🏛️ 传承基金服务API

### 基金信息

#### 获取基金概览
```http
GET /api/v1/foundation/overview
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "total_fund": 5000000.00,
    "available_fund": 3200000.00,
    "allocated_fund": 1800000.00,
    "total_projects": 150,
    "active_projects": 45,
    "completed_projects": 105,
    "success_rate": 0.85,
    "fund_sources": [
      {
        "source": "platform_revenue",
        "amount": 3000000.00,
        "percentage": 0.60
      },
      {
        "source": "donation",
        "amount": 2000000.00,
        "percentage": 0.40
      }
    ],
    "recent_injections": [
      {
        "amount": 50000.00,
        "source": "platform_revenue",
        "date": "2025-09-20T10:00:00Z"
      }
    ],
    "updated_at": "2025-09-20T10:00:00Z"
  }
}
```

### 项目申请

#### 提交扶持申请
```http
POST /api/v1/foundation/applications
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "project_title": "苏绣技艺传承培训项目",
  "project_type": "skill_inheritance",
  "category": "suzhou_embroidery",
  "description": "面向年轻人的苏绣技艺传承培训项目",
  "detailed_plan": "详细的项目实施计划...",
  "budget_breakdown": {
    "total_amount": 50000.00,
    "items": [
      {
        "item": "培训场地租赁",
        "amount": 20000.00,
        "description": "6个月场地费用"
      },
      {
        "item": "材料采购",
        "amount": 15000.00,
        "description": "真丝、绣线等材料"
      },
      {
        "item": "导师费用",
        "amount": 10000.00,
        "description": "专业导师授课费"
      },
      {
        "item": "其他费用",
        "amount": 5000.00,
        "description": "宣传、管理等费用"
      }
    ]
  },
  "timeline": {
    "start_date": "2025-10-01",
    "end_date": "2026-03-31",
    "milestones": [
      {
        "title": "项目启动",
        "date": "2025-10-01",
        "description": "场地准备，学员招募"
      },
      {
        "title": "第一期培训",
        "date": "2025-11-01",
        "description": "基础技艺培训"
      }
    ]
  },
  "expected_outcomes": {
    "trained_students": 30,
    "skill_level": "intermediate",
    "certification_rate": 0.80,
    "employment_rate": 0.60
  },
  "supporting_documents": [
    "https://cdn.example.com/project_plan.pdf",
    "https://cdn.example.com/qualification_cert.jpg"
  ]
}
```

**响应示例**：
```json
{
  "code": 201,
  "message": "申请提交成功",
  "data": {
    "application_id": "app_1234567890",
    "project_title": "苏绣技艺传承培训项目",
    "requested_amount": 50000.00,
    "status": "submitted",
    "review_process": {
      "current_stage": "initial_review",
      "stages": [
        {
          "stage": "initial_review",
          "status": "pending",
          "estimated_duration": "3-5个工作日"
        },
        {
          "stage": "expert_evaluation",
          "status": "waiting",
          "estimated_duration": "7-10个工作日"
        },
        {
          "stage": "committee_decision",
          "status": "waiting",
          "estimated_duration": "3-5个工作日"
        }
      ]
    },
    "submitted_at": "2025-09-20T10:00:00Z",
    "estimated_completion": "2025-10-15T10:00:00Z"
  }
}
```

#### 获取申请状态
```http
GET /api/v1/foundation/applications/{applicationId}
Authorization: Bearer <access_token>
```

#### 获取申请列表
```http
GET /api/v1/foundation/applications?page=1&size=10&status=all&project_type=skill_inheritance
Authorization: Bearer <access_token>
```

### 项目管理

#### 更新项目进度
```http
PUT /api/v1/foundation/projects/{projectId}/progress
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "milestone_id": "milestone_123",
  "completion_rate": 0.75,
  "progress_report": "项目进展报告...",
  "supporting_materials": [
    "https://cdn.example.com/progress_photos.jpg",
    "https://cdn.example.com/student_list.pdf"
  ],
  "next_milestone_plan": "下一阶段计划...",
  "issues_encountered": "遇到的问题和解决方案..."
}
```

---

## 🔗 区块链交互API

### 智能合约交互

#### NFT铸造
```http
POST /api/v1/blockchain/nft/mint
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "asset_id": "asset_1234567890",
  "to_address": "0x1234567890abcdef1234567890abcdef12345678",
  "metadata": {
    "name": "手工苏绣屏风",
    "description": "清代传承工艺精品",
    "image": "https://ipfs.io/ipfs/QmHash123456",
    "attributes": [
      {
        "trait_type": "Category",
        "value": "Suzhou Embroidery"
      },
      {
        "trait_type": "Era",
        "value": "Qing Dynasty"
      },
      {
        "trait_type": "Score",
        "value": 92
      }
    ]
  },
  "royalty_rate": 0.05
}
```

**响应示例**：
```json
{
  "code": 200,
  "message": "NFT铸造成功",
  "data": {
    "transaction_id": "mint_1234567890",
    "tx_hash": "0xmint123456789abcdef",
    "token_id": "12345",
    "contract_address": "0xcontract1234567890abcdef1234567890abcdef",
    "network": "polygon",
    "gas_used": 150000,
    "gas_price": "20000000000",
    "total_fee": 0.003,
    "ipfs_hash": "QmHash123456",
    "status": "pending",
    "estimated_confirmation_time": "2-5分钟",
    "created_at": "2025-09-20T10:00:00Z"
  }
}
```

#### NFT转移
```http
POST /api/v1/blockchain/nft/transfer
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "token_id": "12345",
  "from_address": "0x1234567890abcdef1234567890abcdef12345678",
  "to_address": "0xrecipient1234567890abcdef1234567890abcdef",
  "trade_password": "123456"
}
```

### 稳定币合约

#### 发行稳定币
```http
POST /api/v1/blockchain/stablecoin/issue
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "coin_symbol": "SX_COIN",
  "category": "suzhou_embroidery",
  "initial_supply": 1000000.00,
  "price_formula": {
    "cultural_value_weight": 0.30,
    "artistic_value_weight": 0.25,
    "craft_value_weight": 0.25,
    "market_value_weight": 0.20
  }
}
```

#### 更新稳定币价格
```http
PUT /api/v1/blockchain/stablecoin/{coinId}/price
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "new_price": 1.05,
  "price_factors": {
    "cultural_value": 9.2,
    "artistic_value": 8.8,
    "craft_value": 9.0,
    "market_value": 8.5
  },
  "adjustment_reason": "weekly_adjustment"
}
```

### 交易状态查询

#### 查询交易状态
```http
GET /api/v1/blockchain/transactions/{txHash}/status
```

**响应示例**：
```json
{
  "code": 200,
  "message": "success",
  "data": {
    "tx_hash": "0xabcdef1234567890",
    "status": "confirmed",
    "block_number": 12345678,
    "block_hash": "0xblock123456789abcdef",
    "confirmations": 15,
    "gas_used": 150000,
    "gas_price": "20000000000",
    "transaction_fee": 0.003,
    "from_address": "0x1234567890abcdef1234567890abcdef12345678",
    "to_address": "0xcontract1234567890abcdef1234567890abcdef",
    "value": "0",
    "contract_method": "mintNFT",
    "logs": [
      {
        "event": "Transfer",
        "from": "0x0000000000000000000000000000000000000000",
        "to": "0x1234567890abcdef1234567890abcdef12345678",
        "tokenId": "12345"
      }
    ],
    "created_at": "2025-09-20T10:00:00Z",
    "confirmed_at": "2025-09-20T10:02:30Z"
  }
}
```

---

## 🔌 第三方服务API

### 文件存储服务

#### IPFS上传
```http
POST /api/v1/storage/ipfs/upload
Authorization: Bearer <access_token>
Content-Type: multipart/form-data

file: <file>
pin: true
```

**响应示例**：
```json
{
  "code": 200,
  "message": "上传成功",
  "data": {
    "ipfs_hash": "QmHash123456789abcdef",
    "file_name": "asset_metadata.json",
    "file_size": 2048,
    "gateway_url": "https://ipfs.io/ipfs/QmHash123456789abcdef",
    "pinned": true,
    "upload_time": "2025-09-20T10:00:00Z"
  }
}
```

### 支付网关

#### 创建支付订单
```http
POST /api/v1/payment/orders
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "amount": 100.00,
  "currency": "CNY",
  "order_id": "order_1234567890",
  "payment_method": "alipay",
  "return_url": "https://app.hrc-heritage.com/payment/success",
  "notify_url": "https://api.hrc-heritage.com/payment/notify"
}
```

### 通知服务

#### 发送短信验证码
```http
POST /api/v1/notification/sms/verify-code
Content-Type: application/json

{
  "phone": "13800138000",
  "template": "login_verify",
  "params": {
    "code": "123456",
    "expire_time": "5分钟"
  }
}
```

#### 发送推送通知
```http
POST /api/v1/notification/push
Authorization: Bearer <access_token>
Content-Type: application/json

{
  "user_ids": ["usr_1234567890"],
  "title": "交易成功通知",
  "content": "您购买的《手工苏绣屏风》交易已完成",
  "type": "transaction_success",
  "data": {
    "order_id": "order_1234567890",
    "asset_id": "asset_1234567890"
  }
}
```

---

## 🧪 接口测试用例与Mock数据

### 测试环境配置

#### 测试服务器信息
```
测试环境：https://test-api.hrc-heritage.com
API版本：v1
测试数据库：独立的测试数据库
区块链网络：Polygon Mumbai测试网
```

#### 测试用户账号
```json
{
  "test_users": [
    {
      "user_type": "normal",
      "phone": "13800000001",
      "password": "test123456",
      "access_token": "test_token_normal_user"
    },
    {
      "user_type": "inheritor",
      "phone": "13800000002",
      "password": "test123456",
      "access_token": "test_token_inheritor",
      "kyc_status": "approved"
    },
    {
      "user_type": "investor",
      "phone": "13800000003",
      "password": "test123456",
      "access_token": "test_token_investor",
      "kyc_status": "approved"
    }
  ]
}
```

### API测试用例

#### 用户注册测试用例
```json
{
  "test_name": "用户注册成功",
  "method": "POST",
  "url": "/api/v1/auth/register",
  "headers": {
    "Content-Type": "application/json"
  },
  "body": {
    "phone": "13800138888",
    "password": "test123456",
    "verify_code": "888888",
    "user_type": "normal",
    "nickname": "测试用户"
  },
  "expected_response": {
    "code": 201,
    "message": "注册成功",
    "data": {
      "user_id": "@string",
      "access_token": "@string",
      "refresh_token": "@string",
      "expires_in": 3600
    }
  }
}
```

#### 资产列表查询测试用例
```json
{
  "test_name": "获取资产列表",
  "method": "GET",
  "url": "/api/v1/assets?page=1&size=10&category=suzhou_embroidery",
  "headers": {
    "Authorization": "Bearer test_token_normal_user"
  },
  "expected_response": {
    "code": 200,
    "message": "success",
    "data": {
      "list": "@array",
      "pagination": {
        "page": 1,
        "size": 10,
        "total": "@number",
        "total_pages": "@number"
      }
    }
  }
}
```

### Mock数据模板

#### 用户数据Mock
```json
{
  "mock_user": {
    "user_id": "usr_{{randomString(10)}}",
    "phone": "138{{randomString(8, 'number')}}",
    "nickname": "用户{{randomString(4)}}",
    "avatar_url": "https://cdn.example.com/avatar/{{randomString(10)}}.jpg",
    "user_type": "{{randomChoice(['normal', 'inheritor', 'investor'])}}",
    "kyc_status": "{{randomChoice(['none', 'pending', 'approved'])}}",
    "created_at": "{{randomDate('2025-01-01', '2025-09-20')}}",
    "updated_at": "{{currentDate()}}"
  }
}
```

#### 资产数据Mock
```json
{
  "mock_asset": {
    "id": "asset_{{randomString(10)}}",
    "name": "{{randomChoice(['手工苏绣屏风', '古琴演奏', '景德镇瓷器', '剪纸艺术'])}}",
    "category": "{{randomChoice(['suzhou_embroidery', 'guqin', 'jingdezhen_porcelain', 'paper_cutting'])}}",
    "description": "{{randomText(50, 200)}}",
    "price": "{{randomFloat(100, 50000, 2)}}",
    "currency": "{{randomChoice(['SX_COIN', 'GQ_COIN', 'JDZ_COIN'])}}",
    "status": "{{randomChoice(['draft', 'evaluating', 'trading', 'sold'])}}",
    "owner": {
      "user_id": "usr_{{randomString(10)}}",
      "nickname": "传承人{{randomString(3)}}",
      "certification": {
        "level": "{{randomChoice(['national', 'provincial', 'municipal'])}}",
        "verified": true
      }
    },
    "evaluation": {
      "score": "{{randomFloat(7.0, 10.0, 1)}}",
      "cultural_value": "{{randomFloat(7.0, 10.0, 1)}}",
      "artistic_value": "{{randomFloat(7.0, 10.0, 1)}}",
      "craft_value": "{{randomFloat(7.0, 10.0, 1)}}",
      "market_value": "{{randomFloat(7.0, 10.0, 1)}}"
    },
    "created_at": "{{randomDate('2025-01-01', '2025-09-20')}}",
    "updated_at": "{{currentDate()}}"
  }
}
```

### 错误场景测试

#### 常见错误响应Mock
```json
{
  "error_responses": {
    "401_unauthorized": {
      "code": 401,
      "message": "Unauthorized",
      "error": {
        "type": "AUTH_REQUIRED",
        "details": "Access token is required"
      }
    },
    "403_forbidden": {
      "code": 403,
      "message": "Forbidden",
      "error": {
        "type": "PERMISSION_DENIED",
        "details": "User does not have permission to access this resource"
      }
    },
    "404_not_found": {
      "code": 404,
      "message": "Not Found",
      "error": {
        "type": "RESOURCE_NOT_FOUND",
        "details": "The requested resource was not found"
      }
    },
    "422_validation_error": {
      "code": 422,
      "message": "Validation Error",
      "error": {
        "type": "VALIDATION_ERROR",
        "details": "Phone number format is invalid",
        "field": "phone"
      }
    },
    "500_server_error": {
      "code": 500,
      "message": "Internal Server Error",
      "error": {
        "type": "SERVER_ERROR",
        "details": "An unexpected error occurred"
      }
    }
  }
}
```

### 性能测试指标

#### API性能基准
```yaml
performance_benchmarks:
  response_time:
    p50: "<200ms"    # 50%请求响应时间
    p95: "<500ms"    # 95%请求响应时间
    p99: "<1000ms"   # 99%请求响应时间

  throughput:
    normal_endpoints: ">1000 RPS"     # 普通接口
    complex_queries: ">100 RPS"      # 复杂查询
    file_uploads: ">50 RPS"          # 文件上传

  availability:
    uptime: ">99.9%"                 # 系统可用性
    error_rate: "<0.1%"              # 错误率

  resource_usage:
    cpu_usage: "<70%"                # CPU使用率
    memory_usage: "<80%"             # 内存使用率
    database_connections: "<80%"      # 数据库连接池
```

---

## 📚 相关文档

- [项目总览](./PROJECT_OVERVIEW.md) - 项目愿景和战略规划
- [产品需求规格](./PRODUCT_REQUIREMENTS.md) - 详细功能需求和业务逻辑
- [技术架构设计](./TECHNICAL_ARCHITECTURE.md) - 技术实现方案和架构设计
- [开发任务计划](./DEVELOPMENT_PLAN.md) - 具体开发计划和时间安排
- [用户使用指南](./USER_GUIDE.md) - 用户操作指南和最佳实践

## 📞 联系方式

- **API技术问题**：[API技术支持团队联系方式]
- **接口集成问题**：[集成支持团队联系方式]
- **测试环境问题**：[测试支持团队联系方式]

## 📝 更新日志

| 版本 | 日期 | 更新内容 | 更新人 |
|------|------|----------|--------|
| v1.0 | 2025-09-20 | 初始版本创建，完整的API接口规范 | Claude |

---

**© 2025 HRC非遗通项目组**