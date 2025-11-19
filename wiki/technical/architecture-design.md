# 技术架构设计 (重新设计版)

## 🏗️ 架构设计原则

基于MVP策略，重新设计技术架构，遵循以下原则：
- **渐进增强**: 从简单到复杂，逐步添加功能
- **技术可行**: 使用成熟稳定的技术栈
- **成本可控**: 初期控制基础设施成本
- **扩展性强**: 为后续区块链功能预留扩展空间

## 🎯 MVP 1.0 技术架构

### 整体架构图
```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   用户端应用     │    │   管理后台      │    │   移动端应用     │
│   (React Web)   │    │   (React Admin) │    │   (Flutter)     │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
┌─────────────────────────────────────────────────────────────────┐
│                        API 网关层                               │
│                     (Node.js + Express)                        │
└─────────────────────────────────────────────────────────────────┘
         │                       │                       │
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   用户服务      │    │   作品服务      │    │   交易服务      │
│   (Auth & User) │    │   (Product)     │    │   (Order)       │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
┌─────────────────────────────────────────────────────────────────┐
│                       数据持久层                                │
│                 PostgreSQL + Redis + OSS                       │
└─────────────────────────────────────────────────────────────────┘
```

## 💻 前端技术栈

### Web应用 (主要平台)
```yaml
framework: React 19.1.1
language: TypeScript 5.0+
build_tool: Vite 7.1.7
ui_library: Chakra UI 3.27.0
state_management: Zustand (轻量级状态管理)
routing: React Router v6
http_client: Axios
form_handling: React Hook Form
validation: Zod
styling: Emotion + Chakra UI
animation: Framer Motion 12.23.22
```

### 管理后台
```yaml
framework: React + Ant Design
features:
  - 用户管理
  - 作品审核
  - 订单管理
  - 数据统计
  - 系统配置
```

### 移动端 (后续开发)
```yaml
framework: Flutter 3.0+
language: Dart 3.0+
state_management: Riverpod
ui_components: Material 3 + 自定义组件
```

## ⚙️ 后端技术栈

### 核心框架
```yaml
runtime: Node.js 18+ LTS
framework: Express.js 4.18+
language: TypeScript 5.0+
api_docs: Swagger/OpenAPI 3.0
validation: express-validator
auth: JWT + bcrypt
middleware: cors, helmet, morgan
testing: Jest + Supertest
```

### 微服务架构 (简化版)
```yaml
api_gateway:
  port: 3000
  responsibilities:
    - 请求路由
    - 统一认证
    - 限流控制
    - 日志记录

user_service:
  port: 3001
  responsibilities:
    - 用户注册登录
    - 身份认证
    - 个人信息管理
    - 权限控制

product_service:
  port: 3002
  responsibilities:
    - 作品CRUD
    - 分类管理
    - 搜索功能
    - 图片处理

order_service:
  port: 3003
  responsibilities:
    - 订单管理
    - 支付集成
    - 物流跟踪
    - 售后服务
```

## 🗄️ 数据库设计

### PostgreSQL 主数据库
```sql
-- 核心表结构
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash TEXT NOT NULL,
    user_type ENUM('consumer', 'craftsman', 'admin') DEFAULT 'consumer',
    status ENUM('active', 'inactive', 'pending') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE craftsman_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id),
    real_name VARCHAR(100) NOT NULL,
    craft_type VARCHAR(50) NOT NULL,
    region VARCHAR(100),
    description TEXT,
    certificates JSONB,
    verification_status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    craftsman_id UUID REFERENCES users(id),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    craft_type VARCHAR(50),
    region VARCHAR(100),
    price DECIMAL(10,2) NOT NULL,
    images JSONB,
    status ENUM('draft', 'published', 'sold', 'removed') DEFAULT 'draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    buyer_id UUID REFERENCES users(id),
    seller_id UUID REFERENCES users(id),
    product_id UUID REFERENCES products(id),
    quantity INTEGER DEFAULT 1,
    total_amount DECIMAL(10,2) NOT NULL,
    status ENUM('pending', 'paid', 'shipped', 'completed', 'cancelled'),
    payment_method VARCHAR(50),
    payment_status ENUM('pending', 'success', 'failed'),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Redis 缓存策略
```yaml
session_cache:
  pattern: "session:{user_id}"
  ttl: 86400 # 24 hours

product_cache:
  pattern: "product:{product_id}"
  ttl: 3600 # 1 hour

search_cache:
  pattern: "search:{query_hash}"
  ttl: 1800 # 30 minutes

rate_limit:
  pattern: "rate_limit:{ip}:{endpoint}"
  ttl: 60 # 1 minute
```

## 🔐 安全设计

### 认证授权
```yaml
authentication:
  method: JWT
  access_token_ttl: 15_minutes
  refresh_token_ttl: 7_days
  encryption: HS256

authorization:
  method: RBAC
  roles: [consumer, craftsman, admin]
  permissions: [read, write, delete, approve]

password_security:
  hashing: bcrypt
  salt_rounds: 12
  min_length: 8
  complexity: true
```

### API安全
```yaml
rate_limiting:
  general: 100/minute
  auth: 5/minute
  upload: 10/minute

cors:
  origins: [localhost:5173, production_domain]
  methods: [GET, POST, PUT, DELETE]
  credentials: true

security_headers:
  helmet: true
  csp: enabled
  hsts: enabled
```

## 📱 API设计规范

### RESTful API 设计
```yaml
base_url: /api/v1

authentication:
  POST /auth/register
  POST /auth/login
  POST /auth/refresh
  POST /auth/logout

users:
  GET /users/profile
  PUT /users/profile
  POST /users/upload-avatar

craftsmen:
  POST /craftsmen/apply
  GET /craftsmen/{id}
  PUT /craftsmen/profile

products:
  GET /products
  POST /products
  GET /products/{id}
  PUT /products/{id}
  DELETE /products/{id}
  POST /products/{id}/upload-images

orders:
  GET /orders
  POST /orders
  GET /orders/{id}
  PUT /orders/{id}/status
```

### 响应格式标准
```typescript
interface ApiResponse<T> {
  success: boolean;
  message: string;
  data?: T;
  error?: {
    code: string;
    details?: any;
  };
  pagination?: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
  };
}
```

## 🚀 部署架构

### 开发环境
```yaml
database: PostgreSQL (Docker)
cache: Redis (Docker)
storage: 本地文件系统
domain: localhost:5173
ssl: false
```

### 生产环境
```yaml
database: 阿里云RDS PostgreSQL
cache: 阿里云Redis
storage: 阿里云OSS
cdn: 阿里云CDN
domain: hrc-heritage.com
ssl: true
load_balancer: 阿里云SLB
```

### 容器化配置
```dockerfile
# Dockerfile for API
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 3000
CMD ["npm", "start"]
```

```yaml
# docker-compose.yml
version: '3.8'
services:
  api:
    build: .
    ports:
      - "3000:3000"
    environment:
      - NODE_ENV=production
      - DATABASE_URL=${DATABASE_URL}
    depends_on:
      - postgres
      - redis

  postgres:
    image: postgres:14
    environment:
      POSTGRES_DB: hrc_heritage
      POSTGRES_USER: ${DB_USER}
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data

  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data
```

## 📊 监控与日志

### 日志系统
```yaml
application_logs:
  level: info
  format: JSON
  rotation: daily
  retention: 30_days

access_logs:
  format: combined
  include_response_time: true

error_tracking:
  service: Sentry
  capture_rate: 100%
```

### 性能监控
```yaml
metrics:
  - response_time
  - error_rate
  - database_performance
  - cache_hit_rate

alerting:
  response_time: > 2s
  error_rate: > 5%
  database_connections: > 80%
```

## 🔄 MVP 2.0 技术扩展

### 区块链集成准备
```yaml
blockchain_layer:
  testnet: Polygon Mumbai
  mainnet: Polygon
  wallet: MetaMask integration
  contracts: ERC-721 for NFTs

infrastructure_additions:
  ipfs: Pinata service
  web3_provider: Infura/Alchemy
  smart_contracts: Hardhat framework
```

### 技术债务管理
- 每月代码审查
- 重构计划制定
- 测试覆盖率 > 80%
- 性能基准测试

这个技术方案是否符合您的预期？我接下来将创建用户旅程图和具体的实现计划。