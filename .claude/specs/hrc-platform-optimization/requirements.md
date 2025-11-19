# Requirements Document - HRC Platform Optimization

## Introduction

HRC非遗通平台当前处于2.0版本,核心功能可以正常运行,但存在以下关键问题需要系统性改进:

1. **UI/UX问题**: 用户界面设计陈旧,用户体验不佳,需要进行现代化改造
2. **功能完整度**: 当前实现与产品文档中描述的愿景蓝图存在较大差距
3. **文档管理**: 需要重新生成和优化wiki文档,确保文档与代码同步
4. **状态持续性**: 需要建立项目状态追踪机制,支持离线后恢复工作进度

本规格文档旨在系统化地解决这些问题,分阶段完成平台的优化升级工作。

## Alignment with Product Vision

根据product.md中的产品愿景,本次优化工作直接支持以下核心目标:

- **提升用户体验**: 通过UI优化提高平台易用性和吸引力
- **完善核心功能**: 实现稳定币管理、NFT交易、传承基金等核心功能模块
- **强化文档体系**: 建立完整的wiki文档系统,提升产品透明度和可维护性
- **保障开发连续性**: 通过状态管理机制确保开发工作的高效推进

## Requirements

### Requirement 1: UI/UX 现代化改造

**User Story:** 作为文化爱好者,我希望看到现代化、美观的用户界面,以便提升浏览非遗作品和参与交易的体验,让我更愿意长时间使用平台

#### Acceptance Criteria

1. **AC-1.1**: WHEN 用户打开应用 THEN 系统 SHALL 展示符合Material Design 3设计规范的界面,经设计审核评分≥95%且无严重违规
2. **AC-1.2**: WHEN 用户浏览任何页面 THEN 系统 SHALL 保持一致的设计语言和视觉风格,包括统一的配色方案、字体系统和间距规范
3. **AC-1.3**: WHEN 用户进行交互操作 THEN 系统 SHALL 提供流畅的动画反馈(60fps)和视觉提示,响应时间<300ms
4. **AC-1.4**: IF 用户设备支持深色模式 THEN 系统 SHALL 自动适配深色主题,所有界面元素正确显示且对比度符合WCAG标准
5. **AC-1.5**: WHEN 用户在不同屏幕尺寸设备上使用(手机/平板) THEN 系统 SHALL 正确适配响应式布局并保持良好可读性

#### UI组件优化要求

1. **导航栏**: 采用底部导航栏设计,图标清晰,动效流畅
2. **卡片组件**: 使用现代化卡片设计,包含阴影、圆角、适当留白
3. **按钮样式**: 主要按钮使用渐变色,次要按钮使用线框设计
4. **表单输入**: 使用悬浮标签设计,提供清晰的输入验证反馈
5. **图表展示**: 使用fl_chart库优化数据可视化效果

### Requirement 2: 非遗资产数字化功能

**User Story:** 作为非遗传承人,我希望能够将我的手工艺作品数字化并生成NFT,以便在平台上进行价值变现和文化传播

#### Acceptance Criteria

1. **AC-2.1**: WHEN 传承人上传作品信息和照片 THEN 系统 SHALL 采集多维数据(材质、工艺参数、历史背景)并存储到百度BOS云存储
2. **AC-2.2**: WHEN 作品数据采集完成 THEN 系统 SHALL 调用百度AI评估服务计算文化价值评分(历史30%、艺术25%、工艺25%、市场20%维度)
3. **AC-2.3**: WHEN 传承人确认评估结果 THEN 系统 SHALL 调用百度NFT API生成NFT并返回xuper_nft_id和链上地址
4. **AC-2.4**: IF 上链过程失败 THEN 系统 SHALL 提供错误原因和重试选项,保留已填写数据
5. **AC-2.5**: WHEN NFT生成成功 THEN 系统 SHALL 在用户资产列表中显示NFT详情,包括价值评分、百度超级链确认状态
6. **AC-2.6**: WHEN NFT铸造成功 THEN 系统 SHALL 自动调用稳定币合约铸造对应数量的品类稳定币(数量=文化价值评分×锚定价格/1000),注入传承人钱包

### Requirement 3: 稳定币钱包管理

**User Story:** 作为投资者,我希望能够管理我的稳定币钱包并进行安全的转账和兑换操作,以便参与非遗资产的投资和交易

#### Acceptance Criteria

1. **AC-3.1**: WHEN 用户首次使用钱包功能 THEN 系统 SHALL 生成百度超级链钱包地址(XuperCrypto.generatePrivateKey)并使用AES-256加密存储私钥到flutter_secure_storage
2. **AC-3.2**: WHEN 用户查看钱包余额 THEN 系统 SHALL 从百度超级链节点实时查询并显示各类稳定币余额(苏绣币SXC、古琴币GQC、景泰蓝币JTC等),同时查询PostgreSQL数据库coin_balances表进行校验
3. **AC-3.3**: WHEN 用户发起转账操作 THEN 系统 SHALL 要求输入密码验证,显示手续费预估(<¥0.01/交易),确认后通过百度超级链API广播交易
4. **AC-3.4**: WHEN 用户进行稳定币兑换 THEN 系统 SHALL 根据文化价值锚定机制计算兑换比率(目标币锚定价格/源币锚定价格×流动性系数),调用AMM流动性池执行兑换,收取0.3%手续费
5. **AC-3.5**: IF 交易pending超过5分钟(百度超级链正常确认时间~3秒) THEN 系统 SHALL 提示用户检查网络连接或联系客服,记录异常事件
6. **AC-3.6**: WHEN 用户查看交易历史 THEN 系统 SHALL 显示完整交易记录(从coin_transactions表读取),包括时间、金额、交易类型(mint/transfer/exchange)、对方地址、tx_hash、确认状态

### Requirement 4: NFT交易市场

**User Story:** 作为文化爱好者,我希望能够浏览、搜索和购买平台上的非遗NFT作品,以便收藏我喜欢的文化艺术品

#### Acceptance Criteria

1. **AC-4.1**: WHEN 用户访问交易市场 THEN 系统 SHALL 展示所有上架NFT列表,支持瀑布流或网格布局,图片懒加载
2. **AC-4.2**: WHEN 用户使用搜索功能 THEN 系统 SHALL 支持按品类、价格区间、传承人、评分等多维度筛选,结果<2秒返回
3. **AC-4.3**: WHEN 用户点击NFT详情 THEN 系统 SHALL 显示作品高清图、评估报告、所有权历史、当前价格、卖家信息
4. **AC-4.4**: WHEN 用户购买NFT THEN 系统 SHALL 调用智能合约锁定资产,扣除稳定币,转移NFT所有权,记录手续费
5. **AC-4.5**: IF 用户参与拍卖 THEN 系统 SHALL 实时更新竞价信息,倒计时结束自动结算,最高出价者获得NFT
6. **AC-4.6**: WHEN 交易完成 THEN 系统 SHALL 将20%手续费注入传承基金,更新NFT所有权,发送交易成功通知

### Requirement 5: 百度超级链区块链集成

**User Story:** 作为平台用户,我希望所有资产和交易都记录在区块链上,以便确保资产安全性、所有权透明性和交易不可篡改性,同时享受低成本高性能的区块链服务

#### Acceptance Criteria

1. **AC-5.1**: WHEN 应用启动 THEN 系统 SHALL 连接到百度超级链节点(https://xuper.baidu.com),检查网络状态和API可用性
2. **AC-5.2**: WHEN 用户创建钱包 THEN 系统 SHALL 使用百度超级链SDK(baidu_xuper_sdk)生成密钥对,地址格式为"XC..."开头的超级链地址
3. **AC-5.3**: WHEN NFT资产上链 THEN 系统 SHALL 调用百度NFT API(https://aip.baidubce.com/rpc/2.0/smartapp/nft/issue)铸造NFT,使用category='heritage'和chain_type='xuper'参数
4. **AC-5.4**: WHEN NFT元数据上传 THEN 系统 SHALL 将图片和JSON元数据存储到百度BOS云存储,返回公开访问URL并记录在NFT的image_url和metadata字段
5. **AC-5.5**: WHEN 交易手续费低于阈值 THEN 系统 SHALL 直接使用百度超级链执行交易(TPS 8000+, 确认时间~3秒, 费用<¥0.01),无需侧链切换
6. **AC-5.6**: WHEN 链上数据同步 THEN 系统 SHALL 每5秒轮询百度超级链最新区块高度,处理NFT transfer/mint事件,更新PostgreSQL数据库(heritage_nfts, nft_transfers, coin_transactions表),保持链上链下数据一致性

#### 技术规格

1. **百度超级链节点配置**:
   - 节点URL: https://xuper.baidu.com
   - Chain Name: xuper
   - API认证: 百度AI开放平台access_token机制

2. **百度服务依赖**:
   - 百度NFT API: 铸造、转移、查询NFT
   - 百度BOS存储: 图片和元数据存储
   - 百度AI API: 文化价值评估服务

3. **成本优势** (相比以太坊方案):
   - 月度成本: ¥110,000 → ¥810 (节省99.3%)
   - TPS性能: 15 → 8000+ (提升533倍)
   - 确认时间: ~15秒 → ~3秒 (提升5倍)
   - Gas费用: $10-50/交易 → <¥0.01/交易

### Requirement 6: 传承基金管理

**User Story:** 作为非遗传承人,我希望能够申请传承基金支持并跟踪项目进展,以便获得资金帮助传承和发展我的手工艺技能

#### Acceptance Criteria

1. **AC-6.1**: WHEN 传承人访问基金页面 THEN 系统 SHALL 展示基金池总额、已分配金额、收益来源分析(可视化图表)
2. **AC-6.2**: WHEN 传承人提交项目申请 THEN 系统 SHALL 收集项目信息(类别、预算、计划、预期成果),生成申请编号
3. **AC-6.3**: WHEN 评估专家审核申请 THEN 系统 SHALL 提供评分系统(文化价值、可行性、社会影响),支持批注和反馈
4. **AC-6.4**: IF 申请通过 THEN 系统 SHALL 从基金池智能合约转账到申请人钱包,记录资金流向,发送通知
5. **AC-6.5**: WHEN 项目执行期间 THEN 系统 SHALL 要求传承人定期提交进度报告和资金使用明细
6. **AC-6.6**: WHEN 平台产生交易手续费 THEN 系统 SHALL 自动将20%注入基金池智能合约,触发资金注入事件

#### 功能模块优先级

**Phase 1 - 核心基础功能** (对应文档第4-6周):
- 用户认证和权限管理
- 非遗资产数字化基础功能
- 稳定币钱包基础功能
- 基础数据模型和API

**Phase 2 - 交易和市场功能** (对应文档第7-9周):
- NFT交易市场
- 搜索和筛选系统
- 拍卖功能
- 交易历史和数据统计

**Phase 3 - 高级功能** (对应文档第10-12周):
- 传承基金管理
- 社区互动功能
- 教育培训模块
- 数据分析和报表

## Assumptions and Constraints

### Project Assumptions

1. **Backend Infrastructure**:
   - 后端API v2.0已部署且稳定可用
   - PostgreSQL数据库已配置完成,支持后续扩展
   - Redis缓存系统已就绪,支持会话管理和数据缓存

2. **Blockchain Infrastructure** (百度超级链):
   - 百度超级链节点可访问(https://xuper.baidu.com)
   - 百度AI开放平台账号已注册,API Key和Secret Key已获取
   - 百度BOS云存储Bucket已创建(hrc-heritage-assets)
   - 百度NFT API服务已开通,支持NFT铸造、转移、查询

3. **Authentication & Security**:
   - 用户认证系统支持JWT token机制
   - RBAC权限系统已实现基础框架
   - HTTPS/TLS证书已配置,确保传输安全

4. **Development Environment**:
   - Flutter 3.9+ SDK已安装配置
   - Dart 3.9+环境可用
   - Android Studio/VS Code开发工具链完整
   - 测试设备覆盖Android 5.0+和iOS 12.0+

5. **External Services**:
   - AI评估服务API可调用,响应时间<3秒
   - 支付网关(如有)已对接完成
   - 短信/邮件通知服务可用

### Technical Constraints

1. **Platform Compatibility**:
   - 必须支持Android 5.0+ (API Level 21+)
   - 必须支持iOS 12.0+
   - Web版本(可选)需支持Chrome 90+, Safari 14+, Firefox 88+

2. **Performance Constraints**:
   - 应用包大小需控制在50MB以内(不含资源下载)
   - 内存占用峰值不超过200MB
   - 百度超级链交易确认时间~3秒,TPS达到8000+(远超以太坊的15秒和15 TPS)

3. **Blockchain Constraints** (百度超级链):
   - 百度超级链交易费用极低(<¥0.01/交易),无需复杂Gas费用估算
   - 百度BOS云存储依赖百度云服务可用性(99.9%可用性保障)
   - 百度NFT API调用需遵守API配额限制,需监控每日调用量

4. **Regulatory Constraints**:
   - 需遵守数字资产交易相关法律法规
   - 用户数据需符合GDPR/CCPA隐私保护要求
   - 稳定币机制需符合当地金融监管政策

5. **Development Constraints**:
   - 优化工作需在12周内完成(参照DEVELOPMENT_PLAN.md)
   - 团队规模:2前端+2后端+1设计+1测试
   - 需保持向后兼容,支持从v2.0平滑升级

### Data Migration Requirements

1. **Existing User Data**:
   - 用户账号信息需完整迁移(用户名、密码hash、邮箱、手机号)
   - 用户权限和角色设置保持不变
   - 用户偏好设置(语言、主题)需迁移

2. **Asset Data**:
   - 已数字化的非遗资产信息需迁移
   - 已生成的NFT记录需保持链上链下数据一致
   - 资产图片需从旧存储迁移到IPFS(如适用)

3. **Transaction History**:
   - 历史交易记录需完整保留
   - 区块链交易hash和确认状态需验证
   - 钱包地址和余额信息需准确迁移

4. **Backward Compatibility**:
   - API接口需支持旧版本客户端(至少6个月)
   - 数据库schema变更需使用migration脚本
   - 配置文件格式变更需提供转换工具

## Non-Functional Requirements

### Performance

1. **应用启动时间**: 冷启动时间应在3秒内完成
2. **页面切换**: 页面切换动画应保持60fps流畅度
3. **图片加载**: 使用cached_network_image实现图片缓存,减少网络请求
4. **列表滚动**: 长列表使用ListView.builder实现懒加载,保持流畅滚动
5. **状态更新**: 状态文件读写操作应在100ms内完成

### Security

1. **数据加密**: 敏感数据(如私钥)使用AES-256加密存储
2. **网络传输**: 所有API请求使用HTTPS加密传输
3. **权限控制**: 实现基于角色的访问控制(RBAC)
4. **输入验证**: 所有用户输入进行严格验证,防止注入攻击

### Reliability

1. **错误处理**: 所有API调用包含错误处理和用户友好提示
2. **离线支持**: 关键功能支持离线缓存和离线操作
3. **数据一致性**: 使用乐观锁机制确保并发操作的数据一致性
4. **自动恢复**: 网络中断后自动重试机制

### Usability

1. **学习曲线**: 新用户应在5分钟内完成核心操作流程
2. **导航清晰**: 任何页面应在3次点击内到达
3. **反馈及时**: 所有用户操作应在300ms内提供视觉反馈
4. **无障碍设计**: 支持屏幕阅读器,符合WCAG 2.1 AA级标准
5. **多语言**: 支持中文和英文界面切换

### Maintainability

1. **代码规范**: 遵循Dart官方编码规范,使用flutter_lints
2. **模块化**: 功能模块独立,依赖关系清晰
3. **文档同步**: 代码更新时同步更新相关文档
4. **版本控制**: 使用语义化版本号(Semantic Versioning)
5. **测试覆盖**: 核心业务逻辑测试覆盖率达到80%以上

## Technical Constraints

1. **Flutter版本**: 使用Flutter 3.9+,确保新特性支持
2. **Dart版本**: 使用Dart 3.9+
3. **状态管理**: 使用Provider进行状态管理
4. **网络库**: 使用Dio进行网络请求
5. **图表库**: 使用fl_chart进行数据可视化
6. **兼容性**: 支持Android 5.0+, iOS 12.0+

## Dependencies and Integration

### Existing Dependencies (保持)

根据pubspec.yaml和tech.md,以下依赖保持使用:

1. **UI框架**:
   - flutter_svg: ^2.0.10 - SVG图片支持
   - cached_network_image: ^3.3.1 - 网络图片缓存
   - image_picker: ^1.0.7 - 图片选择功能

2. **数据可视化**:
   - fl_chart: ^0.68.0 - 图表展示

3. **状态管理**:
   - provider: ^6.1.2 - Provider状态管理

### Required New Dependencies (新增)

根据tech.md技术栈要求,需要添加以下依赖:

1. **路由管理**:
   - go_router: ^10.0.0 - 声明式路由管理(符合tech.md规范)

2. **本地存储**:
   - hive: ^3.0.0 - 高性能本地数据库(符合tech.md规范)
   - hive_flutter: ^1.1.0 - Hive的Flutter集成

3. **网络请求**:
   - dio: ^5.0.0 - HTTP客户端(符合tech.md规范)
   - retrofit: ^4.0.0 - 类型安全的HTTP client生成器
   - json_annotation: ^4.8.0 - JSON序列化注解

4. **代码生成**:
   - freezed: ^2.4.0 - 数据类生成(不可变性支持)
   - freezed_annotation: ^2.4.0 - Freezed注解
   - json_serializable: ^6.7.0 - JSON序列化代码生成
   - build_runner: ^2.4.0 - 代码生成运行器

5. **区块链集成** (百度超级链):
   - dio: ^5.0.0 - HTTP客户端(用于调用百度API)
   - flutter_secure_storage: ^9.0.0 - 安全存储百度超级链私钥
   - crypto: ^3.0.3 - 加密算法支持(密钥生成和签名)

6. **UI增强**:
   - shimmer: ^3.0.0 - 加载占位动画
   - pull_to_refresh: ^2.0.0 - 下拉刷新组件
   - fl_toast: ^3.0.0 - Toast提示组件

### Backend Integration Points

根据tech.md后端技术栈,前端需对接以下后端服务:

1. **RESTful API**:
   - 基础URL: 待配置环境变量
   - 框架: Node.js 18+ + Express.js 4.18+
   - 认证: JWT Token (Bearer认证)
   - 格式: JSON (application/json)

2. **数据库**:
   - 主库: PostgreSQL 14+ (后端连接,前端通过API访问)
   - 缓存: Redis 7+ (后端Session管理)

3. **区块链服务** (百度超级链):
   - 百度超级链节点: https://xuper.baidu.com (Chain: xuper)
   - 百度NFT API: https://aip.baidubce.com/rpc/2.0/smartapp/nft/*
   - 百度BOS云存储: https://{bucket}.bj.bcebos.com/
   - 百度AI评估服务: 文化价值评分API

4. **百度服务接口**:
   - NFT铸造: POST /rpc/2.0/smartapp/nft/issue
   - NFT转移: POST /rpc/2.0/smartapp/nft/transfer
   - NFT查询: GET /rpc/2.0/smartapp/nft/detail
   - 用户NFT列表: GET /rpc/2.0/smartapp/nft/list
   - 认证方式: OAuth 2.0 access_token (client_credentials)

### Integration Architecture

```
Flutter App (Frontend)
    ↓
├── REST API (Backend - Node.js/Express)
│   ├── User Service (用户认证 - JWT)
│   ├── Asset Service (资产管理)
│   ├── Trade Service (交易服务)
│   └── Fund Service (基金管理)
│
├── 百度超级链集成
│   ├── 百度NFT API (NFT铸造、转移、查询)
│   ├── 百度BOS存储 (图片和元数据存储)
│   └── 百度超级链节点 (交易广播和查询)
│
├── PostgreSQL数据库
│   ├── users (用户表)
│   ├── heritage_nfts (NFT资产表)
│   ├── coin_balances (稳定币余额表)
│   ├── nft_transfers (NFT转移记录表)
│   ├── coin_transactions (稳定币交易表)
│   └── fund_projects (基金项目表)
│
└── External Services
    ├── 百度AI评估API (文化价值评分)
    ├── SMS/Email Service (通知服务)
    └── Redis (缓存和Session)
```

## Success Metrics

1. **UI优化成功指标**:
   - 用户界面满意度调查评分 > 4.0/5.0
   - 页面加载时间减少30%
   - 动画流畅度达到60fps

2. **功能完善成功指标**:
   - 核心功能完成度达到100%
   - 功能与文档描述一致性 > 95%
   - 用户核心流程完成率 > 90%

3. **文档系统成功指标**:
   - Wiki文档完整度100%
   - 新成员上手时间减少50%
   - 文档与代码同步率100%

4. **状态管理成功指标**:
   - 状态恢复成功率100%
   - 状态文件更新延迟 < 100ms
   - 离线后工作恢复时间 < 30秒

## Risks and Mitigation

1. **UI改造风险**:
   - 风险: 可能影响现有功能的稳定性
   - 缓解: 采用渐进式改造,保持功能向后兼容

2. **功能复杂度风险**:
   - 风险: 功能过多导致开发周期延长
   - 缓解: 分阶段实施,优先实现核心功能

3. **文档维护风险**:
   - 风险: 文档与代码不同步
   - 缓解: 建立自动化文档生成和状态追踪机制

4. **状态管理风险**:
   - 风险: 状态文件损坏导致信息丢失
   - 缓解: 实现状态文件版本控制和备份机制

5. **百度超级链依赖风险**:
   - 风险: 百度超级链服务稳定性和API变更影响平台运行
   - 影响: HIGH (核心区块链基础设施依赖)
   - 缓解措施:
     - 开发阶段充分测试百度API稳定性和性能
     - 实现完善的错误处理和降级方案
     - 维护详细的API调用日志和监控
     - 与百度技术支持建立直接沟通渠道
     - 准备以太坊/Polygon备选方案(代码解耦,便于切换)
