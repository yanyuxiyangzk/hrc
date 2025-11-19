# Technology Steering Document

## 技术栈概览
**架构模式**: 微服务架构 + 前后端分离
**开发阶段**: 雏形已完成，UI优化和功能完善阶段
**部署模式**: 云原生 + 容器化部署

## 前端技术栈

### Web应用 (React + TypeScript)
- **框架**: React 19.1.1
- **开发语言**: TypeScript
- **构建工具**: Vite 7.1.7
- **UI库**: Chakra UI 3.27.0 + Emotion
- **动画**: Framer Motion 12.23.22
- **代码质量**: ESLint + TypeScript ESLint
- **状态管理**: 待选型 (推荐 Zustand 或 Redux Toolkit)
- **路由**: 待选型 (推荐 React Router)
- **网络请求**: 待选型 (推荐 Axios 或 Fetch)

### 移动应用 (Flutter)
- **框架**: Flutter 3.0+
- **开发语言**: Dart 3.0+
- **状态管理**: Riverpod 2.0+ + Provider
- **UI设计**: Material Design 3 + 自定义组件
- **网络请求**: Dio 5.0+ + Retrofit
- **本地存储**: SharedPreferences + Hive 3.0+
- **路由管理**: GoRouter 10.0+
- **动画**: Flutter内置动画 + Rive

## 后端技术栈
- **运行环境**: Node.js 18+ LTS
- **开发框架**: Express.js 4.18+
- **开发语言**: TypeScript 5.0+
- **API文档**: Swagger/OpenAPI 3.0
- **数据验证**: express-validator
- **认证授权**: JWT + Passport.js
- **任务队列**: Bull + Redis
- **日志系统**: Winston + Morgan

## 数据库技术栈
- **主数据库**: PostgreSQL 14+ (关系型数据库)
- **缓存系统**: Redis 7+ (内存数据库)
- **文件存储**: IPFS (分布式存储)
- **区块链存储**: Ethereum + Polygon

## 区块链技术栈
- **主链**: Ethereum (主网)
- **侧链**: Polygon (低成本交易)
- **智能合约**: Solidity
- **Web3集成**: Web3.js 或 Ethers.js
- **钱包连接**: MetaMask, WalletConnect
- **去中心化存储**: IPFS + Pinata

## 基础设施
- **容器化**: Docker + Docker Compose
- **编排**: Kubernetes
- **云服务**: AWS / 阿里云
- **CI/CD**: GitHub Actions / GitLab CI
- **监控**: Prometheus + Grafana
- **日志**: ELK Stack (Elasticsearch + Logstash + Kibana)

## 开发工具链
- **版本控制**: Git
- **代码编辑器**: VS Code
- **包管理**:
  - 前端: npm/yarn
  - Flutter: pub
  - 后端: npm
- **API测试**: Postman / Insomnia
- **数据库管理**: pgAdmin (PostgreSQL)

## 代码质量控制
- **TypeScript**: 严格类型检查
- **ESLint**: 代码规范检查
- **Prettier**: 代码格式化
- **Husky**: Git hooks
- **测试框架**:
  - 前端: Jest + React Testing Library
  - Flutter: flutter_test
  - 后端: Jest + Supertest

## 安全技术
- **认证**: JWT Token + 双因子认证
- **授权**: RBAC (基于角色的访问控制)
- **数据加密**: AES-256 + RSA
- **传输安全**: HTTPS + TLS 1.3
- **API安全**:
  - 请求限流 (Rate Limiting)
  - CORS 配置
  - SQL注入防护
  - XSS防护

## 性能优化
- **前端优化**:
  - 代码分割 (Code Splitting)
  - 懒加载 (Lazy Loading)
  - CDN 静态资源
  - 图片优化
- **后端优化**:
  - Redis 缓存策略
  - 数据库索引优化
  - API 响应压缩
  - 负载均衡

## 技术债务与改进计划
- **当前问题**: UI设计需要优化
- **功能完善**: 详细功能开发和细节优化
- **性能提升**: 加载速度和响应时间优化
- **安全加固**: 安全测试和漏洞修复
- **代码重构**: 模块化和可维护性提升

## 技术选型原则
- **稳定性优先**: 选择成熟稳定的技术栈
- **生态完善**: 有完善的社区和文档支持
- **团队熟悉度**: 考虑团队技术背景
- **长期维护**: 技术生命周期和演进路径
- **性能要求**: 满足业务性能需求

## 版本控制策略
- **Git Flow**: 基于功能分支的开发流程
- **代码审查**: Pull Request + Code Review
- **版本标签**: 语义化版本控制 (Semantic Versioning)
- **发布策略**: 灰度发布 + 蓝绿部署