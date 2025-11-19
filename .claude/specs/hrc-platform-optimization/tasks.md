# Tasks Document - HRC Platform Optimization

> **文档版本**: v1.0
> **创建日期**: 2025-10-01
> **基于设计**: design.md v1.0
> **开发周期**: 12周 (3个Phase)
> **维护者**: HRC项目管理团队

## 📋 Document Overview

本任务文档基于design.md的系统架构设计,将开发工作拆分为可执行、可追踪的原子任务。任务遵循以下原则:

- **原子性**: 每个任务独立完成,可在1-3天内完工
- **可测试**: 每个任务包含明确的验收标准
- **依赖清晰**: 标注任务间的依赖关系
- **优先级明确**: P0(关键) > P1(重要) > P2(一般)
- **可并行**: 尽量减少阻塞,提高并行开发效率

---

## 🎯 Task Breakdown Structure

### Phase 1: 核心基础功能 (Week 1-6)

#### Sprint 1: 项目基础设施和认证系统 (Week 1-2)

##### TASK-1.1: 项目初始化和环境配置
**优先级**: P0
**预估工时**: 1天
**负责人**: DevOps/Backend
**依赖**: 无

**子任务**:
1. 创建Git仓库分支策略(main, develop, feature/*)
2. 配置开发环境(.env.development)和生产环境(.env.production)
3. 配置Supabase MCP连接(PostgreSQL已通过MCP提供)
4. 配置Redis MCP连接(Redis已通过MCP提供)
5. 申请百度AI开放平台账号,获取API Key和Secret Key
6. 创建百度BOS Bucket: hrc-heritage-assets

**验收标准**:
- [ ] Git仓库分支策略文档完成
- [ ] 环境变量文件配置完成(.env.development, .env.production)
- [ ] Supabase MCP连接配置完成,可通过mcp__Postgrest__*工具访问数据库
- [ ] Redis MCP连接配置完成,可正常使用缓存服务
- [ ] 百度API Key和Secret Key获取并配置
- [ ] 百度BOS Bucket创建成功,ACL设置为public-read

**参考文档**:
- design.md: Deployment Architecture
- wiki/technical/database-schema.md

---

##### TASK-1.2: 数据库Schema初始化(通过Supabase MCP)
**优先级**: P0
**预估工时**: 1.5天
**负责人**: Backend
**依赖**: TASK-1.1

**子任务**:
1. 使用mcp__Postgrest__postgrestRequest创建6大数据域表结构:
   - 用户域: users, wallet_addresses
   - 资产域: heritage_nfts, nft_metadata
   - 交易域: nft_transfers
   - 稳定币域: coin_types, coin_balances, coin_transactions
   - 基金域: fund_projects, fund_disbursements, fund_pool_stats
   - 区块链同步域: blockchain_sync_status, blockchain_events
2. 通过Supabase创建索引(按database-schema.md定义)
3. 通过Supabase创建触发器(update_updated_at_column, update_nft_owner_on_transfer等)
4. 通过Supabase创建视图(user_asset_overview, nft_transaction_history, fund_pool_realtime_stats)
5. 使用mcp__Postgrest__postgrestRequest插入初始数据(coin_types表:苏绣币SXC、古琴币GQC、景泰蓝币JTC)

**验收标准**:
- [ ] 所有表结构通过Supabase MCP创建完成,无错误
- [ ] 使用mcp__Postgrest__postgrestRequest验证表结构正确
- [ ] 索引创建完成,通过EXPLAIN ANALYZE验证查询性能
- [ ] 触发器工作正常,测试update_updated_at自动更新
- [ ] 视图可通过mcp__Postgrest__postgrestRequest正常查询
- [ ] coin_types表包含3种初始稳定币(通过MCP查询验证)

**参考文档**:
- wiki/technical/database-schema.md

---

##### TASK-1.3: Backend项目初始化(Node.js/Express)
**优先级**: P0
**预估工时**: 1天
**负责人**: Backend
**依赖**: TASK-1.1

**子任务**:
1. 初始化Node.js项目(package.json)
2. 安装核心依赖:
   - express@^4.18.0
   - @supabase/supabase-js@^2.38.0 (Supabase客户端,替代pg直连)
   - jsonwebtoken@^9.0.0
   - bcrypt@^5.1.0
   - dotenv@^16.3.0
   - cors@^2.8.5
   - compression@^1.7.4
   注: Redis已通过MCP提供,无需安装redis客户端依赖
3. 创建项目目录结构:
   ```
   backend/
   ├── src/
   │   ├── config/        # 配置文件(含Supabase配置)
   │   ├── middleware/    # 中间件
   │   ├── routes/        # 路由
   │   ├── controllers/   # 控制器
   │   ├── services/      # 业务逻辑
   │   ├── models/        # 数据模型
   │   └── utils/         # 工具函数
   ├── scripts/           # 脚本
   └── tests/             # 测试
   ```
4. 配置Express app (CORS, compression, JSON解析)
5. 配置Supabase客户端连接(使用环境变量配置URL和Key)
6. 配置Redis MCP连接(通过MCP工具访问)

**验收标准**:
- [ ] npm install成功,无依赖错误
- [ ] 目录结构创建完成
- [ ] Express服务器启动成功(端口3000)
- [ ] Supabase客户端连接正常,执行简单查询测试
- [ ] Redis MCP连接正常,可执行缓存操作

**参考文档**:
- design.md: Backend API Design

---

##### TASK-1.4: JWT认证中间件实现
**优先级**: P0
**预估工时**: 1天
**负责人**: Backend
**依赖**: TASK-1.3

**子任务**:
1. 创建JWT工具函数:
   - generateToken(user): 生成JWT token
   - generateRefreshToken(user): 生成refresh token
   - verifyToken(token): 验证token
2. 创建authMiddleware中间件:
   - 从Authorization header提取token
   - 验证token有效性
   - 将用户信息附加到req.user
   - 处理token过期/无效情况
3. 创建roleMiddleware(role)中间件:
   - 检查用户角色权限
   - 返回403 Forbidden如果权限不足
4. 编写单元测试

**验收标准**:
- [ ] generateToken生成有效JWT token,payload包含user_id, username, role
- [ ] authMiddleware正确验证有效token,req.user正确设置
- [ ] authMiddleware拒绝无效/过期token,返回401
- [ ] roleMiddleware正确检查权限,user/artisan/reviewer/admin角色测试通过
- [ ] 单元测试覆盖率≥80%

**参考文档**:
- design.md: Security Design - JWT Token机制

---

##### TASK-1.5: Authentication API实现
**优先级**: P0
**预估工时**: 2天
**负责人**: Backend
**依赖**: TASK-1.2, TASK-1.4

**子任务**:
1. 创建AuthController:
   - register(req, res): 用户注册
   - login(req, res): 用户登录
   - logout(req, res): 用户登出
   - refreshToken(req, res): 刷新token
   - getCurrentUser(req, res): 获取当前用户信息
2. 创建路由(/api/auth/*)
3. 实现注册逻辑:
   - 验证输入(用户名、邮箱、密码)
   - 检查用户名/邮箱唯一性
   - bcrypt加密密码
   - 插入users表
   - 生成JWT token
4. 实现登录逻辑:
   - 验证用户名/密码
   - bcrypt比对密码
   - 生成JWT token和refresh token
   - 更新last_login_at
5. 编写集成测试

**验收标准**:
- [ ] POST /api/auth/register 成功注册用户,返回token
- [ ] POST /api/auth/register 重复用户名返回409 Conflict
- [ ] POST /api/auth/login 正确凭据返回token和用户信息
- [ ] POST /api/auth/login 错误密码返回401
- [ ] GET /api/auth/me 返回当前用户信息(需要token)
- [ ] 集成测试覆盖率≥80%

**参考文档**:
- design.md: Backend API Design - Authentication API

---

##### TASK-1.6: Flutter项目初始化
**优先级**: P0
**预估工时**: 1天
**负责人**: Frontend
**依赖**: 无

**子任务**:
1. 创建Flutter项目: `flutter create hrcapp`
2. 更新pubspec.yaml依赖:
   ```yaml
   dependencies:
     flutter:
       sdk: flutter
     # 状态管理
     provider: ^6.1.2

     # 网络请求
     dio: ^5.0.0
     retrofit: ^4.0.0
     json_annotation: ^4.8.0

     # 本地存储
     hive: ^3.0.0
     hive_flutter: ^1.1.0
     flutter_secure_storage: ^9.0.0

     # 路由
     go_router: ^10.0.0

     # UI
     flutter_svg: ^2.0.10
     cached_network_image: ^3.3.1
     image_picker: ^1.0.7
     shimmer: ^3.0.0
     pull_to_refresh: ^2.0.0
     fl_chart: ^0.68.0

     # 工具
     crypto: ^3.0.3

   dev_dependencies:
     build_runner: ^2.4.0
     freezed: ^2.4.0
     json_serializable: ^6.7.0
     retrofit_generator: ^4.0.0
   ```
3. 创建目录结构(按design.md定义)
4. 配置flutter_lints
5. 配置app图标和启动页

**验收标准**:
- [ ] flutter pub get成功,无依赖冲突
- [ ] 目录结构创建完成(core/, features/)
- [ ] flutter run成功启动应用
- [ ] flutter analyze无警告

**参考文档**:
- design.md: Flutter App Architecture
- requirements.md: Dependencies

---

##### TASK-1.7: Flutter核心配置和主题
**优先级**: P0
**预估工时**: 1天
**负责人**: Frontend
**依赖**: TASK-1.6

**子任务**:
1. 创建lib/core/config/app_config.dart:
   - 环境配置(development/staging/production)
   - API端点配置
   - 百度API Key配置
2. 创建lib/core/theme/app_theme.dart:
   - Material Design 3亮色主题
   - Material Design 3暗色主题
   - 文本样式(TextTheme)
   - 组件主题(AppBar, Card, Button, Input)
3. 创建lib/core/theme/colors.dart:
   - 主色调定义
   - 语义颜色(success, error, warning, info)
4. 创建lib/main.dart:
   - MultiProvider配置(暂时空)
   - MaterialApp配置
   - 主题切换支持

**验收标准**:
- [ ] AppConfig正确返回不同环境的API端点
- [ ] 亮色主题和暗色主题切换正常
- [ ] 所有Material Design 3组件样式一致
- [ ] 应用启动无错误

**参考文档**:
- design.md: UI/UX Design Patterns - Material Design 3

---

##### TASK-1.8: Dio网络客户端配置
**优先级**: P0
**预估工时**: 1天
**负责人**: Frontend
**依赖**: TASK-1.7

**子任务**:
1. 创建lib/core/network/dio_client.dart:
   - 配置Dio实例(baseUrl, timeout, headers)
   - 添加JWT token拦截器
   - 添加日志拦截器(debug模式)
   - 添加错误处理拦截器
2. 创建lib/core/network/network_info.dart:
   - 检查网络连接状态
   - 使用connectivity_plus包
3. 创建lib/core/error/exceptions.dart:
   - ServerException
   - CacheException
   - NetworkException
4. 创建lib/core/error/failures.dart:
   - Failure抽象类
   - ServerFailure, CacheFailure, NetworkFailure

**验收标准**:
- [ ] Dio实例正确配置,baseUrl指向后端API
- [ ] Token拦截器自动添加Authorization header
- [ ] 网络请求日志在debug模式正常输出
- [ ] 401错误自动触发token刷新流程
- [ ] NetworkInfo正确检测网络连接状态

**参考文档**:
- design.md: Flutter App Architecture - Data Layer

---

##### TASK-1.9: Authentication Feature (Frontend)
**优先级**: P0
**预估工时**: 3天
**负责人**: Frontend
**依赖**: TASK-1.5, TASK-1.8

**子任务**:
1. 创建Data Layer:
   - models/user_model.dart (Freezed)
   - datasources/auth_remote_data_source.dart (Retrofit)
   - datasources/auth_local_data_source.dart (Hive)
   - repositories/auth_repository_impl.dart
2. 创建Domain Layer:
   - entities/user.dart
   - repositories/auth_repository.dart (接口)
   - usecases/login_usecase.dart
   - usecases/register_usecase.dart
   - usecases/logout_usecase.dart
3. 创建Presentation Layer:
   - providers/auth_provider.dart (ChangeNotifier)
   - screens/login_screen.dart
   - screens/register_screen.dart
   - widgets/login_form.dart
   - widgets/password_field.dart
4. 集成Provider到main.dart

**验收标准**:
- [ ] 用户可以成功注册,token保存到本地
- [ ] 用户可以成功登录,跳转到首页
- [ ] 登录token自动附加到后续API请求
- [ ] 登出清除本地token和缓存
- [ ] 表单验证正常(用户名、邮箱、密码格式)
- [ ] 错误信息正确显示(网络错误、服务器错误、验证错误)

**参考文档**:
- design.md: Flutter App Architecture - auth feature
- design.md: Backend API Design - Authentication API

---

#### Sprint 2: 百度超级链集成和资产数字化 (Week 3-4)

##### TASK-2.1: 百度超级链服务封装(Backend)
**优先级**: P0
**预估工时**: 2天
**负责人**: Backend
**依赖**: TASK-1.3

**子任务**:
1. 创建services/baidu_xuper_service.js:
   - getAccessToken(): 获取百度API access token
   - 实现token缓存(Redis)避免频繁请求
   - mintNFT(params): 调用百度NFT铸造API
   - transferNFT(params): 调用百度NFT转移API
   - getNFTDetail(nftId): 查询NFT详情
   - getUserNFTs(address): 查询用户持有的NFT列表
2. 创建services/baidu_bos_service.js:
   - uploadFile(file): 上传文件到百度BOS
   - generateSignature(): 生成BOS签名
   - setPublicRead(fileName): 设置文件公开可读
3. 创建services/baidu_ai_service.js:
   - evaluateCulturalValue(assetInfo): 调用百度AI评估文化价值
4. 错误处理和重试机制
5. 编写单元测试

**验收标准**:
- [ ] getAccessToken成功获取token并缓存到Redis
- [ ] mintNFT成功调用百度API铸造NFT,返回xuper_nft_id
- [ ] transferNFT成功转移NFT所有权
- [ ] getNFTDetail返回完整NFT信息
- [ ] uploadFile成功上传文件到BOS,返回公开URL
- [ ] evaluateCulturalValue返回文化价值评分
- [ ] 单元测试覆盖率≥80%

**参考文档**:
- wiki/technical/blockchain-integration.md
- design.md: Blockchain Integration Design

---

##### TASK-2.2: 百度超级链服务封装(Flutter)
**优先级**: P0
**预估工时**: 2天
**负责人**: Frontend
**依赖**: TASK-1.8

**子任务**:
1. 创建lib/core/blockchain/xuper_chain_service.dart:
   - _getAccessToken(): 获取并缓存access token
   - mintNFT(params): 调用百度NFT API
   - transferNFT(params): 转移NFT
   - getNFTDetail(nftId): 查询NFT详情
   - getUserNFTs(address): 查询用户NFT列表
2. 创建lib/core/storage/baidu_bos_service.dart:
   - uploadFile(File file): 上传文件到BOS
   - _generateSignature(): 生成签名
3. 创建lib/core/blockchain/xuper_crypto.dart:
   - generatePrivateKey(): 生成私钥
   - getPublicKey(privateKey): 从私钥派生公钥
   - getAddress(publicKey): 从公钥生成地址
   - signTransaction(tx, privateKey): 签名交易
4. 创建异常类XuperChainException, BOSException
5. 编写单元测试(Mock Dio响应)

**验收标准**:
- [ ] XuperChainService成功调用百度NFT API(使用Mock)
- [ ] BaiduBOSService成功上传文件(集成测试)
- [ ] XuperCrypto生成有效私钥和地址
- [ ] 异常处理正确,错误信息清晰
- [ ] 单元测试覆盖率≥80%

**参考文档**:
- wiki/technical/blockchain-integration.md
- design.md: Blockchain Integration Design

---

##### TASK-2.3: Asset API实现(Backend)
**优先级**: P0
**预估工时**: 3天
**负责人**: Backend
**依赖**: TASK-2.1

**子任务**:
1. 创建AssetController:
   - uploadImage(req, res): 上传资产图片
   - evaluateCulturalValue(req, res): 评估文化价值
   - mintNFT(req, res): 铸造NFT
   - getMyAssets(req, res): 获取我的资产
   - getAssetDetail(req, res): 获取资产详情
2. 创建routes/assets.js
3. 实现uploadImage逻辑:
   - 使用multer中间件处理文件上传
   - 调用BaiduBOSService上传到BOS
   - 返回图片URL
4. 实现evaluateCulturalValue逻辑:
   - 调用BaiduAIService评估
   - 计算各维度评分(历史30%、艺术25%、工艺25%、市场20%)
   - 返回总分和分项评分
5. 实现mintNFT逻辑:
   - 调用BaiduXuperService铸造NFT
   - 插入heritage_nfts表
   - 插入nft_metadata表
   - 创建稳定币铸造交易(coin_transactions)
   - 更新coin_balances
   - 返回NFT详情和铸造的稳定币数量
6. 编写集成测试

**验收标准**:
- [ ] POST /api/assets/upload-image 成功上传图片,返回BOS URL
- [ ] POST /api/assets/evaluate 返回文化价值评分(0-10000)
- [ ] POST /api/assets/mint-nft 成功铸造NFT,数据库记录正确
- [ ] NFT铸造后自动铸造稳定币,coin_balances更新
- [ ] GET /api/assets/my-assets 返回当前用户的所有NFT
- [ ] GET /api/assets/:nftId 返回NFT详情,包括元数据
- [ ] 集成测试覆盖率≥80%

**参考文档**:
- design.md: Backend API Design - Asset API
- wiki/technical/database-schema.md

---

##### TASK-2.4: Asset Digitization Feature (Frontend)
**优先级**: P0
**预估工时**: 4天
**负责人**: Frontend
**依赖**: TASK-2.2, TASK-2.3

**子任务**:
1. 创建Data Layer:
   - models/heritage_asset_model.dart
   - models/nft_model.dart
   - datasources/asset_remote_data_source.dart
   - datasources/baidu_nft_data_source.dart
   - datasources/baidu_bos_data_source.dart
   - datasources/baidu_ai_data_source.dart
   - repositories/asset_repository_impl.dart
2. 创建Domain Layer:
   - entities/heritage_asset.dart
   - entities/nft.dart
   - repositories/asset_repository.dart
   - usecases/upload_asset_image_usecase.dart
   - usecases/evaluate_cultural_value_usecase.dart
   - usecases/mint_nft_usecase.dart
   - usecases/get_user_assets_usecase.dart
3. 创建Presentation Layer:
   - providers/asset_digitization_provider.dart
   - screens/asset_upload_screen.dart
   - screens/asset_detail_screen.dart
   - screens/cultural_value_result_screen.dart
   - widgets/image_picker_widget.dart
   - widgets/asset_form.dart
   - widgets/cultural_value_chart.dart (fl_chart)
4. 集成Provider到main.dart

**验收标准**:
- [ ] 用户可以选择图片并上传(image_picker)
- [ ] 上传进度显示正常
- [ ] 填写资产信息表单(名称、描述、品类、材质、工艺等)
- [ ] 提交后显示AI评估结果,包含4个维度评分
- [ ] 文化价值评分显示为雷达图(fl_chart)
- [ ] 确认铸造NFT后,成功铸造并显示xuper_nft_id
- [ ] 铸造的稳定币数量正确显示
- [ ] 我的资产页面显示所有已铸造的NFT

**参考文档**:
- design.md: Flutter App Architecture - asset_digitization feature
- design.md: Backend API Design - Asset API

---

#### Sprint 3: 钱包管理和稳定币功能 (Week 5-6)

##### TASK-3.1: Wallet API实现(Backend)
**优先级**: P0
**预估工时**: 3天
**负责人**: Backend
**依赖**: TASK-2.1

**子任务**:
1. 创建WalletController:
   - createWallet(req, res): 创建钱包
   - getBalances(req, res): 查询余额
   - transferCoins(req, res): 转账
   - exchangeCoins(req, res): 稳定币兑换
   - getTransactionHistory(req, res): 交易历史
2. 创建routes/wallet.js
3. 实现createWallet逻辑:
   - 生成百度超级链地址(调用XuperService)
   - 插入wallet_addresses表
   - 初始化coin_balances(所有币种余额为0)
4. 实现getBalances逻辑:
   - 从数据库查询coin_balances
   - 从百度超级链查询链上余额
   - 对比验证一致性
   - 返回所有币种余额
5. 实现transferCoins逻辑:
   - 验证余额充足
   - 创建coin_transactions记录(status=pending)
   - 调用XuperService广播交易
   - 更新coin_balances(触发器自动处理)
   - 返回交易ID和tx_hash
6. 实现exchangeCoins逻辑:
   - 查询coin_types锚定价格
   - 计算兑换比率和手续费(0.3%)
   - 创建两条coin_transactions记录(源币减少+目标币增加)
   - 调用AMM流动性池合约(如果有)
   - 返回兑换结果
7. 编写集成测试

**验收标准**:
- [ ] POST /api/wallet/create 成功创建钱包,返回XC开头的地址
- [ ] GET /api/wallet/balances 返回所有币种余额,包含USD估值
- [ ] POST /api/wallet/transfer 成功转账,数据库记录正确
- [ ] 转账手续费正确计算(<¥0.01)
- [ ] POST /api/wallet/exchange 成功兑换稳定币,比率正确
- [ ] 兑换手续费0.3%正确扣除,20%注入基金池
- [ ] GET /api/wallet/transactions 返回完整交易历史
- [ ] 集成测试覆盖率≥80%

**参考文档**:
- design.md: Backend API Design - Wallet API
- wiki/business/tokenomics.md

---

##### TASK-3.2: Wallet Feature (Frontend)
**优先级**: P0
**预估工时**: 4天
**负责人**: Frontend
**依赖**: TASK-2.2, TASK-3.1

**子任务**:
1. 创建Data Layer:
   - models/wallet_model.dart
   - models/coin_balance_model.dart
   - models/transaction_model.dart
   - datasources/wallet_remote_data_source.dart
   - datasources/xuper_chain_data_source.dart
   - datasources/wallet_local_data_source.dart (flutter_secure_storage)
   - repositories/wallet_repository_impl.dart
2. 创建Domain Layer:
   - entities/wallet.dart
   - entities/coin_balance.dart
   - entities/transaction.dart
   - repositories/wallet_repository.dart
   - usecases/create_wallet_usecase.dart
   - usecases/get_balances_usecase.dart
   - usecases/transfer_coins_usecase.dart
   - usecases/exchange_coins_usecase.dart
   - usecases/get_transaction_history_usecase.dart
3. 创建Presentation Layer:
   - providers/wallet_provider.dart
   - screens/wallet_home_screen.dart
   - screens/transfer_screen.dart
   - screens/exchange_screen.dart
   - screens/transaction_history_screen.dart
   - widgets/balance_card.dart
   - widgets/coin_list_item.dart
   - widgets/transaction_list_item.dart
4. 实现私钥安全存储(flutter_secure_storage + AES加密)
5. 集成Provider到main.dart

**验收标准**:
- [ ] 首次使用创建钱包,生成私钥并加密存储
- [ ] 私钥需要用户密码才能解密使用
- [ ] 钱包首页显示所有稳定币余额和总资产USD估值
- [ ] 余额卡片使用渐变色,设计美观
- [ ] 转账页面输入验证正常(地址、金额)
- [ ] 转账确认显示手续费预估
- [ ] 转账成功后余额实时更新
- [ ] 兑换页面实时计算兑换比率
- [ ] 兑换成功后两种币余额更新
- [ ] 交易历史显示完整记录,支持筛选(mint/transfer/exchange)

**参考文档**:
- design.md: Flutter App Architecture - wallet feature
- design.md: Backend API Design - Wallet API

---

##### TASK-3.3: 链上链下数据同步服务
**优先级**: P1
**预估工时**: 3天
**负责人**: Backend
**依赖**: TASK-2.1, TASK-3.1

**子任务**:
1. 创建services/blockchain_sync_service.js:
   - start(): 启动同步服务
   - syncNewBlocks(): 同步新区块
   - syncBlock(height): 同步单个区块
   - processTransaction(tx): 处理交易
   - handleNFTMint(tx): 处理NFT铸造事件
   - handleNFTTransfer(tx): 处理NFT转移事件
   - handleCoinTransaction(tx): 处理稳定币交易
   - updateSyncStatus(height): 更新同步状态
2. 实现每5秒轮询最新区块
3. 实现事件解析和数据库更新
4. 实现数据一致性验证
5. 添加错误恢复机制
6. 编写单元测试

**验收标准**:
- [ ] 同步服务成功启动,每5秒轮询一次
- [ ] blockchain_sync_status表正确更新
- [ ] NFT转移事件触发heritage_nfts表owner更新
- [ ] blockchain_events表记录所有事件
- [ ] 链上链下数据一致性验证通过
- [ ] 同步中断后能自动恢复
- [ ] 单元测试覆盖率≥80%

**参考文档**:
- design.md: Data Synchronization Design
- wiki/technical/blockchain-integration.md

---

### Phase 2: 交易和市场功能 (Week 7-9)

#### Sprint 4: NFT交易市场 (Week 7-8)

##### TASK-4.1: Marketplace API实现(Backend)
**优先级**: P0
**预估工时**: 3天
**负责人**: Backend
**依赖**: TASK-3.1

**子任务**:
1. 创建MarketplaceController:
   - getListings(req, res): 获取NFT列表
   - getListingDetail(req, res): 获取NFT详情
   - listNFT(req, res): 上架NFT
   - buyNFT(req, res): 购买NFT
   - searchNFTs(req, res): 搜索NFT
2. 创建routes/marketplace.js
3. 实现getListings逻辑:
   - 支持分页(page, page_size)
   - 支持筛选(category, min_price, max_price, min_cultural_value)
   - 支持排序(price_asc, price_desc, cultural_value_desc, minted_at_desc)
   - 使用索引优化查询性能
   - 返回NFT列表和分页信息
4. 实现listNFT逻辑:
   - 验证NFT所有权
   - 更新heritage_nfts表(is_listed=true, current_price)
   - 返回上架成功信息
5. 实现buyNFT逻辑(事务处理):
   - 验证买家余额充足
   - 锁定买家稳定币
   - 调用XuperService转移NFT
   - 创建nft_transfers记录
   - 计算版税(5%)和平台手续费(20%)
   - 更新各方coin_balances
   - 注入20%手续费到传承基金(触发器自动)
   - 更新NFT所有权和状态(is_listed=false)
   - 发送通知
6. 实现searchNFTs逻辑:
   - 全文搜索(name, description)
   - 支持多维度筛选
   - 使用PostgreSQL GIN索引优化
7. 编写集成测试

**验收标准**:
- [ ] GET /api/marketplace/listings 返回NFT列表,分页正常
- [ ] 筛选和排序功能正常
- [ ] 查询性能<2秒(使用EXPLAIN ANALYZE验证)
- [ ] POST /api/marketplace/list 成功上架NFT
- [ ] POST /api/marketplace/buy 成功购买NFT,所有权转移
- [ ] 版税5%正确支付给原创者
- [ ] 平台手续费20%正确扣除
- [ ] 传承基金自动注入20%手续费
- [ ] GET /api/marketplace/search 搜索结果准确
- [ ] 集成测试覆盖率≥80%

**参考文档**:
- design.md: Backend API Design - Marketplace API
- requirements.md: Requirement 4 - NFT交易市场

---

##### TASK-4.2: Marketplace Feature (Frontend)
**优先级**: P0
**预估工时**: 4天
**负责人**: Frontend
**依赖**: TASK-4.1

**子任务**:
1. 创建Data Layer:
   - models/nft_listing_model.dart
   - models/trade_model.dart
   - datasources/marketplace_remote_data_source.dart
   - repositories/marketplace_repository_impl.dart
2. 创建Domain Layer:
   - entities/nft_listing.dart
   - entities/trade.dart
   - repositories/marketplace_repository.dart
   - usecases/get_nft_listings_usecase.dart
   - usecases/search_nfts_usecase.dart
   - usecases/buy_nft_usecase.dart
   - usecases/list_nft_for_sale_usecase.dart
3. 创建Presentation Layer:
   - providers/marketplace_provider.dart
   - screens/marketplace_home_screen.dart
   - screens/nft_detail_screen.dart
   - screens/search_screen.dart
   - widgets/nft_card.dart
   - widgets/search_filter.dart
   - widgets/buy_dialog.dart
4. 实现瀑布流布局(GridView.builder)
5. 实现下拉刷新和上拉加载更多
6. 集成Provider到main.dart

**验收标准**:
- [ ] 市场首页显示NFT列表,瀑布流布局美观
- [ ] NFT卡片显示图片、名称、价格、文化价值评分
- [ ] 下拉刷新和上拉加载更多正常
- [ ] 筛选器支持品类、价格区间、文化价值筛选
- [ ] 排序功能正常(价格、评分、时间)
- [ ] 搜索功能实时搜索,结果准确
- [ ] 点击NFT卡片进入详情页
- [ ] NFT详情页显示完整信息(图片、元数据、所有权历史)
- [ ] 购买对话框显示价格、手续费、版税明细
- [ ] 购买成功后NFT从市场消失,出现在我的资产

**参考文档**:
- design.md: Flutter App Architecture - marketplace feature
- design.md: UI/UX Design Patterns - NFT Card Component

---

##### TASK-4.3: 拍卖功能(可选)
**优先级**: P2
**预估工时**: 4天
**负责人**: Backend + Frontend
**依赖**: TASK-4.1

**子任务**:
1. 数据库设计:
   - 创建auctions表
   - 创建auction_bids表
2. Backend API:
   - POST /api/auctions/create: 创建拍卖
   - POST /api/auctions/:id/bid: 出价
   - GET /api/auctions/:id: 获取拍卖详情
   - WebSocket实时推送竞价信息
3. Frontend:
   - 拍卖列表页面
   - 拍卖详情页面
   - 实时竞价UI
   - 倒计时组件
4. 自动结算定时任务

**验收标准**:
- [ ] 创建拍卖成功,设置起拍价和结束时间
- [ ] 用户可以出价,最低加价幅度验证
- [ ] WebSocket实时推送最新出价
- [ ] 倒计时准确显示
- [ ] 拍卖结束自动结算,最高出价者获得NFT
- [ ] 未中标出价自动退款

**参考文档**:
- requirements.md: AC-4.5 - 拍卖功能

---

#### Sprint 5: 传承基金管理 (Week 9)

##### TASK-5.1: Fund API实现(Backend)
**优先级**: P1
**预估工时**: 3天
**负责人**: Backend
**依赖**: TASK-3.1

**子任务**:
1. 创建FundController:
   - getFundStats(req, res): 获取基金统计
   - submitProject(req, res): 提交项目申请
   - getMyProjects(req, res): 获取我的项目
   - getProjectDetail(req, res): 获取项目详情
   - reviewProject(req, res): 审核项目(仅reviewer角色)
   - disburseProject(req, res): 发放资金(仅admin角色)
2. 创建routes/fund.js
3. 实现getFundStats逻辑:
   - 查询fund_pool_stats视图
   - 返回基金池总额、已分配、可用余额等
4. 实现submitProject逻辑:
   - 验证申请人身份(artisan角色)
   - 插入fund_projects表
   - 发送通知给审核员
5. 实现reviewProject逻辑:
   - 验证审核权限(reviewer角色)
   - 更新项目状态(approved/rejected)
   - 记录审核意见
6. 实现disburseProject逻辑(事务处理):
   - 验证基金池余额充足
   - 创建fund_disbursements记录
   - 创建coin_transactions(从基金池到申请人)
   - 更新coin_balances
   - 更新fund_pool_stats
   - 发送通知
7. 编写集成测试

**验收标准**:
- [ ] GET /api/fund/stats 返回基金池完整统计信息
- [ ] POST /api/fund/projects 成功提交项目申请
- [ ] 非artisan角色提交申请返回403
- [ ] GET /api/fund/projects/my 返回我的所有项目
- [ ] POST /api/fund/projects/:id/review 审核成功,状态更新
- [ ] 非reviewer角色审核返回403
- [ ] POST /api/fund/projects/:id/disburse 成功发放资金
- [ ] 资金到账后申请人余额增加
- [ ] 基金池余额减少
- [ ] 集成测试覆盖率≥80%

**参考文档**:
- design.md: Backend API Design - Fund API
- requirements.md: Requirement 6 - 传承基金管理

---

##### TASK-5.2: Fund Feature (Frontend)
**优先级**: P1
**预估工时**: 3天
**负责人**: Frontend
**依赖**: TASK-5.1

**子任务**:
1. 创建Data Layer:
   - models/fund_project_model.dart
   - models/fund_stats_model.dart
   - datasources/fund_remote_data_source.dart
   - repositories/fund_repository_impl.dart
2. 创建Domain Layer:
   - entities/fund_project.dart
   - entities/fund_stats.dart
   - repositories/fund_repository.dart
   - usecases/get_fund_stats_usecase.dart
   - usecases/submit_project_usecase.dart
   - usecases/get_my_projects_usecase.dart
3. 创建Presentation Layer:
   - providers/fund_provider.dart
   - screens/fund_home_screen.dart
   - screens/project_submission_screen.dart
   - screens/project_detail_screen.dart
   - widgets/fund_stats_card.dart
   - widgets/project_card.dart
4. 使用fl_chart绘制基金池统计图表
5. 集成Provider到main.dart

**验收标准**:
- [ ] 基金首页显示基金池统计(总额、已分配、可用余额)
- [ ] 统计数据使用饼图或柱状图可视化
- [ ] 传承人可以提交项目申请
- [ ] 项目申请表单验证正常
- [ ] 我的项目页面显示所有申请,状态清晰(pending/approved/rejected/funded)
- [ ] 项目详情显示完整信息
- [ ] 已批准项目显示批准金额

**参考文档**:
- design.md: Flutter App Architecture - fund feature
- design.md: Backend API Design - Fund API

---

### Phase 3: 优化和完善 (Week 10-12)

#### Sprint 6: UI/UX优化和性能优化 (Week 10)

##### TASK-6.1: UI/UX全面优化
**优先级**: P1
**预估工时**: 3天
**负责人**: Frontend + UI/UX Designer
**依赖**: TASK-2.4, TASK-3.2, TASK-4.2, TASK-5.2

**子任务**:
1. 导航栏优化:
   - 实现底部导航栏(首页、市场、钱包、资产、我的)
   - 添加导航动画
   - 图标替换为Material Design 3图标
2. 页面过渡动画:
   - 配置go_router页面切换动画
   - 实现Hero动画(NFT卡片→详情页)
3. 加载状态优化:
   - 使用shimmer占位动画
   - 骨架屏设计
4. 空状态设计:
   - 设计空列表插图
   - 友好的空状态文案
5. 错误状态设计:
   - 错误页面设计
   - 重试按钮和操作引导
6. 深色模式完善:
   - 所有页面深色模式适配
   - 对比度检查(WCAG AA标准)
7. 响应式布局:
   - 平板布局适配
   - 横屏布局优化

**验收标准**:
- [ ] 底部导航栏工作正常,动画流畅(60fps)
- [ ] 页面切换动画自然
- [ ] Hero动画正确实现
- [ ] 所有加载状态使用shimmer
- [ ] 空状态设计美观,文案友好
- [ ] 错误状态可以重试
- [ ] 深色模式所有页面正常显示
- [ ] 对比度符合WCAG AA标准(使用工具检查)
- [ ] 平板和横屏布局正常

**参考文档**:
- requirements.md: Requirement 1 - UI/UX现代化
- design.md: UI/UX Design Patterns

---

##### TASK-6.2: 性能优化
**优先级**: P1
**预估工时**: 2天
**负责人**: Frontend + Backend
**依赖**: 所有功能完成

**子任务**:
1. Frontend性能优化:
   - 使用DevTools分析性能瓶颈
   - 优化Provider监听粒度(Selector)
   - 图片缓存优化(memCacheWidth/Height)
   - 列表懒加载优化(cacheExtent)
   - 减少不必要的rebuild
2. Backend性能优化:
   - 数据库查询优化(EXPLAIN ANALYZE)
   - 添加缺失索引
   - Redis缓存热门数据
   - API响应压缩(gzip)
   - 数据库连接池优化
3. 性能测试:
   - 应用启动时间测试(<3秒)
   - 页面切换帧率测试(60fps)
   - API响应时间测试(<2秒)
   - 内存占用测试(<200MB)

**验收标准**:
- [ ] 应用冷启动时间<3秒
- [ ] 页面切换保持60fps
- [ ] NFT列表滚动流畅,无卡顿
- [ ] API响应时间<2秒(P95)
- [ ] 内存占用峰值<200MB
- [ ] 应用包大小<50MB

**参考文档**:
- requirements.md: Non-Functional Requirements - Performance
- design.md: Performance Optimization Strategies

---

##### TASK-6.3: 安全加固
**优先级**: P0
**预估工时**: 2天
**负责人**: Backend + Security
**依赖**: 所有功能完成

**子任务**:
1. 输入验证加固:
   - SQL注入防护审计
   - XSS防护审计
   - CSRF token实现
2. 认证安全加固:
   - 密码强度策略(8位以上,包含大小写+数字+特殊字符)
   - 登录失败限制(5次失败锁定10分钟)
   - Token过期处理优化
3. 敏感数据保护:
   - API Key环境变量检查
   - 私钥存储加密验证
   - 日志脱敏(隐藏密码、私钥)
4. 依赖安全扫描:
   - npm audit修复漏洞
   - flutter pub outdated更新依赖
5. HTTPS强制:
   - 生产环境强制HTTPS
   - HSTS header配置

**验收标准**:
- [ ] npm audit无高危漏洞
- [ ] 所有用户输入经过验证和转义
- [ ] 密码强度策略生效
- [ ] 登录失败5次触发锁定
- [ ] 日志不包含敏感信息
- [ ] 生产环境强制HTTPS
- [ ] 私钥使用AES-256加密存储

**参考文档**:
- requirements.md: Non-Functional Requirements - Security
- design.md: Security Design

---

#### Sprint 7: 测试和部署 (Week 11-12)

##### TASK-7.1: 单元测试补充
**优先级**: P1
**预估工时**: 3天
**负责人**: Backend + Frontend + QA
**依赖**: 所有功能完成

**子任务**:
1. Backend单元测试:
   - 所有Service层测试覆盖率≥80%
   - 所有Controller层测试覆盖率≥80%
   - 使用Jest或Mocha
2. Flutter单元测试:
   - 所有UseCase测试覆盖率≥80%
   - 所有Repository测试覆盖率≥80%
   - 使用flutter_test和mocktail
3. Widget测试:
   - 关键UI组件测试
   - 表单验证测试
4. 测试报告生成

**验收标准**:
- [ ] Backend测试覆盖率≥80%
- [ ] Flutter测试覆盖率≥80%
- [ ] 所有测试通过
- [ ] 测试报告生成(HTML格式)

**参考文档**:
- requirements.md: Maintainability - 测试覆盖

---

##### TASK-7.2: 集成测试和E2E测试
**优先级**: P1
**预估工时**: 3天
**负责人**: QA + Backend + Frontend
**依赖**: TASK-7.1

**子任务**:
1. API集成测试:
   - 使用Postman或Newman
   - 覆盖所有API端点
   - 测试场景覆盖成功和失败路径
2. Flutter集成测试:
   - 使用integration_test包
   - 测试完整用户流程:
     * 注册→登录→创建钱包→上传资产→铸造NFT
     * 登录→浏览市场→购买NFT
     * 登录→钱包转账→查看交易历史
     * 登录→提交基金申请
3. 百度超级链集成测试:
   - 测试NFT铸造
   - 测试NFT转移
   - 测试数据同步
4. 性能测试:
   - 使用Apache JMeter或Artillery
   - 并发用户测试(100用户)
   - API负载测试

**验收标准**:
- [ ] 所有API集成测试通过
- [ ] 所有用户流程E2E测试通过
- [ ] 百度超级链集成正常
- [ ] 性能测试通过(100并发用户,响应时间<2秒)

**参考文档**:
- requirements.md: Success Metrics

---

##### TASK-7.3: 生产环境部署
**优先级**: P0
**预估工时**: 3天
**负责人**: DevOps + Backend
**依赖**: TASK-7.2

**子任务**:
1. 服务器配置:
   - 配置云服务器(阿里云/腾讯云)
   - 安装Node.js 18
   - 安装PostgreSQL 14
   - 安装Redis 7
   - 配置Nginx反向代理
2. 数据库迁移:
   - 执行生产数据库迁移脚本
   - 初始化稳定币数据
3. Backend部署:
   - 配置PM2进程管理
   - 配置环境变量(.env.production)
   - 启动Backend服务
   - 配置日志收集(Winston)
4. 区块链同步服务部署:
   - 启动BlockchainSyncService
   - 验证同步正常
5. SSL证书配置:
   - 申请Let's Encrypt证书
   - 配置Nginx HTTPS
6. 监控配置:
   - 配置服务器监控(CPU、内存、磁盘)
   - 配置应用监控(APM)
   - 配置告警(钉钉/企业微信)
7. 备份策略:
   - 配置PostgreSQL自动备份(每日)
   - 配置备份到云存储

**验收标准**:
- [ ] Backend服务正常运行,PM2监控正常
- [ ] 数据库连接正常,数据完整
- [ ] HTTPS证书有效
- [ ] API可通过域名访问
- [ ] 区块链同步服务正常运行
- [ ] 监控和告警配置完成
- [ ] 数据库备份策略生效

**参考文档**:
- design.md: Deployment Architecture

---

##### TASK-7.4: Flutter应用发布
**优先级**: P0
**预估工时**: 2天
**负责人**: Frontend + DevOps
**依赖**: TASK-7.2

**子任务**:
1. Android打包:
   - 配置签名密钥
   - 配置混淆(proguard)
   - 生成release APK/AAB
   - 上传到应用市场(小米、华为、应用宝等)
2. iOS打包:
   - 配置证书和Profile
   - 生成release IPA
   - 上传到App Store Connect
   - 提交审核
3. 应用商店资料:
   - 应用截图(5-8张)
   - 应用描述
   - 隐私政策
   - 用户协议
4. 版本管理:
   - 设置版本号(1.0.0)
   - 生成Changelog

**验收标准**:
- [ ] Android release包成功生成,大小<50MB
- [ ] Android应用成功上传到至少2个应用市场
- [ ] iOS release包成功生成
- [ ] iOS应用提交App Store审核
- [ ] 应用商店资料完整

**参考文档**:
- requirements.md: Technical Constraints - Platform Compatibility

---

##### TASK-7.5: 文档完善和交付
**优先级**: P1
**预估工时**: 2天
**负责人**: Tech Lead
**依赖**: 所有任务完成

**子任务**:
1. 技术文档更新:
   - 更新README.md
   - 更新API文档(Swagger/Postman)
   - 更新deployment.md部署文档
2. 用户文档:
   - 用户使用指南
   - FAQ常见问题
   - 视频教程(可选)
3. 开发文档:
   - 代码规范文档
   - Git工作流文档
   - 故障排查文档
4. 项目交付:
   - 整理交付清单
   - 代码仓库整理
   - 密钥和凭证交接
   - 培训文档

**验收标准**:
- [ ] README.md包含完整的安装和运行说明
- [ ] API文档完整,所有端点有示例
- [ ] 用户使用指南清晰易懂
- [ ] 交付清单完整

**参考文档**:
- requirements.md: Success Metrics - 文档系统

---

## 📊 Task Summary

### 统计数据

**总任务数**: 29个主要任务
**总预估工时**: 73天 (约15周,考虑并行开发实际为12周)

**按优先级分布**:
- P0 (关键): 17个任务
- P1 (重要): 10个任务
- P2 (一般): 2个任务

**按团队分布**:
- Backend: 11个任务
- Frontend: 11个任务
- DevOps: 3个任务
- QA: 2个任务
- UI/UX Designer: 1个任务
- Security: 1个任务

**按Phase分布**:
- Phase 1 (Week 1-6): 14个任务
- Phase 2 (Week 7-9): 5个任务
- Phase 3 (Week 10-12): 10个任务

---

## 🔄 Task Dependencies Visualization

```mermaid
graph TD
    T1.1[TASK-1.1 环境配置] --> T1.2[TASK-1.2 数据库Schema]
    T1.1 --> T1.3[TASK-1.3 Backend初始化]
    T1.3 --> T1.4[TASK-1.4 JWT中间件]
    T1.2 --> T1.5[TASK-1.5 Auth API]
    T1.4 --> T1.5

    T1.3 --> T2.1[TASK-2.1 百度超级链Backend]
    T2.1 --> T2.3[TASK-2.3 Asset API]

    T1.6[TASK-1.6 Flutter初始化] --> T1.7[TASK-1.7 主题配置]
    T1.7 --> T1.8[TASK-1.8 Dio配置]
    T1.8 --> T1.9[TASK-1.9 Auth Feature]
    T1.5 --> T1.9

    T1.8 --> T2.2[TASK-2.2 百度超级链Flutter]
    T2.2 --> T2.4[TASK-2.4 Asset Feature]
    T2.3 --> T2.4

    T2.1 --> T3.1[TASK-3.1 Wallet API]
    T2.2 --> T3.2[TASK-3.2 Wallet Feature]
    T3.1 --> T3.2

    T2.1 --> T3.3[TASK-3.3 区块链同步]
    T3.1 --> T3.3

    T3.1 --> T4.1[TASK-4.1 Marketplace API]
    T4.1 --> T4.2[TASK-4.2 Marketplace Feature]
    T4.1 --> T4.3[TASK-4.3 拍卖功能]

    T3.1 --> T5.1[TASK-5.1 Fund API]
    T5.1 --> T5.2[TASK-5.2 Fund Feature]

    T2.4 --> T6.1[TASK-6.1 UI优化]
    T3.2 --> T6.1
    T4.2 --> T6.1
    T5.2 --> T6.1

    T6.1 --> T6.2[TASK-6.2 性能优化]
    T6.1 --> T6.3[TASK-6.3 安全加固]

    T6.3 --> T7.1[TASK-7.1 单元测试]
    T7.1 --> T7.2[TASK-7.2 集成测试]
    T7.2 --> T7.3[TASK-7.3 生产部署]
    T7.2 --> T7.4[TASK-7.4 应用发布]
    T7.3 --> T7.5[TASK-7.5 文档交付]
    T7.4 --> T7.5
```

---

## 📅 Sprint Planning

### Sprint 1 (Week 1-2): 项目基础
- TASK-1.1 ~ TASK-1.9
- **目标**: 完成项目基础设施、认证系统、Flutter基础框架
- **里程碑**: 用户可以注册登录

### Sprint 2 (Week 3-4): 区块链集成和资产数字化
- TASK-2.1 ~ TASK-2.4
- **目标**: 完成百度超级链集成、资产数字化功能
- **里程碑**: 用户可以上传资产并铸造NFT

### Sprint 3 (Week 5-6): 钱包和稳定币
- TASK-3.1 ~ TASK-3.3
- **目标**: 完成钱包管理、稳定币转账兑换、链上链下同步
- **里程碑**: 用户可以查看余额、转账、兑换稳定币

### Sprint 4 (Week 7-8): NFT交易市场
- TASK-4.1 ~ TASK-4.3
- **目标**: 完成NFT市场、搜索、购买功能
- **里程碑**: 用户可以浏览和购买NFT

### Sprint 5 (Week 9): 传承基金
- TASK-5.1 ~ TASK-5.2
- **目标**: 完成传承基金管理功能
- **里程碑**: 传承人可以申请基金

### Sprint 6 (Week 10): UI/UX和性能优化
- TASK-6.1 ~ TASK-6.3
- **目标**: 完成UI优化、性能优化、安全加固
- **里程碑**: 应用性能和安全达标

### Sprint 7 (Week 11-12): 测试和部署
- TASK-7.1 ~ TASK-7.5
- **目标**: 完成测试、部署、文档
- **里程碑**: 应用成功发布

---

## 🎯 Daily Standup Template

每日站会使用以下模板更新任务状态:

```
日期: 2025-10-XX
Sprint: Sprint X (Week X)

【昨天完成】
- TASK-X.X: XXX (完成度: 100%)

【今天计划】
- TASK-X.X: XXX (预计完成: XX%)

【遇到问题】
- 问题描述
- 需要的帮助

【风险提示】
- 风险描述
- 影响范围
```

---

## 📚 Reference Documents

- [requirements.md](requirements.md) - 需求文档
- [design.md](design.md) - 设计文档
- [wiki/technical/blockchain-integration.md](../../wiki/technical/blockchain-integration.md) - 百度超级链集成
- [wiki/technical/database-schema.md](../../wiki/technical/database-schema.md) - 数据库设计
- [wiki/business/tokenomics.md](../../wiki/business/tokenomics.md) - 稳定币经济模型
- [wiki/implementation/project-state-tracking.md](../../wiki/implementation/project-state-tracking.md) - 项目状态追踪

---

**下一步**: 开始执行Sprint 1,完成项目基础设施搭建。

**任务追踪**: 使用项目状态追踪系统(project-state-tracking.md)记录任务进度。

**技术支持**: pm@hrcplatform.com
