# HRC非遗通 - 树状分层开发计划

> **项目**: HRC非遗通平台前端UI优化
> **组织方式**: 树状分层 - 大模块 > 中模块 > 小功能点
> **开发周期**: 20-25天
> **开始日期**: 2025-10-01

---

## 📱 应用架构树

```
HRC非遗通App
├── 🏗️ Module 0: 基础设施层 (3-4天)
│   ├── 0.1 项目初始化
│   ├── 0.2 主题系统
│   ├── 0.3 通用组件库
│   └── 0.4 底部导航框架
│
├── 🏠 Module 1: Tab 0 - 首页(非遗资产市场) (5-6天)
│   ├── 1.1 页面框架
│   ├── 1.2 Banner轮播图
│   ├── 1.3 平台统计数据
│   ├── 1.4 功能模块入口
│   │   ├── 1.4.1 上链功能入口
│   │   ├── 1.4.2 基金功能入口
│   │   ├── 1.4.3 大厅功能入口
│   │   └── 1.4.4 活动功能入口
│   ├── 1.5 消息公告横幅
│   ├── 1.6 搜索和分类筛选
│   └── 1.7 非遗资产兑换列表
│
├── 🔄 Module 2: Tab 1 - 交易 (3-4天)
│   ├── 2.1 现货交易
│   ├── 2.2 NFT交易
│   └── 2.3 交易历史
│
├── 💰 Module 3: Tab 2 - 资产/钱包 (3-4天)
│   ├── 3.1 资产总览
│   ├── 3.2 NFT收藏
│   ├── 3.3 质押挖矿
│   └── 3.4 交易记录
│
├── 👤 Module 4: Tab 3 - 我的 (2-3天)
│   ├── 4.1 个人信息
│   ├── 4.2 功能菜单
│   └── 4.3 设置页面
│
├── 🔗 Module 5: 上链功能模块 (3-4天)
│   ├── 5.1 非遗数字化
│   ├── 5.2 AI鉴定评估
│   ├── 5.3 数字证书
│   └── 5.4 上链完成
│
├── 💰 Module 6: 基金功能模块 (2-3天)
│   ├── 6.1 HRC传承基金
│   └── 6.2 慈善捐赠
│
├── 🏛️ Module 7: 大厅功能模块 (2-3天)
│   ├── 7.1 非遗展览大厅
│   ├── 7.2 文化展览
│   └── 7.3 展览详情
│
├── 🎪 Module 8: 活动功能模块 (2-3天)
│   ├── 8.1 非遗活动列表
│   ├── 8.2 活动详情
│   └── 8.3 用户参与
│
└── 🧪 Module 9: 测试和优化 (2-3天)
    ├── 9.1 集成测试
    ├── 9.2 性能优化
    └── 9.3 文档完善
```

---

## 🏗️ Module 0: 基础设施层 (3-4天)

**目标**: 搭建所有模块依赖的基础框架和通用组件

### 📦 0.1 项目初始化 (Day 1)

#### 0.1.1 创建frontend/目录结构
```
frontend/
├── lib/
│   ├── main.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── theme_colors.dart
│   ├── widgets/
│   │   ├── common/              # 通用组件
│   │   │   ├── loading_widget.dart
│   │   │   ├── error_widget.dart
│   │   │   └── app_image.dart
│   │   ├── cards/               # 卡片组件
│   │   │   ├── asset_card.dart
│   │   │   ├── nft_card.dart
│   │   │   └── activity_card.dart
│   │   └── dialogs/             # 对话框
│   ├── screens/
│   │   ├── tabs/                # 4个Tab主页面
│   │   │   ├── asset_market_screen.dart
│   │   │   ├── trade_screen.dart
│   │   │   ├── wallet_screen.dart
│   │   │   └── profile_screen.dart
│   │   ├── modules/             # 功能模块页面
│   │   │   ├── onchain/
│   │   │   ├── foundation/
│   │   │   ├── exhibition/
│   │   │   └── activity/
│   │   └── details/             # 详情页
│   ├── providers/
│   │   ├── app_provider.dart
│   │   ├── asset_provider.dart
│   │   ├── trade_provider.dart
│   │   └── wallet_provider.dart
│   ├── services/
│   │   └── mock/
│   │       ├── mock_asset_service.dart
│   │       ├── mock_trade_service.dart
│   │       ├── mock_nft_service.dart
│   │       └── mock_wallet_service.dart
│   └── models/
│       ├── asset_model.dart
│       ├── nft_model.dart
│       └── trade_model.dart
└── test/
    ├── unit/
    ├── widget/
    └── integration/
```

**功能点**:
- [ ] 创建完整目录结构
- [ ] 配置pubspec.yaml依赖
- [ ] 配置app包路径引用: `app: path: ../app`
- [ ] 运行flutter pub get验证

**验收**: `flutter pub get`成功，目录结构完整

---

#### 0.1.2 依赖配置
```yaml
dependencies:
  flutter:
    sdk: flutter

  # 状态管理
  provider: ^6.1.2

  # 网络和图片
  cached_network_image: ^3.3.1
  flutter_svg: ^2.0.9

  # 本地存储
  shared_preferences: ^2.2.2

  # UI组件
  shimmer: ^3.0.0

  # 工具
  intl: ^0.18.1

  # 引用app/包
  app:
    path: ../app
```

**验收**: 所有依赖安装成功

---

### 🎨 0.2 主题系统 (Day 2)

#### 0.2.1 复用app/主题色系
**文件**: `frontend/lib/theme/theme_colors.dart`

```dart
// 直接从app/导入颜色定义
import 'package:app/utils/theme_colors.dart';

// 或者复制定义
class ThemeColors {
  static const Color primary = Color(0xFF1890FF);      // 主色调 - 蓝色
  static const Color secondary = Color(0xFF52C41A);    // 辅助色 - 绿色
  static const Color accent = Color(0xFFFA8C16);       // 强调色 - 橙色
  static const Color warning = Color(0xFFFAAD14);      // 警告色 - 黄色
  static const Color error = Color(0xFFFF4D4F);        // 错误色 - 红色
  static const Color success = Color(0xFF52C41A);      // 成功色 - 绿色
  static const Color info = Color(0xFF1890FF);         // 信息色 - 蓝色

  // 文本颜色
  static const Color textPrimary = Color(0xFF262626);
  static const Color textSecondary = Color(0xFF595959);
  static const Color textTertiary = Color(0xFF8C8C8C);

  // 背景颜色
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD9D9D9);
}
```

**功能点**:
- [ ] 复用app/的颜色定义
- [ ] 支持亮色/暗色主题
- [ ] 创建Material Design 3主题配置

---

#### 0.2.2 Material Design 3主题配置
**文件**: `frontend/lib/theme/app_theme.dart`

```dart
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ThemeColors.primary,
      brightness: Brightness.light,
    ),

    // 文本主题
    textTheme: const TextTheme(
      displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
      titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16),
      bodyMedium: TextStyle(fontSize: 14),
      bodySmall: TextStyle(fontSize: 12),
    ),

    // 卡片主题
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // AppBar主题
    appBarTheme: AppBarTheme(
      elevation: 0,
      centerTitle: true,
      backgroundColor: ThemeColors.primary,
      foregroundColor: Colors.white,
    ),

    // 底部导航栏主题
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      selectedItemColor: ThemeColors.primary,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: ThemeColors.primary,
      brightness: Brightness.dark,
    ),
    // ... 暗色主题配置
  );
}
```

**功能点**:
- [ ] 亮色主题完整配置
- [ ] 暗色主题完整配置
- [ ] 所有组件主题统一

**验收**: 主题切换正常，所有组件样式统一

---

#### 0.2.3 AppProvider主题管理
**文件**: `frontend/lib/providers/app_provider.dart`

```dart
class AppProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> changeTheme(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', mode.toString());
    notifyListeners();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('theme_mode');
    if (saved != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (e) => e.toString() == saved,
        orElse: () => ThemeMode.system,
      );
      notifyListeners();
    }
  }
}
```

**功能点**:
- [ ] ThemeMode状态管理
- [ ] SharedPreferences持久化
- [ ] 应用启动加载主题

**验收**: 主题切换持久化，重启应用保持选择

---

### 🧩 0.3 通用组件库 (Day 3)

#### 0.3.1 LoadingWidget - 加载组件
**文件**: `frontend/lib/widgets/common/loading_widget.dart`

```dart
class LoadingWidget extends StatelessWidget {
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
          if (message != null) ...[
            SizedBox(height: 16),
            Text(message!, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] CircularProgressIndicator
- [ ] 可选加载文案
- [ ] 主题适配

**测试**: `test/widgets/common/loading_widget_test.dart`

---

#### 0.3.2 ErrorWidget - 错误组件
**文件**: `frontend/lib/widgets/common/error_widget.dart`

```dart
enum ErrorType { network, server, empty }

class AppErrorWidget extends StatelessWidget {
  final ErrorType type;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_getIcon(), size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(_getMessage(), textAlign: TextAlign.center),
          if (onRetry != null) ...[
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              child: Text('重试'),
            ),
          ],
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] 网络错误状态
- [ ] 服务器错误状态
- [ ] 空数据状态
- [ ] 重试按钮

**测试**: `test/widgets/common/error_widget_test.dart`

---

#### 0.3.3 AppImage - 图片加载组件
**文件**: `frontend/lib/widgets/common/app_image.dart`

```dart
class AppImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool isSvg;

  @override
  Widget build(BuildContext context) {
    if (isSvg) {
      return SvgPicture.asset(
        imageUrl,
        width: width,
        height: height,
        fit: fit,
        placeholderBuilder: (context) => ShimmerPlaceholder(
          width: width,
          height: height,
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => ShimmerPlaceholder(
        width: width,
        height: height,
      ),
      errorWidget: (context, url, error) => ErrorPlaceholder(
        width: width,
        height: height,
      ),
    );
  }
}
```

**功能点**:
- [ ] 支持SVG和网络图片
- [ ] Shimmer占位符
- [ ] 错误占位图
- [ ] 内存缓存优化

**测试**: `test/widgets/common/app_image_test.dart`

---

### 🧭 0.4 底部导航框架 (Day 4)

#### 0.4.1 底部导航栏
**文件**: `frontend/lib/screens/home_screen.dart`

```dart
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    AssetMarketScreen(),    // Tab 0: 首页(非遗资产市场)
    TradeScreen(),          // Tab 1: 交易
    WalletScreen(),         // Tab 2: 资产/钱包
    ProfileScreen(),        // Tab 3: 我的
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: ThemeColors.primary,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: '首页',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.swap_vert),
            label: '交易',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.wallet),
            label: '资产',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] 4个BottomNavigationBarItem
- [ ] IndexedStack保持页面状态(可选)
- [ ] 页面切换流畅

**测试**: `test/screens/home_screen_test.dart`

---

**Module 0 里程碑验收**:
```bash
✓ 项目结构完整
✓ 主题系统可用(亮色/暗色)
✓ 3个通用组件完成
✓ 底部导航4个Tab可切换
✓ 测试覆盖率 ≥70%
```

---

## 🏠 Module 1: Tab 0 - 首页(非遗资产市场) (5-6天)

**目标**: 完成首页所有功能，包括Banner、统计、功能入口、资产列表

### 📐 首页完整布局
```
AssetMarketScreen (首页)
├── AppBar
│   ├── 标题: "非遗资产市场"
│   ├── 搜索按钮
│   └── 通知按钮
├── Body (ScrollView)
│   ├── 1.2 Banner轮播图
│   ├── 1.3 平台统计数据
│   ├── 1.4 功能模块入口 (4个按钮)
│   │   ├── 上链
│   │   ├── 基金
│   │   ├── 大厅
│   │   └── 活动
│   ├── 1.5 消息公告横幅
│   ├── 1.6 搜索和分类筛选
│   │   ├── 搜索框
│   │   └── 分类Chips (全部/苏绣/古琴/木雕/陶瓷)
│   └── 1.7 资产兑换列表
│       ├── AssetCard 1 (苏绣币)
│       ├── AssetCard 2 (古琴币)
│       ├── AssetCard 3 (木雕币)
│       ├── AssetCard 4 (剪纸币)
│       └── AssetCard 5 (陶瓷币)
```

---

### 1.1 页面框架 (Day 5上午)

#### 1.1.1 AssetMarketScreen基础结构
**文件**: `frontend/lib/screens/tabs/asset_market_screen.dart`

```dart
class AssetMarketScreen extends StatefulWidget {
  @override
  _AssetMarketScreenState createState() => _AssetMarketScreenState();
}

class _AssetMarketScreenState extends State<AssetMarketScreen> {
  String _selectedCategory = '全部资产';
  List<Map<String, dynamic>> _assets = [];

  @override
  void initState() {
    super.initState();
    _loadAssets();
  }

  Future<void> _loadAssets() async {
    // 从MockAssetService加载数据
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildBannerCarousel(),
              _buildStatisticsSection(),
              _buildModuleEntries(),
              _buildAnnouncementBanner(),
              _buildSearchBar(),
              _buildCategoryChips(),
              _buildAssetList(),
            ],
          ),
        ),
      ),
    );
  }
}
```

**功能点**:
- [ ] Scaffold + AppBar结构
- [ ] SingleChildScrollView布局
- [ ] 状态管理(_selectedCategory)
- [ ] 数据加载逻辑

---

#### 1.1.2 AppBar组件
```dart
AppBar _buildAppBar() {
  return AppBar(
    title: const Text('非遗资产市场'),
    backgroundColor: ThemeColors.primary,
    centerTitle: true,
    actions: [
      IconButton(
        icon: const Icon(Icons.search),
        onPressed: () {
          // 跳转搜索页面
        },
      ),
      IconButton(
        icon: const Icon(Icons.notifications),
        onPressed: () {
          // 跳转通知页面
        },
      ),
    ],
  );
}
```

**功能点**:
- [ ] 标题居中
- [ ] 搜索按钮
- [ ] 通知按钮
- [ ] 主题适配

---

### 1.2 Banner轮播图 (Day 5下午)

#### 1.2.1 BannerCarousel组件
**文件**: `frontend/lib/widgets/banner_carousel.dart`

```dart
class BannerCarousel extends StatefulWidget {
  final List<BannerItem> banners;

  @override
  _BannerCarouselState createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  PageController _controller = PageController();
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(Duration(seconds: 5), (timer) {
      if (_controller.page != null) {
        int nextPage = (_controller.page!.toInt() + 1) % widget.banners.length;
        _controller.animateToPage(
          nextPage,
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            PageView.builder(
              controller: _controller,
              onPageChanged: (index) {
                setState(() => _currentIndex = index);
              },
              itemCount: widget.banners.length,
              itemBuilder: (context, index) {
                return _buildBannerItem(widget.banners[index]);
              },
            ),
            // 页码指示器
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.banners.length,
                  (index) => Container(
                    width: 8,
                    height: 8,
                    margin: EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index == _currentIndex
                          ? ThemeColors.primary
                          : Colors.white.withOpacity(0.5),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**功能点**:
- [ ] PageView轮播
- [ ] 自动播放(5秒间隔)
- [ ] 手动滑动
- [ ] 页码指示器
- [ ] 渐变遮罩层
- [ ] SVG图片支持

**数据模型**:
```dart
class BannerItem {
  final String url;         // 图片URL (SVG或PNG)
  final String title;       // 标题
  final String description; // 描述
}
```

**测试**: `test/widgets/banner_carousel_test.dart`

---

### 1.3 平台统计数据 (Day 6上午)

#### 1.3.1 StatisticsSection组件
```dart
Widget _buildStatisticsSection() {
  return Container(
    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    padding: EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 10,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      children: [
        Row(
          children: [
            Icon(Icons.trending_up, color: ThemeColors.primary),
            SizedBox(width: 8),
            Text(
              '平台数据',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard('1,234', '注册用户', Icons.people)),
            Expanded(child: _buildStatCard('567', '非遗作品', Icons.palette)),
            Expanded(child: _buildStatCard('89', '传承人', Icons.person_pin)),
            Expanded(child: _buildStatCard('¥2.3M', '交易总额', Icons.monetization_on)),
          ],
        ),
      ],
    ),
  );
}

Widget _buildStatCard(String value, String label, IconData icon) {
  return Column(
    children: [
      Icon(icon, size: 24, color: ThemeColors.primary),
      SizedBox(height: 8),
      Text(
        value,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 4),
      Text(
        label,
        style: TextStyle(fontSize: 12, color: Colors.grey),
      ),
    ],
  );
}
```

**功能点**:
- [ ] 4个统计卡片
- [ ] 图标 + 数值 + 标签
- [ ] 卡片阴影效果
- [ ] 动态数据(Mock)

**数据来源**: MockPlatformService (新增)

---

### 1.4 功能模块入口 (Day 6下午)

#### 1.4.1 ModuleEntries组件
```dart
Widget _buildModuleEntries() {
  return Container(
    padding: EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '功能服务',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildModuleButton('上链', Icons.link, 0, _goToOnchain)),
            SizedBox(width: 8),
            Expanded(child: _buildModuleButton('基金', Icons.trending_up, 1, _goToFoundation)),
            SizedBox(width: 8),
            Expanded(child: _buildModuleButton('大厅', Icons.account_balance, 2, _goToExhibition)),
            SizedBox(width: 8),
            Expanded(child: _buildModuleButton('活动', Icons.event, 3, _goToActivity)),
          ],
        ),
      ],
    ),
  );
}

Widget _buildModuleButton(String title, IconData icon, int index, VoidCallback onTap) {
  final List<Color> colors = [
    ThemeColors.primary,
    ThemeColors.secondary,
    ThemeColors.accent,
    ThemeColors.warning,
  ];

  final color = colors[index];

  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: 80,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.12),
            color.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
```

**功能点**:
- [ ] 4个功能按钮
  - [ ] 🔗 上链 → 跳转非遗数字化页面
  - [ ] 💰 基金 → 跳转HRC传承基金页面
  - [ ] 🏛️ 大厅 → 跳转非遗展览大厅页面
  - [ ] 🎪 活动 → 跳转非遗活动页面
- [ ] 渐变背景
- [ ] 点击跳转路由

**跳转路由**:
```dart
void _goToOnchain() => Navigator.pushNamed(context, '/digitization');
void _goToFoundation() => Navigator.pushNamed(context, '/foundation');
void _goToExhibition() => Navigator.pushNamed(context, '/exhibition');
void _goToActivity() => Navigator.pushNamed(context, '/activity');
```

---

### 1.5 消息公告横幅 (Day 7上午)

#### 1.5.1 AnnouncementBanner组件
```dart
Widget _buildAnnouncementBanner() {
  return GestureDetector(
    onTap: _showAnnouncementDetail,
    child: Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ThemeColors.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ThemeColors.warning.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.volume_up, color: ThemeColors.warning, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              '非遗保护基金成立仪式将于6月15日在苏州举行，欢迎报名参加！',
              style: TextStyle(
                fontSize: 14,
                color: ThemeColors.warning,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.chevron_right, color: ThemeColors.warning, size: 16),
        ],
      ),
    ),
  );
}
```

**功能点**:
- [ ] 公告文本滚动/省略
- [ ] 点击查看详情Dialog
- [ ] 黄色主题
- [ ] 喇叭图标

---

### 1.6 搜索和分类筛选 (Day 7下午)

#### 1.6.1 搜索框
```dart
Widget _buildSearchBar() {
  return Padding(
    padding: EdgeInsets.all(16),
    child: Container(
      height: 44,
      decoration: BoxDecoration(
        color: Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: '搜索非遗资产',
          prefixIcon: Icon(Icons.search, size: 16, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        onChanged: (value) {
          // 搜索逻辑
        },
      ),
    ),
  );
}
```

**功能点**:
- [ ] TextField输入
- [ ] 实时搜索(debounce)
- [ ] 搜索图标

---

#### 1.6.2 分类Chips
```dart
Widget _buildCategoryChips() {
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _buildCategoryChip('全部资产'),
          _buildCategoryChip('苏绣'),
          _buildCategoryChip('古琴'),
          _buildCategoryChip('木雕'),
          _buildCategoryChip('陶瓷'),
          _buildCategoryChip('更多', isMore: true),
        ],
      ),
    ),
  );
}

Widget _buildCategoryChip(String label, {bool isMore = false}) {
  final isSelected = _selectedCategory == label && !isMore;
  return Padding(
    padding: EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected && !isMore) {
          setState(() => _selectedCategory = label);
        }
      },
      selectedColor: ThemeColors.primary,
      backgroundColor: Colors.grey[200],
    ),
  );
}
```

**功能点**:
- [ ] 横向滚动
- [ ] ChoiceChip选择
- [ ] 选中状态高亮
- [ ] 筛选更新列表

---

### 1.7 非遗资产兑换列表 (Day 8-9)

#### 1.7.1 AssetCard卡片组件
**文件**: `frontend/lib/widgets/cards/asset_card.dart`

```dart
class AssetCard extends StatelessWidget {
  final AssetModel asset;
  final VoidCallback? onTap;
  final VoidCallback? onExchange;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              // 资产图片
              Container(
                width: double.infinity,
                height: 120,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AppImage(
                    imageUrl: asset.imageUrl,
                    isSvg: true,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 12),

              // 资产信息
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    asset.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '¥${asset.price}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Text(
                asset.description,
                style: TextStyle(fontSize: 12, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 8),

              // 兑换率和涨跌幅
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    asset.exchangeRate,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: asset.isUp
                          ? ThemeColors.success.withOpacity(0.1)
                          : ThemeColors.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      asset.change,
                      style: TextStyle(
                        fontSize: 12,
                        color: asset.isUp ? ThemeColors.success : ThemeColors.error,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),

              // 兑换按钮
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onExchange,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ThemeColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text('兑换'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

**功能点**:
- [ ] SVG图片加载
- [ ] 资产名称和价格
- [ ] 描述文本(1行省略)
- [ ] 兑换率显示
- [ ] 涨跌幅标签(红/绿)
- [ ] 兑换按钮
- [ ] 点击跳转详情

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
  final String imageUrl;         // assets/images/nft/suzhou_embroidery.svg
}
```

**测试**: `test/widgets/cards/asset_card_test.dart`

---

#### 1.7.2 AssetList列表
```dart
Widget _buildAssetList() {
  final filteredAssets = _filteredAssets();

  return Column(
    children: filteredAssets.map((asset) {
      return AssetCard(
        asset: asset,
        onTap: () => _goToAssetDetail(asset),
        onExchange: () => _showExchangeDialog(asset),
      );
    }).toList(),
  );
}

List<AssetModel> _filteredAssets() {
  if (_selectedCategory == '全部资产') {
    return _assets;
  }
  return _assets.where((a) => a.name.contains(_selectedCategory)).toList();
}
```

**功能点**:
- [ ] 列表渲染
- [ ] 分类筛选
- [ ] 点击跳转详情
- [ ] 兑换弹窗

---

#### 1.7.3 兑换Dialog
```dart
void _showExchangeDialog(AssetModel asset) {
  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '兑换 ${asset.name}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 24),
              AppImage(
                imageUrl: asset.imageUrl,
                isSvg: true,
                width: 100,
                height: 100,
              ),
              SizedBox(height: 16),
              Text('当前价格: ¥${asset.price}'),
              SizedBox(height: 16),
              TextField(
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: '兑换数量',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text('取消'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _showSuccessSnackBar('${asset.name} 兑换成功');
                    },
                    child: Text('确认兑换'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
```

**功能点**:
- [ ] 弹窗显示
- [ ] 资产图片和信息
- [ ] 数量输入框
- [ ] 确认/取消按钮
- [ ] 成功提示SnackBar

---

#### 1.7.4 MockAssetService数据服务
**文件**: `frontend/lib/services/mock/mock_asset_service.dart`

```dart
class MockAssetService {
  static final MockAssetService _instance = MockAssetService._internal();
  factory MockAssetService() => _instance;
  MockAssetService._internal();

  final List<AssetModel> _assets = [];

  void initializeMockData() {
    if (_assets.isNotEmpty) return;

    _assets.addAll([
      AssetModel(
        id: '1',
        name: '苏绣币',
        description: '苏州传统工艺绣品资产数字化',
        exchangeRate: '1苏绣币 = 1幅精选苏绣作品',
        price: '3,500.00',
        change: '+12.5%',
        isUp: true,
        imageUrl: 'assets/images/nft/suzhou_embroidery.svg',
      ),
      AssetModel(
        id: '2',
        name: '古琴币',
        description: '中国传统民族乐器资产数字化',
        exchangeRate: '1古琴币 = 1把精品古琴',
        price: '2,800.00',
        change: '+8.3%',
        isUp: true,
        imageUrl: 'assets/images/nft/guqin_music.svg',
      ),
      // ... 至少20条数据
    ]);
  }

  Future<List<AssetModel>> getAssets({String? category}) async {
    await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(200)));

    if (Random().nextDouble() < 0.05) {
      throw NetworkException('网络连接失败');
    }

    if (category == null || category == '全部资产') {
      return List.from(_assets);
    }

    return _assets.where((a) => a.name.contains(category)).toList();
  }
}
```

**功能点**:
- [ ] 单例模式
- [ ] 20+条Mock数据
- [ ] 网络延迟模拟
- [ ] 5%错误率
- [ ] 分类筛选支持

**测试**: `test/services/mock/mock_asset_service_test.dart`

---

**Module 1 里程碑验收**:
```bash
# 功能验收
✓ Banner自动轮播
✓ 平台统计数据显示
✓ 4个功能入口可点击跳转
✓ 消息公告横幅
✓ 搜索框可输入
✓ 分类筛选正常
✓ 资产列表加载
✓ 兑换Dialog弹出

# 性能验收
✓ 首屏加载 < 1.5秒
✓ 列表滚动流畅

# 测试验收
flutter test test/screens/tabs/asset_market_screen_test.dart
flutter test test/widgets/cards/asset_card_test.dart
flutter test test/services/mock/mock_asset_service_test.dart
```

---

## 🔄 Module 2: Tab 1 - 交易 (3-4天)

**目标**: 完成交易功能，包括现货交易、NFT交易、交易历史

### 📐 交易页面布局
```
TradeScreen (交易)
├── TabBar
│   ├── Tab 1: 现货交易
│   ├── Tab 2: NFT交易
│   └── Tab 3: 交易历史
└── TabBarView
    ├── SpotTradeScreen (现货交易)
    │   ├── 交易对选择
    │   ├── K线图
    │   ├── 买入/卖出面板
    │   └── 当前委托/历史委托
    ├── NftTradeScreen (NFT交易)
    │   ├── NFT列表
    │   ├── NFT卡片
    │   └── 交易详情
    └── TransactionHistoryScreen (交易历史)
        └── 交易记录列表
```

### 2.1 现货交易 (Day 10-11)

#### 2.1.1 TradeScreen框架
**文件**: `frontend/lib/screens/tabs/trade_screen.dart`

```dart
class TradeScreen extends StatefulWidget {
  @override
  _TradeScreenState createState() => _TradeScreenState();
}

class _TradeScreenState extends State<TradeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('交易'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: '现货交易'),
            Tab(text: 'NFT交易'),
            Tab(text: '交易历史'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          SpotTradeScreen(),
          NftTradeScreen(),
          TransactionHistoryScreen(),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] TabController管理
- [ ] 3个Tab页面
- [ ] Tab切换流畅

---

#### 2.1.2 SpotTradeScreen现货交易
**文件**: `frontend/lib/screens/modules/trade/spot_trade_screen.dart`

```dart
class SpotTradeScreen extends StatefulWidget {
  @override
  _SpotTradeScreenState createState() => _SpotTradeScreenState();
}

class _SpotTradeScreenState extends State<SpotTradeScreen> {
  String _selectedPair = '苏绣币/USDT';
  bool _isBuy = true; // true=买入, false=卖出

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildPairSelector(),
          _buildPriceInfo(),
          _buildTradePanel(),
          _buildOrderList(),
        ],
      ),
    );
  }

  Widget _buildPairSelector() {
    return Container(
      padding: EdgeInsets.all(16),
      child: DropdownButton<String>(
        value: _selectedPair,
        items: ['苏绣币/USDT', '古琴币/USDT', '木雕币/USDT']
            .map((pair) => DropdownMenuItem(
                  value: pair,
                  child: Text(pair),
                ))
            .toList(),
        onChanged: (value) {
          setState(() => _selectedPair = value!);
        },
      ),
    );
  }

  Widget _buildTradePanel() {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          // 买入/卖出切换
          Row(
            children: [
              Expanded(
                child: _buildTabButton('买入', _isBuy, () {
                  setState(() => _isBuy = true);
                }),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _buildTabButton('卖出', !_isBuy, () {
                  setState(() => _isBuy = false);
                }),
              ),
            ],
          ),
          SizedBox(height: 16),

          // 价格输入
          TextField(
            decoration: InputDecoration(
              labelText: '价格',
              suffix: Text('USDT'),
            ),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 12),

          // 数量输入
          TextField(
            decoration: InputDecoration(
              labelText: '数量',
              suffix: Text(_selectedPair.split('/')[0]),
            ),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 16),

          // 下单按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _placetrade,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isBuy ? ThemeColors.success : ThemeColors.error,
              ),
              child: Text(_isBuy ? '买入' : '卖出'),
            ),
          ),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] 交易对选择(Dropdown)
- [ ] 买入/卖出切换
- [ ] 价格输入框
- [ ] 数量输入框
- [ ] 下单按钮
- [ ] 当前委托列表
- [ ] Mock交易数据

---

### 2.2 NFT交易 (Day 12)

#### 2.2.1 NftTradeScreen
**文件**: `frontend/lib/screens/modules/trade/nft_trade_screen.dart`

```dart
class NftTradeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 20,
      itemBuilder: (context, index) {
        return NftCard(
          nft: _mockNfts[index],
          onTap: () => _goToNftDetail(_mockNfts[index]),
        );
      },
    );
  }
}
```

**功能点**:
- [ ] GridView网格布局
- [ ] NftCard卡片
- [ ] 点击查看NFT详情
- [ ] Mock NFT数据

---

#### 2.2.2 NftCard卡片
**文件**: `frontend/lib/widgets/cards/nft_card.dart`

```dart
class NftCard extends StatelessWidget {
  final NftModel nft;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NFT图片
            AspectRatio(
              aspectRatio: 1,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                child: AppImage(
                  imageUrl: nft.imageUrl,
                  isSvg: true,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    nft.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '¥${nft.price}',
                        style: TextStyle(
                          fontSize: 12,
                          color: ThemeColors.primary,
                        ),
                      ),
                      Text(
                        '#${nft.tokenId}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**功能点**:
- [ ] 正方形图片
- [ ] NFT名称
- [ ] 价格
- [ ] TokenID
- [ ] 点击跳转

---

### 2.3 交易历史 (Day 12下午)

#### 2.3.1 TransactionHistoryScreen
**文件**: `frontend/lib/screens/modules/trade/transaction_history_screen.dart`

```dart
class TransactionHistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 20,
      itemBuilder: (context, index) {
        return _buildTransactionItem(_mockTransactions[index]);
      },
    );
  }

  Widget _buildTransactionItem(TransactionModel tx) {
    return ListTile(
      leading: Icon(
        tx.type == 'buy' ? Icons.arrow_upward : Icons.arrow_downward,
        color: tx.type == 'buy' ? ThemeColors.success : ThemeColors.error,
      ),
      title: Text('${tx.pair} - ${tx.type == 'buy' ? '买入' : '卖出'}'),
      subtitle: Text(DateFormat('yyyy-MM-dd HH:mm').format(tx.createdAt)),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '¥${tx.amount}',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            '${tx.quantity} ${tx.pair.split('/')[0]}',
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] 交易记录列表
- [ ] 买入/卖出标识
- [ ] 交易对和数量
- [ ] 时间和金额
- [ ] Mock交易记录

---

**Module 2 里程碑验收**:
```bash
✓ 3个Tab切换正常
✓ 现货交易下单功能
✓ NFT网格展示
✓ 交易历史列表

flutter test test/screens/tabs/trade_screen_test.dart
```

---

## 💰 Module 3: Tab 2 - 资产/钱包 (3-4天)

**目标**: 完成资产总览、NFT收藏、质押、交易记录

### 📐 钱包页面布局
```
WalletScreen (资产/钱包)
├── 资产总览卡片
│   ├── 总资产 (USDT)
│   ├── 可用余额
│   └── 冻结资产
├── 功能按钮
│   ├── 充值
│   ├── 提现
│   ├── 转账
│   └── 收款
├── TabBar
│   ├── NFT收藏
│   ├── 质押挖矿
│   └── 交易记录
└── TabBarView
```

### 3.1 资产总览 (Day 13)

#### 3.1.1 WalletScreen框架
**文件**: `frontend/lib/screens/tabs/wallet_screen.dart`

```dart
class WalletScreen extends StatefulWidget {
  @override
  _WalletScreenState createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('我的资产')),
      body: Column(
        children: [
          _buildAssetOverview(),
          _buildQuickActions(),
          TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: 'NFT收藏'),
              Tab(text: '质押挖矿'),
              Tab(text: '交易记录'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                NftCollectionScreen(),
                StakingScreen(),
                TransactionHistoryScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssetOverview() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [ThemeColors.primary, ThemeColors.primary.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            '总资产 (USDT)',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          SizedBox(height: 8),
          Text(
            '12,345.67',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildAssetItem('可用', '10,000.00')),
              Container(height: 30, width: 1, color: Colors.white30),
              Expanded(child: _buildAssetItem('冻结', '2,345.67')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _buildActionButton('充值', Icons.add, _onDeposit)),
          SizedBox(width: 8),
          Expanded(child: _buildActionButton('提现', Icons.remove, _onWithdraw)),
          SizedBox(width: 8),
          Expanded(child: _buildActionButton('转账', Icons.send, _onTransfer)),
          SizedBox(width: 8),
          Expanded(child: _buildActionButton('收款', Icons.qr_code, _onReceive)),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] 资产总览卡片(渐变背景)
- [ ] 总资产/可用/冻结
- [ ] 4个快捷操作按钮
- [ ] 3个Tab页面

---

### 3.2 NFT收藏 (Day 14)

#### 3.2.1 NftCollectionScreen
**文件**: `frontend/lib/screens/modules/wallet/nft_collection_screen.dart`

```dart
class NftCollectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: 10,
      itemBuilder: (context, index) {
        return NftCard(
          nft: _myNfts[index],
          showOwned: true,
          onTap: () => _viewNftDetail(_myNfts[index]),
        );
      },
    );
  }
}
```

**功能点**:
- [ ] NFT网格展示
- [ ] 复用NftCard
- [ ] 显示"已拥有"标识
- [ ] 点击查看详情

---

### 3.3 质押挖矿 (Day 14下午)

#### 3.3.1 StakingScreen
**文件**: `frontend/lib/screens/modules/wallet/staking_screen.dart`

```dart
class StakingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        _buildStakingOverview(),
        SizedBox(height: 16),
        _buildStakingPools(),
      ],
    );
  }

  Widget _buildStakingOverview() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOverviewItem('质押总额', '5,000 USDT'),
              _buildOverviewItem('累计收益', '234.56 USDT'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStakingPools() {
    return Column(
      children: _stakingPools.map((pool) {
        return _buildPoolCard(pool);
      }).toList(),
    );
  }

  Widget _buildPoolCard(StakingPool pool) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                pool.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: ThemeColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'APY ${pool.apy}%',
                  style: TextStyle(
                    color: ThemeColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            '锁定期: ${pool.lockDays}天',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _stakeTool(pool),
              child: Text('立即质押'),
            ),
          ),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] 质押总览
- [ ] 质押池列表
- [ ] APY显示
- [ ] 立即质押按钮
- [ ] Mock质押数据

---

**Module 3 里程碑验收**:
```bash
✓ 资产总览正确显示
✓ 快捷操作可点击
✓ NFT收藏网格展示
✓ 质押池列表加载
✓ 交易记录显示

flutter test test/screens/tabs/wallet_screen_test.dart
```

---

## 👤 Module 4: Tab 3 - 我的 (2-3天)

**目标**: 完成个人中心、功能菜单、设置页面

### 📐 个人中心布局
```
ProfileScreen (我的)
├── 用户信息卡片
│   ├── 头像
│   ├── 昵称
│   ├── 用户ID
│   └── 编辑按钮
├── 功能菜单列表
│   ├── 我的NFT
│   ├── 我的订单
│   ├── 账户安全
│   ├── 身份认证
│   ├── 帮助中心
│   └── 关于我们
└── 设置按钮
```

### 4.1 个人信息 (Day 15)

#### 4.1.1 ProfileScreen
**文件**: `frontend/lib/screens/tabs/profile_screen.dart`

```dart
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('我的')),
      body: ListView(
        children: [
          _buildUserCard(),
          SizedBox(height: 16),
          _buildMenuList(),
        ],
      ),
    );
  }

  Widget _buildUserCard() {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundImage: NetworkImage('https://api.dicebear.com/7.x/avataaars/png?seed=Felix'),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '张明华',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'ID: 12345678',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () {
              // 编辑资料
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMenuList() {
    return Column(
      children: [
        _buildMenuItem(Icons.account_balance_wallet, '我的NFT', _goToMyNft),
        _buildMenuItem(Icons.receipt_long, '我的订单', _goToOrders),
        _buildMenuItem(Icons.security, '账户安全', _goToSecurity),
        _buildMenuItem(Icons.verified_user, '身份认证', _goToVerification),
        _buildMenuItem(Icons.help, '帮助中心', _goToHelp),
        _buildMenuItem(Icons.info, '关于我们', _goToAbout),
        _buildMenuItem(Icons.settings, '设置', _goToSettings),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: ThemeColors.primary),
      title: Text(title),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
```

**功能点**:
- [ ] 用户头像(圆形)
- [ ] 昵称和ID
- [ ] 编辑按钮
- [ ] 7个功能菜单项
- [ ] 点击跳转

---

### 4.2 设置页面 (Day 15下午)

#### 4.2.1 SettingsScreen
**文件**: `frontend/lib/screens/settings_screen.dart`

```dart
class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('设置')),
      body: Consumer<AppProvider>(
        builder: (context, appProvider, child) {
          return ListView(
            children: [
              ListTile(title: Text('主题设置', style: TextStyle(fontWeight: FontWeight.bold))),
              RadioListTile<ThemeMode>(
                title: Text('跟随系统'),
                value: ThemeMode.system,
                groupValue: appProvider.themeMode,
                onChanged: (mode) => appProvider.changeTheme(mode!),
              ),
              RadioListTile<ThemeMode>(
                title: Text('亮色模式'),
                value: ThemeMode.light,
                groupValue: appProvider.themeMode,
                onChanged: (mode) => appProvider.changeTheme(mode!),
              ),
              RadioListTile<ThemeMode>(
                title: Text('暗色模式'),
                value: ThemeMode.dark,
                groupValue: appProvider.themeMode,
                onChanged: (mode) => appProvider.changeTheme(mode!),
              ),
            ],
          );
        },
      ),
    );
  }
}
```

**功能点**:
- [ ] 主题切换
- [ ] RadioListTile选择
- [ ] Consumer监听AppProvider
- [ ] 持久化保存

---

**Module 4 里程碑验收**:
```bash
✓ 用户信息显示
✓ 功能菜单可点击
✓ 设置页面主题切换
✓ 主题持久化

flutter test test/screens/tabs/profile_screen_test.dart
```

---

## 🔗 Module 5: 上链功能模块 (3-4天)

**目标**: 完成非遗数字化上链流程

### 📐 上链流程
```
上链流程
├── Step 1: 非遗数字化 (填写资料)
│   ├── 作品名称
│   ├── 作品描述
│   ├── 作品分类
│   ├── 上传图片
│   └── 下一步
├── Step 2: AI鉴定评估
│   ├── AI分析中...
│   ├── 文化价值评分
│   ├── 艺术价值评分
│   └── 总评分
├── Step 3: 数字证书
│   ├── 证书预览
│   ├── 元数据信息
│   └── 确认上链
└── Step 4: 上链完成
    ├── 交易Hash
    ├── TokenID
    └── 查看详情
```

### 5.1 非遗数字化表单 (Day 16)

#### 5.1.1 DigitizationScreen
**文件**: `frontend/lib/screens/modules/onchain/digitization_screen.dart`

```dart
class DigitizationScreen extends StatefulWidget {
  @override
  _DigitizationScreenState createState() => _DigitizationScreenState();
}

class _DigitizationScreenState extends State<DigitizationScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  String _description = '';
  String _category = '传统美术';
  List<File> _images = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('非遗数字化上链')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            TextFormField(
              decoration: InputDecoration(labelText: '作品名称'),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return '请输入作品名称';
                }
                return null;
              },
              onSaved: (value) => _name = value!,
            ),
            SizedBox(height: 16),
            TextFormField(
              decoration: InputDecoration(labelText: '作品描述'),
              maxLines: 3,
              onSaved: (value) => _description = value!,
            ),
            SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              items: ['传统美术', '传统技艺', '传统音乐', '传统舞蹈']
                  .map((cat) => DropdownMenuItem(value: cat, child: Text(cat)))
                  .toList(),
              onChanged: (value) => setState(() => _category = value!),
              decoration: InputDecoration(labelText: '作品分类'),
            ),
            SizedBox(height: 16),
            _buildImagePicker(),
            SizedBox(height: 24),
            ElevatedButton(
              onPressed: _submitForm,
              child: Text('下一步 - AI鉴定评估'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('作品图片', style: TextStyle(fontSize: 16)),
        SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ..._images.map((img) => _buildImagePreview(img)),
            _buildAddImageButton(),
          ],
        ),
      ],
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      // 跳转到AI鉴定页面
      Navigator.pushNamed(context, '/ai-evaluation');
    }
  }
}
```

**功能点**:
- [ ] 表单验证
- [ ] 作品信息输入
- [ ] 分类选择
- [ ] 图片上传
- [ ] 下一步跳转

---

### 5.2 AI鉴定评估 (Day 17上午)

#### 5.2.1 AiEvaluationScreen
**文件**: `frontend/lib/screens/modules/onchain/ai_evaluation_screen.dart`

```dart
class AiEvaluationScreen extends StatefulWidget {
  @override
  _AiEvaluationScreenState createState() => _AiEvaluationScreenState();
}

class _AiEvaluationScreenState extends State<AiEvaluationScreen> {
  bool _isAnalyzing = true;
  double _culturalScore = 0;
  double _artisticScore = 0;
  double _overallScore = 0;

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  Future<void> _startAnalysis() async {
    await Future.delayed(Duration(seconds: 3));
    setState(() {
      _isAnalyzing = false;
      _culturalScore = 8.5;
      _artisticScore = 9.2;
      _overallScore = 8.85;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isAnalyzing) {
      return Scaffold(
        appBar: AppBar(title: Text('AI鉴定评估')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 24),
              Text('AI正在分析中...'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('AI鉴定评估')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildScoreCard('文化价值评分', _culturalScore),
          SizedBox(height: 12),
          _buildScoreCard('艺术价值评分', _artisticScore),
          SizedBox(height: 12),
          _buildScoreCard('综合评分', _overallScore, isPrimary: true),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: _goToCertificate,
            child: Text('下一步 - 生成数字证书'),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(String title, double score, {bool isPrimary = false}) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isPrimary ? ThemeColors.primary.withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPrimary ? ThemeColors.primary : Colors.grey[300]!,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isPrimary ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            score.toStringAsFixed(1),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isPrimary ? ThemeColors.primary : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] AI分析Loading
- [ ] 3个评分显示
- [ ] 动画效果
- [ ] 下一步跳转

---

### 5.3 数字证书和上链 (Day 17下午-Day 18)

#### 5.3.1 CertificateScreen
**文件**: `frontend/lib/screens/modules/onchain/certificate_screen.dart`

```dart
class CertificateScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('数字证书')),
      body: Column(
        children: [
          Expanded(
            child: _buildCertificatePreview(),
          ),
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                Text('上链费用: 50 USDT', style: TextStyle(fontSize: 16)),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _confirmOnchain(context),
                    child: Text('确认上链'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmOnchain(BuildContext context) async {
    // 显示上链中Loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(child: CircularProgressIndicator()),
    );

    await Future.delayed(Duration(seconds: 3));
    Navigator.pop(context); // 关闭Loading

    // 跳转到完成页面
    Navigator.pushNamed(context, '/onchain-complete');
  }
}
```

**功能点**:
- [ ] 证书预览
- [ ] 上链费用显示
- [ ] 确认上链按钮
- [ ] 上链Loading
- [ ] 完成页面

---

**Module 5 里程碑验收**:
```bash
✓ 数字化表单填写
✓ 图片上传功能
✓ AI鉴定评估流程
✓ 数字证书生成
✓ 上链完成页面

flutter test test/screens/modules/onchain/
```

---

## 💰 Module 6: 基金功能模块 (2-3天)

**目标**: HRC传承基金和慈善捐赠

### 6.1 HRC传承基金 (Day 19)

#### 6.1.1 FoundationScreen
**文件**: `frontend/lib/screens/modules/foundation/hrc_foundation_screen.dart`

```dart
class HrcFoundationScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('HRC传承基金')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildFoundationOverview(),
          SizedBox(height: 16),
          _buildFundProjects(),
        ],
      ),
    );
  }

  Widget _buildFoundationOverview() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [ThemeColors.secondary, ThemeColors.secondary.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            '基金总额',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          SizedBox(height: 8),
          Text(
            '¥2,345,678',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildStatItem('资助项目', '45')),
              Container(height: 30, width: 1, color: Colors.white30),
              Expanded(child: _buildStatItem('受益传承人', '128')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFundProjects() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '资助项目',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 12),
        ..._projects.map((project) => _buildProjectCard(project)),
      ],
    );
  }
}
```

**功能点**:
- [ ] 基金总额显示
- [ ] 资助项目列表
- [ ] 项目详情卡片
- [ ] Mock基金数据

---

### 6.2 慈善捐赠 (Day 19下午)

#### 6.2.1 CharityScreen
**文件**: `frontend/lib/screens/modules/foundation/charity_screen.dart`

```dart
class CharityScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('慈善捐赠')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          _buildDonationForm(),
        ],
      ),
    );
  }

  Widget _buildDonationForm() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text('选择捐赠金额', style: TextStyle(fontSize: 16)),
          SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [50, 100, 200, 500].map((amount) {
              return _buildAmountChip('¥$amount');
            }).toList(),
          ),
          SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              labelText: '自定义金额',
              suffix: Text('USDT'),
            ),
            keyboardType: TextInputType.number,
          ),
          SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _donate,
              child: Text('立即捐赠'),
            ),
          ),
        ],
      ),
    );
  }
}
```

**功能点**:
- [ ] 预设金额选择
- [ ] 自定义金额输入
- [ ] 捐赠按钮
- [ ] 捐赠成功提示

---

**Module 6 里程碑验收**:
```bash
✓ 基金总额显示
✓ 资助项目列表
✓ 捐赠表单可用
✓ 捐赠成功提示

flutter test test/screens/modules/foundation/
```

---

## 🏛️ Module 7: 大厅功能模块 (2-3天)

**目标**: 非遗展览大厅、文化展览

### 7.1 非遗展览大厅 (Day 20)

#### 7.1.1 ExhibitionScreen
**文件**: `frontend/lib/screens/modules/exhibition/heritage_exhibition_screen.dart`

```dart
class HeritageExhibitionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('非遗展览大厅')),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: 10,
        itemBuilder: (context, index) {
          return ExhibitionCard(
            exhibition: _exhibitions[index],
            onTap: () => _goToDetail(_exhibitions[index]),
          );
        },
      ),
    );
  }
}
```

**功能点**:
- [ ] 展览列表
- [ ] ExhibitionCard卡片
- [ ] 点击查看详情
- [ ] Mock展览数据

---

#### 7.1.2 ExhibitionCard
**文件**: `frontend/lib/widgets/cards/exhibition_card.dart`

```dart
class ExhibitionCard extends StatelessWidget {
  final ExhibitionModel exhibition;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        child: Row(
          children: [
            // 左侧图片
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AppImage(
                  imageUrl: exhibition.coverUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(width: 12),
            // 右侧信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exhibition.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 14, color: Colors.grey),
                      SizedBox(width: 4),
                      Text(
                        exhibition.venue,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                      SizedBox(width: 4),
                      Text(
                        exhibition.dateRange,
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**功能点**:
- [ ] 横向布局
- [ ] 展览封面图
- [ ] 展览名称(2行省略)
- [ ] 场馆和展期

---

### 7.2 展览详情 (Day 20下午)

#### 7.2.1 ExhibitionDetailScreen
**文件**: `frontend/lib/screens/modules/exhibition/exhibition_detail_screen.dart`

```dart
class ExhibitionDetailScreen extends StatelessWidget {
  final ExhibitionModel exhibition;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            flexibleSpace: FlexibleSpaceBar(
              background: AppImage(
                imageUrl: exhibition.coverUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exhibition.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildInfoRow(Icons.location_on, exhibition.venue),
                  SizedBox(height: 8),
                  _buildInfoRow(Icons.calendar_today, exhibition.dateRange),
                  SizedBox(height: 8),
                  _buildInfoRow(Icons.access_time, '10:00 - 18:00'),
                  SizedBox(height: 24),
                  Text(
                    '展览介绍',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(exhibition.description),
                  SizedBox(height: 24),
                  Text(
                    '展品预览',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      return Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.grey[200],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: _bookVisit,
                child: Text('预约参观'),
              ),
            ),
            SizedBox(width: 12),
            IconButton(
              icon: Icon(Icons.share),
              onPressed: _share,
            ),
          ],
        ),
      ),
    );
  }
}
```

**功能点**:
- [ ] SliverAppBar大图
- [ ] 展览详细信息
- [ ] 展品网格预览
- [ ] 预约参观按钮
- [ ] 分享按钮

---

**Module 7 里程碑验收**:
```bash
✓ 展览列表加载
✓ 展览详情显示
✓ 预约功能UI
✓ 分享功能

flutter test test/screens/modules/exhibition/
```

---

## 🎪 Module 8: 活动功能模块 (2-3天)

**目标**: 非遗活动列表和详情

### 8.1 活动列表 (Day 21)

#### 8.1.1 ActivityScreen
**文件**: `frontend/lib/screens/modules/activity/heritage_activities_screen.dart`

```dart
class HeritageActivitiesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('非遗活动')),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: 20,
        itemBuilder: (context, index) {
          return ActivityCard(
            activity: _activities[index],
            onTap: () => _goToDetail(_activities[index]),
          );
        },
      ),
    );
  }
}
```

**功能点**:
- [ ] 活动列表
- [ ] ActivityCard卡片(复用Module 1的)
- [ ] 点击查看详情

---

### 8.2 活动详情 (Day 21下午)

#### 8.2.1 ActivityDetailScreen
**文件**: `frontend/lib/screens/modules/activity/activity_detail_screen.dart`

```dart
class ActivityDetailScreen extends StatelessWidget {
  final ActivityModel activity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            flexibleSpace: FlexibleSpaceBar(
              background: AppImage(
                imageUrl: activity.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 16),
                  _buildInfoCard(),
                  SizedBox(height: 24),
                  Text(
                    '活动介绍',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(activity.description),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: _signUp,
          child: Text('立即报名'),
        ),
      ),
    );
  }
}
```

**功能点**:
- [ ] SliverAppBar大图
- [ ] 活动信息卡片
- [ ] 活动介绍
- [ ] 报名按钮

---

**Module 8 里程碑验收**:
```bash
✓ 活动列表加载
✓ 活动详情显示
✓ 报名功能UI

flutter test test/screens/modules/activity/
```

---

## 🧪 Module 9: 测试和优化 (2-3天)

**目标**: 完整测试、性能优化、文档完善

### 9.1 集成测试 (Day 22)

```dart
// test/integration/app_test.dart
testWidgets('Complete app navigation flow', (tester) async {
  await tester.pumpWidget(MyApp());
  await tester.pumpAndSettle();

  // 验证首页加载
  expect(find.text('非遗资产市场'), findsOneWidget);

  // 测试底部导航
  await tester.tap(find.text('交易'));
  await tester.pumpAndSettle();
  expect(find.text('现货交易'), findsOneWidget);

  // 测试资产页面
  await tester.tap(find.text('资产'));
  await tester.pumpAndSettle();
  expect(find.text('我的资产'), findsOneWidget);

  // 测试个人中心
  await tester.tap(find.text('我的'));
  await tester.pumpAndSettle();
  expect(find.text('我的NFT'), findsOneWidget);
});
```

---

### 9.2 性能优化 (Day 23)

- [ ] 首屏加载时间测试 (< 1.5秒)
- [ ] 列表滚动帧率测试 (≥ 55fps)
- [ ] 图片懒加载验证
- [ ] Provider Selector优化

---

### 9.3 文档完善 (Day 23下午)

- [ ] README.md
- [ ] DEVELOPMENT.md
- [ ] 从app/复用代码说明

---

## 📊 总体进度跟踪

### 模块完成度

```
Module 0: 基础设施        ▱▱▱▱▱▱▱▱▱▱  0% (0/9)
Module 1: 首页            ▱▱▱▱▱▱▱▱▱▱  0% (0/18)
Module 2: 交易            ▱▱▱▱▱▱▱▱▱▱  0% (0/9)
Module 3: 资产            ▱▱▱▱▱▱▱▱▱▱  0% (0/7)
Module 4: 我的            ▱▱▱▱▱▱▱▱▱▱  0% (0/5)
Module 5: 上链            ▱▱▱▱▱▱▱▱▱▱  0% (0/7)
Module 6: 基金            ▱▱▱▱▱▱▱▱▱▱  0% (0/4)
Module 7: 大厅            ▱▱▱▱▱▱▱▱▱▱  0% (0/5)
Module 8: 活动            ▱▱▱▱▱▱▱▱▱▱  0% (0/4)
Module 9: 测试            ▱▱▱▱▱▱▱▱▱▱  0% (0/3)
───────────────────────────────────────
总计                      ▱▱▱▱▱▱▱▱▱▱  0% (0/71)
```

---

## 📝 每日开发清单

**Day 1**: Module 0 - 项目初始化
**Day 2**: Module 0 - 主题系统
**Day 3**: Module 0 - 通用组件
**Day 4**: Module 0 - 底部导航
**Day 5-9**: Module 1 - 首页完整功能
**Day 10-12**: Module 2 - 交易功能
**Day 13-15**: Module 3 - 资产/钱包
**Day 15-16**: Module 4 - 个人中心
**Day 16-18**: Module 5 - 上链功能
**Day 19**: Module 6 - 基金功能
**Day 20**: Module 7 - 大厅功能
**Day 21**: Module 8 - 活动功能
**Day 22-23**: Module 9 - 测试优化

---

**最后更新**: 2025-10-01
**下次更新**: 每个Module完成后
