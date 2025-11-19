# 前端功能点开发任务计划

> **项目**: HRC非遗通平台 - 前端UI优化
> **版本**: v1.0
> **创建日期**: 2025-10-01
> **文档类型**: 功能点任务清单

---

## 📖 文档说明

本文档以**功能点**为核心组织任务，提供清晰的开发检查清单。每个功能点包含：
- ✅ **验收标准**: 明确的完成条件
- 📦 **交付物**: 需要创建的文件和组件
- 🔗 **依赖关系**: 前置任务和技术依赖
- 📝 **实现要点**: 关键技术细节

**相关文档**:
- 详细需求 → `requirements.md`
- 技术设计 → `design.md`
- 任务分解 → `tasks.md`
- 开发计划 → `DEVELOPMENT_PLAN.md` / `TREE_PLAN.md`

---

## 🎯 总体进度概览

### 功能模块完成度

| 模块 | 功能点数量 | 已完成 | 进度 | 状态 |
|------|-----------|--------|------|------|
| 🏗️ **基础设施** | 9 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🏠 **Tab0-首页** | 18 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🔄 **Tab1-交易** | 9 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 💰 **Tab2-资产** | 7 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 👤 **Tab3-我的** | 5 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🔗 **上链功能** | 7 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 💰 **基金功能** | 4 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🏛️ **大厅功能** | 5 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🎪 **活动功能** | 4 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |
| 🧪 **测试优化** | 3 | 0 | ▱▱▱▱▱▱▱▱▱▱ 0% | ⏳ 待开始 |

**总体进度**: ▱▱▱▱▱▱▱▱▱▱ 0% (0/71 功能点)

---

## 🏗️ 模块0: 基础设施层 (9个功能点)

**目标**: 搭建所有功能依赖的基础框架和通用组件
**预计时间**: 3-4天
**依赖**: 无

### 功能点 0.1: 项目结构初始化 ⏳

**验收标准**:
- [ ] frontend/目录结构完整（lib/, test/, assets/）
- [ ] pubspec.yaml包含所有依赖
- [ ] analysis_options.yaml配置Flutter lint规则
- [ ] flutter pub get执行成功，无依赖错误
- [ ] 基础main.dart可运行，显示"Hello World"

**交付物**:
```
frontend/
├── pubspec.yaml              # 依赖配置
├── analysis_options.yaml     # Lint规则
├── lib/main.dart            # 应用入口
├── lib/theme/               # 主题目录
├── lib/widgets/             # 组件目录
├── lib/screens/             # 页面目录
├── lib/providers/           # 状态管理
├── lib/services/mock/       # Mock数据服务
└── test/                    # 测试目录
```

**关键依赖**:
```yaml
dependencies:
  provider: ^6.1.2
  cached_network_image: ^3.3.1
  shared_preferences: ^2.2.2
  shimmer: ^3.0.0
  carousel_slider: ^4.2.1
  intl: ^0.18.1
  app:
    path: ../app
```

**相关任务**: TASK-1.1, TASK-1.2

---

### 功能点 0.2: Material Design 3主题系统 ⏳

**验收标准**:
- [ ] AppTheme.lightTheme完整配置
- [ ] AppTheme.darkTheme完整配置
- [ ] 复用AppColors.primary (#1890FF)
- [ ] 配置完整TextTheme（displayLarge, bodyLarge等）
- [ ] 配置组件主题（Card, AppBar, NavigationBar）
- [ ] 所有组件主题统一

**交付物**:
- `frontend/lib/theme/theme_colors.dart` - 颜色定义（复用app/）
- `frontend/lib/theme/app_theme.dart` - MD3主题配置

**技术要点**:
```dart
ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: ThemeColors.primary,
    brightness: Brightness.light,
  ),
  cardTheme: CardTheme(
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
  ),
)
```

**相关任务**: TASK-2.1

---

### 功能点 0.3: 主题切换和持久化 ⏳

**验收标准**:
- [ ] AppProvider继承ChangeNotifier
- [ ] 管理ThemeMode状态（system/light/dark）
- [ ] changeTheme()方法切换主题并持久化
- [ ] loadTheme()方法从SharedPreferences加载
- [ ] 应用启动自动加载保存的主题
- [ ] 主题切换实时生效，无需重启

**交付物**:
- `frontend/lib/providers/app_provider.dart` - 主题状态管理

**技术要点**:
```dart
class AppProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  Future<void> changeTheme(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString('theme_mode', mode.toString());
    notifyListeners();
  }
}
```

**相关任务**: TASK-2.2, TASK-2.3

---

### 功能点 0.4: LoadingWidget加载组件 ⏳

**验收标准**:
- [ ] CircularProgressIndicator适配MD3风格
- [ ] 支持自定义加载文案
- [ ] 适配亮色/暗色主题
- [ ] 加载超过5秒显示超时提示
- [ ] 提供重试按钮
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/widgets/common/loading_widget.dart`
- `test/widgets/common/loading_widget_test.dart`

**相关任务**: TASK-3.1

---

### 功能点 0.5: ErrorWidget错误组件 ⏳

**验收标准**:
- [ ] 支持三种错误类型（network/server/empty）
- [ ] 显示清晰的错误信息
- [ ] 提供重试按钮（network/server）
- [ ] 提供操作引导（empty）
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试验证所有错误类型

**交付物**:
- `frontend/lib/widgets/common/error_widget.dart`
- `test/widgets/common/error_widget_test.dart`

**技术要点**:
```dart
enum ErrorType { network, server, empty }

class AppErrorWidget extends StatelessWidget {
  final ErrorType type;
  final String? message;
  final VoidCallback? onRetry;
}
```

**相关任务**: TASK-3.2

---

### 功能点 0.6: AppImage图片加载组件 ⏳

**验收标准**:
- [ ] 使用CachedNetworkImage库
- [ ] 显示Shimmer占位符
- [ ] 图片加载失败显示错误占位图
- [ ] 平滑淡入动画
- [ ] 保持宽高比
- [ ] 支持SVG图片加载
- [ ] 限制内存缓存大小（memCacheWidth: 400）
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/widgets/common/app_image.dart`
- `test/widgets/common/app_image_test.dart`

**相关任务**: TASK-3.3

---

### 功能点 0.7: AssetCard资产卡片组件 ⏳

**验收标准**:
- [ ] 使用Card组件，圆角16dp
- [ ] SVG图片加载
- [ ] 显示资产名称和价格
- [ ] 显示兑换率
- [ ] 显示涨跌幅标签（红/绿）
- [ ] 兑换按钮
- [ ] InkWell点击效果
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/widgets/cards/asset_card.dart`
- `test/widgets/cards/asset_card_test.dart`

**相关任务**: TASK-3.4

---

### 功能点 0.8: NftCard和ActivityCard组件 ⏳

**验收标准**:
- [ ] NftCard: 正方形图片，NFT名称，价格，TokenID
- [ ] ActivityCard: 16:9图片，活动标题，地点，时间
- [ ] 复用AppImage组件
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/widgets/cards/nft_card.dart`
- `frontend/lib/widgets/cards/activity_card.dart`
- 对应测试文件

**相关任务**: TASK-3.5, TASK-3.6

---

### 功能点 0.9: 底部导航框架 ⏳

**验收标准**:
- [ ] 使用Material Design 3 NavigationBar
- [ ] 4个导航项：首页/交易/资产/我的
- [ ] 使用outlined和filled图标区分选中状态
- [ ] IndexedStack保持页面状态
- [ ] 页面切换平滑无卡顿
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/screens/home_screen.dart` - 主框架
- `test/screens/home_screen_test.dart`

**技术要点**:
```dart
NavigationBar(
  destinations: [
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: '首页',
    ),
    NavigationDestination(
      icon: Icon(Icons.swap_vert_outlined),
      selectedIcon: Icon(Icons.swap_vert),
      label: '交易',
    ),
    NavigationDestination(
      icon: Icon(Icons.account_balance_wallet_outlined),
      selectedIcon: Icon(Icons.account_balance_wallet),
      label: '资产',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: '我的',
    ),
  ],
)
```

**相关任务**: TASK-4.1, TASK-4.2

---

## 🏠 模块1: Tab 0 - 首页(非遗资产市场) (18个功能点)

**目标**: 完成首页所有功能，包括Banner、统计、功能入口、资产列表
**预计时间**: 5-6天
**依赖**: 模块0完成

### 首页完整布局结构

```
AssetMarketScreen (首页)
├── AppBar ("非遗资产市场" + 搜索/通知按钮)
├── Body (ScrollView)
│   ├── 1.1 Banner轮播图 (16:9, 自动播放)
│   ├── 1.2 平台统计数据 (4个统计卡片)
│   ├── 1.3 功能模块入口 (4个按钮)
│   │   ├── 🔗 上链 → DigitizationScreen
│   │   ├── 💰 基金 → FoundationScreen
│   │   ├── 🏛️ 大厅 → ExhibitionScreen
│   │   └── 🎪 活动 → ActivityScreen
│   ├── 1.4 消息公告横幅
│   ├── 1.5 搜索框 + 分类筛选
│   │   ├── 搜索框 (实时搜索)
│   │   └── 分类Chips (全部/苏绣/古琴/木雕/陶瓷)
│   └── 1.6 非遗资产兑换列表
│       └── AssetCard组件 * N
```

---

### 功能点 1.1: 页面框架和AppBar ⏳

**验收标准**:
- [ ] Scaffold + AppBar结构
- [ ] AppBar标题"非遗资产市场"
- [ ] 搜索按钮和通知按钮
- [ ] SingleChildScrollView布局
- [ ] 状态管理(_selectedCategory)

**交付物**:
- `frontend/lib/screens/tabs/asset_market_screen.dart`

**相关任务**: TREE_PLAN 1.1.1, 1.1.2

---

### 功能点 1.2: BannerCarousel轮播图 ⏳

**验收标准**:
- [ ] PageView轮播实现
- [ ] 16:9宽高比
- [ ] 自动轮播（5秒间隔）
- [ ] 页码指示器
- [ ] 支持手动滑动切换
- [ ] 图片加载使用AppImage（支持SVG）
- [ ] 点击跳转到详情页
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/widgets/banner_carousel.dart`
- `test/widgets/banner_carousel_test.dart`

**数据模型**:
```dart
class BannerItem {
  final String url;         // SVG或PNG图片URL
  final String title;
  final String description;
}
```

**相关任务**: TASK-7.1, TREE_PLAN 1.2

---

### 功能点 1.3: 平台统计数据区域 ⏳

**验收标准**:
- [ ] 4个统计卡片（注册用户/非遗作品/传承人/交易总额）
- [ ] 图标 + 数值 + 标签布局
- [ ] 卡片阴影效果
- [ ] 动态数据展示（Mock）
- [ ] 响应式布局

**交付物**:
- StatisticsSection组件（在AssetMarketScreen中）
- `frontend/lib/services/mock/mock_platform_service.dart`

**UI设计**:
```
┌────────────────────────────────┐
│ 📊 平台数据                     │
├────────┬────────┬────────┬─────┤
│ 👥1234 │ 🎨567  │ 👤89   │ 💰2.3M│
│ 注册用户│非遗作品│传承人  │交易额│
└────────┴────────┴────────┴─────┘
```

**相关任务**: TREE_PLAN 1.3

---

### 功能点 1.4: 功能模块入口（4个按钮） ⏳

**验收标准**:
- [ ] 4个功能按钮渐变背景
- [ ] 🔗 上链 → 跳转非遗数字化页面
- [ ] 💰 基金 → 跳转HRC传承基金页面
- [ ] 🏛️ 大厅 → 跳转非遗展览大厅页面
- [ ] 🎪 活动 → 跳转非遗活动页面
- [ ] 点击跳转路由正常
- [ ] 响应式4列布局

**交付物**:
- ModuleEntries组件（在AssetMarketScreen中）

**UI布局**:
```
┌────┐ ┌────┐ ┌────┐ ┌────┐
│上链│ │基金│ │大厅│ │活动│
└────┘ └────┘ └────┘ └────┘
```

**路由配置**:
```dart
void _goToOnchain() => Navigator.pushNamed(context, '/digitization');
void _goToFoundation() => Navigator.pushNamed(context, '/foundation');
void _goToExhibition() => Navigator.pushNamed(context, '/exhibition');
void _goToActivity() => Navigator.pushNamed(context, '/activity');
```

**相关任务**: TREE_PLAN 1.4

---

### 功能点 1.5: 消息公告横幅 ⏳

**验收标准**:
- [ ] 黄色主题背景
- [ ] 喇叭图标
- [ ] 公告文本滚动/省略
- [ ] 点击查看详情Dialog
- [ ] 右箭头指示

**交付物**:
- AnnouncementBanner组件（在AssetMarketScreen中）

**相关任务**: TREE_PLAN 1.5

---

### 功能点 1.6: 搜索框 ⏳

**验收标准**:
- [ ] TextField圆角搜索框
- [ ] 搜索图标
- [ ] 实时搜索（debounce）
- [ ] 搜索结果过滤

**交付物**:
- SearchBar组件（在AssetMarketScreen中）

**相关任务**: TREE_PLAN 1.6.1

---

### 功能点 1.7: 分类筛选Chips ⏳

**验收标准**:
- [ ] 横向滚动布局
- [ ] ChoiceChip选择组件
- [ ] 分类选项：全部资产/苏绣/古琴/木雕/陶瓷/更多
- [ ] 选中状态高亮
- [ ] 筛选更新资产列表

**交付物**:
- CategoryChips组件（在AssetMarketScreen中）

**相关任务**: TREE_PLAN 1.6.2

---

### 功能点 1.8: MockAssetService数据服务 ⏳

**验收标准**:
- [ ] 单例模式实现
- [ ] 初始化至少20条资产数据
- [ ] 模拟200-500ms网络延迟
- [ ] 模拟5%网络错误率
- [ ] 支持分类筛选（category参数）
- [ ] getAssets()返回资产列表
- [ ] getAssetById()获取单条数据
- [ ] 包含单元测试

**交付物**:
- `frontend/lib/services/mock/mock_asset_service.dart`
- `test/services/mock/mock_asset_service_test.dart`

**数据模型**:
```dart
class AssetModel {
  final String id;
  final String name;             // 苏绣币
  final String description;      // 苏州传统工艺绣品资产数字化
  final String exchangeRate;     // 1苏绣币 = 1幅精选苏绣作品
  final String price;            // 3,500.00
  final String change;           // +12.5%
  final bool isUp;               // true
  final String imageUrl;         // SVG图片路径
}
```

**相关任务**: TASK-5.1, TREE_PLAN 1.7.4

---

### 功能点 1.9: AssetProvider状态管理 ⏳

**验收标准**:
- [ ] 继承ChangeNotifier
- [ ] 管理assets列表、isLoading、error状态
- [ ] fetchAssets()方法加载数据
- [ ] refreshAssets()方法刷新数据
- [ ] 完善错误处理（NetworkException, DataException）
- [ ] 正确的notifyListeners()调用时机
- [ ] 包含单元测试验证状态转换

**交付物**:
- `frontend/lib/providers/asset_provider.dart`
- `test/providers/asset_provider_test.dart`

**相关任务**: TASK-6.1 (参考ActivityProvider模式)

---

### 功能点 1.10: 非遗资产兑换列表 ⏳

**验收标准**:
- [ ] 使用AssetCard组件
- [ ] 列表渲染所有资产
- [ ] 分类筛选功能正常
- [ ] 点击卡片跳转详情
- [ ] 点击兑换按钮弹出Dialog
- [ ] 下拉刷新功能
- [ ] 加载/错误/空状态处理

**交付物**:
- AssetList组件（在AssetMarketScreen中）

**相关任务**: TREE_PLAN 1.7.2

---

### 功能点 1.11: 兑换Dialog弹窗 ⏳

**验收标准**:
- [ ] Dialog弹窗显示
- [ ] 显示资产图片和信息
- [ ] 数量输入框
- [ ] 当前价格显示
- [ ] 确认/取消按钮
- [ ] 成功提示SnackBar

**交付物**:
- ExchangeDialog组件（在AssetMarketScreen中）

**相关任务**: TREE_PLAN 1.7.3

---

### 功能点 1.12-1.18: 其他首页优化功能点 ⏳

包括但不限于：
- RefreshIndicator下拉刷新
- 错误重试机制
- 骨架屏加载动画
- 空状态优化
- 图片懒加载
- 列表滚动性能优化（60fps）

**相关任务**: requirements.md US-2.1, US-2.2

---

## 🔄 模块2: Tab 1 - 交易 (9个功能点)

**目标**: 完成交易功能，包括现货交易、NFT交易、交易历史
**预计时间**: 3-4天
**依赖**: 模块0完成

### 交易页面结构

```
TradeScreen
├── TabBar (3个Tab)
│   ├── Tab 1: 现货交易
│   ├── Tab 2: NFT交易
│   └── Tab 3: 交易历史
└── TabBarView
    ├── SpotTradeScreen
    ├── NftTradeScreen
    └── TransactionHistoryScreen
```

---

### 功能点 2.1: TradeScreen框架 ⏳

**验收标准**:
- [ ] TabController管理3个Tab
- [ ] AppBar标题"交易"
- [ ] TabBar显示：现货交易/NFT交易/交易历史
- [ ] TabBarView切换流畅
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/screens/tabs/trade_screen.dart`
- `test/screens/tabs/trade_screen_test.dart`

**相关任务**: TREE_PLAN 2.1.1

---

### 功能点 2.2: 现货交易页面 ⏳

**验收标准**:
- [ ] 交易对选择Dropdown（苏绣币/USDT等）
- [ ] 买入/卖出切换Tab
- [ ] 价格输入框
- [ ] 数量输入框
- [ ] 下单按钮（买入绿色/卖出红色）
- [ ] 当前委托列表
- [ ] Mock交易数据

**交付物**:
- `frontend/lib/screens/modules/trade/spot_trade_screen.dart`

**相关任务**: TREE_PLAN 2.1.2

---

### 功能点 2.3: NFT交易页面 ⏳

**验收标准**:
- [ ] GridView 2列布局
- [ ] 使用NftCard组件
- [ ] 点击查看NFT详情
- [ ] Mock NFT数据（20+条）
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/screens/modules/trade/nft_trade_screen.dart`

**相关任务**: TREE_PLAN 2.2.1

---

### 功能点 2.4: 交易历史页面 ⏳

**验收标准**:
- [ ] 交易记录列表
- [ ] 买入/卖出标识（上/下箭头）
- [ ] 交易对和数量
- [ ] 时间和金额
- [ ] Mock交易记录

**交付物**:
- `frontend/lib/screens/modules/trade/transaction_history_screen.dart`

**相关任务**: TREE_PLAN 2.3.1

---

### 功能点 2.5-2.9: Mock服务和Provider ⏳

- [ ] MockTradeService: 交易数据Mock服务
- [ ] MockNftService: NFT数据Mock服务
- [ ] TradeProvider: 交易状态管理
- [ ] NftProvider: NFT状态管理
- [ ] 单元测试覆盖

**交付物**:
- `frontend/lib/services/mock/mock_trade_service.dart`
- `frontend/lib/services/mock/mock_nft_service.dart`
- `frontend/lib/providers/trade_provider.dart`
- `frontend/lib/providers/nft_provider.dart`
- 对应测试文件

**相关任务**: requirements.md US-3系列

---

## 💰 模块3: Tab 2 - 资产/钱包 (7个功能点)

**目标**: 完成资产总览、NFT收藏、质押、交易记录
**预计时间**: 3-4天
**依赖**: 模块0、模块2部分组件

### 钱包页面结构

```
WalletScreen
├── 资产总览卡片 (渐变背景)
│   ├── 总资产 (USDT)
│   ├── 可用余额
│   └── 冻结资产
├── 快捷操作按钮 (充值/提现/转账/收款)
├── TabBar (3个Tab)
│   ├── NFT收藏
│   ├── 质押挖矿
│   └── 交易记录
└── TabBarView
```

---

### 功能点 3.1: WalletScreen框架和资产总览 ⏳

**验收标准**:
- [ ] 资产总览卡片渐变背景
- [ ] 总资产/可用/冻结显示
- [ ] 4个快捷操作按钮
- [ ] TabController管理3个Tab
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/screens/tabs/wallet_screen.dart`

**相关任务**: TREE_PLAN 3.1.1

---

### 功能点 3.2: NFT收藏页面 ⏳

**验收标准**:
- [ ] GridView 2列布局
- [ ] 复用NftCard组件
- [ ] 显示"已拥有"标识
- [ ] 点击查看详情
- [ ] Mock用户NFT数据

**交付物**:
- `frontend/lib/screens/modules/wallet/nft_collection_screen.dart`

**相关任务**: TREE_PLAN 3.2.1

---

### 功能点 3.3: 质押挖矿页面 ⏳

**验收标准**:
- [ ] 质押总览（质押总额/累计收益）
- [ ] 质押池列表
- [ ] 每个池显示：名称/APY/锁定期
- [ ] 立即质押按钮
- [ ] Mock质押数据

**交付物**:
- `frontend/lib/screens/modules/wallet/staking_screen.dart`
- `frontend/lib/services/mock/mock_staking_service.dart`

**相关任务**: TREE_PLAN 3.3.1

---

### 功能点 3.4-3.7: Mock服务和Provider ⏳

- [ ] MockWalletService: 钱包数据Mock服务
- [ ] WalletProvider: 资产状态管理
- [ ] 充值/提现/转账/收款Dialog（UI占位）
- [ ] 单元测试覆盖

**交付物**:
- `frontend/lib/services/mock/mock_wallet_service.dart`
- `frontend/lib/providers/wallet_provider.dart`
- 对应测试文件

**相关任务**: requirements.md 资产模块需求

---

## 👤 模块4: Tab 3 - 我的 (5个功能点)

**目标**: 完成个人中心、功能菜单、设置页面
**预计时间**: 2-3天
**依赖**: 模块0完成

### 个人中心结构

```
ProfileScreen
├── 用户信息卡片
│   ├── 头像 (圆形)
│   ├── 昵称
│   ├── 用户ID
│   └── 编辑按钮
└── 功能菜单列表
    ├── 我的NFT
    ├── 我的订单
    ├── 账户安全
    ├── 身份认证
    ├── 帮助中心
    ├── 关于我们
    └── 设置
```

---

### 功能点 4.1: ProfileScreen个人信息 ⏳

**验收标准**:
- [ ] 用户头像（圆形，使用占位头像服务）
- [ ] 昵称和用户ID显示
- [ ] 编辑按钮
- [ ] 7个功能菜单项
- [ ] 点击跳转正常
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/screens/tabs/profile_screen.dart`

**相关任务**: TREE_PLAN 4.1, TASK-10.1

---

### 功能点 4.2: SettingsScreen设置页面 ⏳

**验收标准**:
- [ ] 主题模式切换（跟随系统/亮色/暗色）
- [ ] 使用Consumer<AppProvider>
- [ ] RadioListTile选择主题
- [ ] 切换实时生效
- [ ] 主题持久化保存
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/screens/settings_screen.dart`

**相关任务**: TASK-10.2, TASK-2.2

---

### 功能点 4.3-4.5: 其他个人中心功能 ⏳

- [ ] EditProfileScreen: 编辑资料页面（头像/昵称/简介）
- [ ] 我的NFT/订单等页面（占位或简单实现）
- [ ] Mock用户数据服务

**交付物**:
- `frontend/lib/screens/edit_profile_screen.dart`
- `frontend/lib/services/mock/mock_user_service.dart`

**相关任务**: requirements.md US-7.1

---

## 🔗 模块5: 上链功能模块 (7个功能点)

**目标**: 完成非遗数字化上链流程
**预计时间**: 3-4天
**依赖**: 模块0完成

### 上链流程

```
Step 1: 非遗数字化 (填写资料)
  ├── 作品名称
  ├── 作品描述
  ├── 作品分类
  ├── 上传图片
  └── 下一步
     ↓
Step 2: AI鉴定评估
  ├── AI分析中...
  ├── 文化价值评分
  ├── 艺术价值评分
  └── 总评分
     ↓
Step 3: 数字证书
  ├── 证书预览
  ├── 元数据信息
  └── 确认上链
     ↓
Step 4: 上链完成
  ├── 交易Hash
  ├── TokenID
  └── 查看详情
```

---

### 功能点 5.1: 非遗数字化表单 ⏳

**验收标准**:
- [ ] 表单验证（作品名称必填）
- [ ] 作品信息输入框
- [ ] 分类Dropdown选择
- [ ] 图片上传功能（最多9张）
- [ ] 下一步按钮跳转

**交付物**:
- `frontend/lib/screens/modules/onchain/digitization_screen.dart`

**相关任务**: TREE_PLAN 5.1

---

### 功能点 5.2: AI鉴定评估页面 ⏳

**验收标准**:
- [ ] AI分析Loading动画（3秒）
- [ ] 文化价值评分显示
- [ ] 艺术价值评分显示
- [ ] 综合评分显示（高亮）
- [ ] 下一步按钮跳转

**交付物**:
- `frontend/lib/screens/modules/onchain/ai_evaluation_screen.dart`

**相关任务**: TREE_PLAN 5.2

---

### 功能点 5.3: 数字证书和上链 ⏳

**验收标准**:
- [ ] 证书预览组件
- [ ] 上链费用显示
- [ ] 确认上链按钮
- [ ] 上链中Loading（3秒）
- [ ] 跳转到完成页面

**交付物**:
- `frontend/lib/screens/modules/onchain/certificate_screen.dart`
- `frontend/lib/screens/modules/onchain/onchain_complete_screen.dart`

**相关任务**: TREE_PLAN 5.3

---

### 功能点 5.4-5.7: Mock服务和路由 ⏳

- [ ] MockOnchainService: 上链流程Mock服务
- [ ] 路由配置：/digitization, /ai-evaluation, /certificate, /onchain-complete
- [ ] 数据模型：OnchainWork, EvaluationResult, Certificate
- [ ] 单元测试覆盖

**交付物**:
- `frontend/lib/services/mock/mock_onchain_service.dart`
- 路由配置更新

**相关任务**: requirements.md 上链功能需求

---

## 💰 模块6: 基金功能模块 (4个功能点)

**目标**: HRC传承基金和慈善捐赠
**预计时间**: 2-3天
**依赖**: 模块0完成

---

### 功能点 6.1: HRC传承基金页面 ⏳

**验收标准**:
- [ ] 基金总额显示（渐变背景）
- [ ] 资助项目数/受益传承人统计
- [ ] 资助项目列表
- [ ] 项目详情卡片
- [ ] Mock基金数据

**交付物**:
- `frontend/lib/screens/modules/foundation/hrc_foundation_screen.dart`
- `frontend/lib/services/mock/mock_foundation_service.dart`

**相关任务**: TREE_PLAN 6.1

---

### 功能点 6.2: 慈善捐赠页面 ⏳

**验收标准**:
- [ ] 预设金额选择（50/100/200/500）
- [ ] 自定义金额输入
- [ ] 立即捐赠按钮
- [ ] 捐赠成功提示

**交付物**:
- `frontend/lib/screens/modules/foundation/charity_screen.dart`

**相关任务**: TREE_PLAN 6.2

---

### 功能点 6.3-6.4: 路由和数据模型 ⏳

- [ ] 路由配置：/foundation, /charity
- [ ] 数据模型：FoundationProject, DonationRecord
- [ ] Mock捐赠记录数据

**相关任务**: requirements.md 基金功能需求

---

## 🏛️ 模块7: 大厅功能模块 (5个功能点)

**目标**: 非遗展览大厅、文化展览
**预计时间**: 2-3天
**依赖**: 模块0完成

---

### 功能点 7.1: ExhibitionCard展览卡片 ⏳

**验收标准**:
- [ ] 横向布局（图片左，信息右）
- [ ] 展览封面图（120x120）
- [ ] 展览名称（2行省略）
- [ ] 场馆和展期信息
- [ ] 包含Widget测试

**交付物**:
- `frontend/lib/widgets/cards/exhibition_card.dart`

**相关任务**: TREE_PLAN 7.1.2

---

### 功能点 7.2: 展览列表页面 ⏳

**验收标准**:
- [ ] ListView展览列表
- [ ] 使用ExhibitionCard组件
- [ ] 点击查看详情
- [ ] Mock展览数据（10+条）
- [ ] 下拉刷新

**交付物**:
- `frontend/lib/screens/modules/exhibition/heritage_exhibition_screen.dart`

**相关任务**: TREE_PLAN 7.1.1

---

### 功能点 7.3: 展览详情页面 ⏳

**验收标准**:
- [ ] SliverAppBar大图（expandedHeight: 250）
- [ ] 展览详细信息
- [ ] 展品网格预览（3列）
- [ ] 预约参观按钮
- [ ] 分享按钮

**交付物**:
- `frontend/lib/screens/modules/exhibition/exhibition_detail_screen.dart`

**相关任务**: TREE_PLAN 7.2

---

### 功能点 7.4-7.5: Mock服务和路由 ⏳

- [ ] MockExhibitionService: 展览数据Mock服务
- [ ] ExhibitionProvider: 展览状态管理
- [ ] 路由配置：/exhibition, /exhibition/:id
- [ ] 数据模型：ExhibitionModel
- [ ] 单元测试覆盖

**交付物**:
- `frontend/lib/services/mock/mock_exhibition_service.dart`
- `frontend/lib/providers/exhibition_provider.dart`

**相关任务**: TASK-5.2, TASK-6.2

---

## 🎪 模块8: 活动功能模块 (4个功能点)

**目标**: 非遗活动列表和详情
**预计时间**: 2-3天
**依赖**: 模块0完成（ActivityCard已在模块0实现）

---

### 功能点 8.1: 活动列表页面 ⏳

**验收标准**:
- [ ] ListView活动列表
- [ ] 复用ActivityCard组件（已在模块0实现）
- [ ] 点击查看详情
- [ ] Mock活动数据（20+条）
- [ ] 下拉刷新

**交付物**:
- `frontend/lib/screens/modules/activity/heritage_activities_screen.dart`

**相关任务**: TREE_PLAN 8.1

---

### 功能点 8.2: 活动详情页面 ⏳

**验收标准**:
- [ ] SliverAppBar大图
- [ ] 活动信息卡片（时间/地点/人数）
- [ ] 活动详细介绍
- [ ] 立即报名按钮
- [ ] 分享功能

**交付物**:
- `frontend/lib/screens/modules/activity/activity_detail_screen.dart`

**相关任务**: TREE_PLAN 8.2

---

### 功能点 8.3-8.4: Mock服务和路由 ⏳

- [ ] MockActivityService: 活动数据Mock服务
- [ ] ActivityProvider: 活动状态管理
- [ ] 路由配置：/activity, /activity/:id
- [ ] 数据模型：ActivityModel
- [ ] 单元测试覆盖

**交付物**:
- `frontend/lib/services/mock/mock_activity_service.dart`
- `frontend/lib/providers/activity_provider.dart`

**相关任务**: TASK-5.1, TASK-6.1

---

## 🧪 模块9: 测试和优化 (3个功能点)

**目标**: 完整测试、性能优化、文档完善
**预计时间**: 2-3天
**依赖**: 所有功能模块完成

---

### 功能点 9.1: 集成测试 ⏳

**验收标准**:
- [ ] 完整用户流程测试（启动→首页→活动→详情）
- [ ] 底部导航全部页面测试
- [ ] 主题切换测试
- [ ] 下拉刷新测试
- [ ] 10+个集成测试用例全部通过

**交付物**:
- `test/integration/app_test.dart`
- `test/integration/sprint1_test.dart`
- `test/integration/sprint2_test.dart`

**相关任务**: TASK-11.1

---

### 功能点 9.2: 性能优化验证 ⏳

**验收标准**:
- [ ] 首屏加载时间 < 1.5秒
- [ ] 列表滚动帧率 ≥ 55fps
- [ ] 图片懒加载验证
- [ ] Provider Selector优化
- [ ] 无内存泄漏
- [ ] 生成性能测试报告

**交付物**:
- `test/performance/performance_test.dart`
- 性能测试报告

**相关任务**: TASK-11.2

---

### 功能点 9.3: 文档完善 ⏳

**验收标准**:
- [ ] README.md包含项目简介和快速开始
- [ ] README.md包含目录结构说明
- [ ] DEVELOPMENT.md包含开发环境配置
- [ ] DEVELOPMENT.md包含代码规范和测试指南
- [ ] 从app/复用代码的说明文档

**交付物**:
- `frontend/README.md`
- `frontend/DEVELOPMENT.md`

**相关任务**: TASK-11.4

---

## 📋 快速开发检查清单

### 每日开发流程
```bash
# 1. 启动开发服务器
flutter run

# 2. 开发功能点 (参考本文档)

# 3. 运行相关测试
flutter test test/widgets/xxx_test.dart

# 4. Lint检查
flutter analyze

# 5. 代码格式化
flutter format lib/

# 6. Git提交
git add .
git commit -m "feat: 实现XXX功能 (功能点X.Y)"
```

### 验收检查
每个功能点完成后，确保：
- ✅ 验收标准全部满足
- ✅ Widget测试通过（如适用）
- ✅ 无Lint警告
- ✅ 代码格式化完成
- ✅ Git提交记录清晰

---

## 📊 质量指标

| 指标 | 目标 | 当前 | 状态 |
|------|------|------|------|
| **单元测试覆盖率** | ≥80% | 0% | ⏳ |
| **Widget测试覆盖率** | ≥60% | 0% | ⏳ |
| **集成测试数量** | ≥10个 | 0 | ⏳ |
| **Lint警告数量** | 0 | 0 | ✅ |
| **首屏加载时间** | <1.5s | - | ⏳ |
| **列表滚动帧率** | ≥55fps | - | ⏳ |

---

## 🔗 相关文档链接

- **需求文档**: [requirements.md](./requirements.md) - 完整功能需求和验收标准
- **技术设计**: [design.md](./design.md) - 架构设计和技术方案
- **任务分解**: [tasks.md](./tasks.md) - 详细任务分解和实现指南
- **Sprint计划**: [DEVELOPMENT_PLAN.md](./DEVELOPMENT_PLAN.md) - 2周迭代开发计划
- **树状计划**: [TREE_PLAN.md](./TREE_PLAN.md) - 树状分层开发计划（最详细）

---

**最后更新**: 2025-10-01
**维护人**: HRC Frontend Team
