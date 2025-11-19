# HRC非遗通平台 - 前端UI优化实施工作流程

> **项目**: Frontend UI Optimization
> **生成时间**: 2025-10-01
> **工作流程版本**: v1.0
> **基于文档**: FEATURE_TASKS.md, requirements.md, design.md

---

## 📋 工作流程概览

### 项目信息
- **技术栈**: Flutter ≥3.16.0, Dart ≥3.2.0, Material Design 3
- **架构模式**: Provider状态管理 + 三层架构
- **开发模式**: 功能点驱动开发 (Feature-Driven Development)
- **总功能点**: 71个功能点，分9个模块
- **预计周期**: 4-5周 (Sprint迭代)

### 核心架构
```
├── 🏗️ Presentation Layer: Screens + Widgets (Material Design 3)
├── 🔄 Business Logic Layer: Providers (ChangeNotifier)
└── 📦 Data Layer: Mock Services (模拟数据，无后端API)
```

### 4个底部导航Tab
1. **Tab0 - 首页** (非遗资产市场)
2. **Tab1 - 交易** (现货交易/NFT交易/交易历史)
3. **Tab2 - 资产** (钱包/NFT收藏/质押)
4. **Tab3 - 我的** (个人中心/设置)

---

## 🎯 Phase 0: 项目初始化 (Day 1)

### Step 0.1: 创建项目结构
**优先级**: 🔴 Critical
**依赖**: 无

**执行步骤**:
```bash
# 1. 创建frontend目录结构
cd D:\project\java\aicoding\hrcapp
mkdir -p frontend/lib/{screens,widgets,providers,services/mock,models,theme,routes}
mkdir -p frontend/test/{unit,widget,integration}
mkdir -p frontend/assets/{images,icons}
```

**验收标准**:
- [ ] frontend/目录结构完整
- [ ] lib/下所有子目录创建成功
- [ ] test/下测试目录创建成功

---

### Step 0.2: 配置pubspec.yaml
**优先级**: 🔴 Critical
**依赖**: Step 0.1

**文件**: `frontend/pubspec.yaml`

**内容**:
```yaml
name: hrc_frontend
description: HRC非遗通平台前端UI优化
version: 1.0.0+1
publish_to: 'none'

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # 状态管理
  provider: ^6.1.2

  # 网络和图片
  cached_network_image: ^3.3.1

  # 本地存储
  shared_preferences: ^2.2.2

  # UI组件
  shimmer: ^3.0.0
  carousel_slider: ^4.2.1

  # 工具
  intl: ^0.18.1

  # 复用app包
  app:
    path: ../app

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/images/
    - assets/icons/
```

**验收标准**:
- [ ] pubspec.yaml创建成功
- [ ] 所有依赖配置正确
- [ ] app包路径依赖配置正确

---

### Step 0.3: 配置Lint规则
**优先级**: 🟡 Important
**依赖**: Step 0.2

**文件**: `frontend/analysis_options.yaml`

**内容**:
```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    prefer_const_constructors: true
    prefer_const_literals_to_create_immutables: true
    avoid_print: true
    prefer_single_quotes: true
    require_trailing_commas: true
```

**验收标准**:
- [ ] analysis_options.yaml创建成功
- [ ] Lint规则配置完整

---

### Step 0.4: 安装依赖
**优先级**: 🔴 Critical
**依赖**: Step 0.2, Step 0.3

**执行命令**:
```bash
cd frontend
flutter pub get
```

**验收标准**:
- [ ] flutter pub get执行成功
- [ ] 无依赖错误
- [ ] 生成pubspec.lock文件

---

### Step 0.5: 创建Hello World入口
**优先级**: 🔴 Critical
**依赖**: Step 0.4

**文件**: `frontend/lib/main.dart`

**内容**:
```dart
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HRC非遗通',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1890FF)),
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Hello World - HRC非遗通'),
        ),
      ),
    );
  }
}
```

**验收标准**:
- [ ] main.dart创建成功
- [ ] flutter run能启动应用
- [ ] 显示"Hello World - HRC非遗通"

---

## 🎨 Phase 1: 主题系统 (Day 2-3)

### Step 1.1: 创建Material Design 3主题
**优先级**: 🔴 Critical
**依赖**: Phase 0完成

**文件**: `frontend/lib/theme/app_theme.dart`

**功能点**: 0.2 Material Design 3主题系统

**实现内容**:
```dart
import 'package:flutter/material.dart';

class AppTheme {
  // 主色调 - 蓝色系
  static const Color primary = Color(0xFF1890FF);

  // 辅助色 - 绿色系
  static const Color secondary = Color(0xFF52C41A);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.light,
    ),

    // Card主题
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // AppBar主题
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ),

    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
    ),
  );
}
```

**验收标准**:
- [ ] AppTheme类创建成功
- [ ] lightTheme配置完整
- [ ] darkTheme配置完整
- [ ] 使用Material Design 3

---

### Step 1.2: 实现主题Provider
**优先级**: 🔴 Critical
**依赖**: Step 1.1

**文件**: `frontend/lib/providers/app_provider.dart`

**功能点**: 0.3 主题切换和持久化

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  late SharedPreferences _prefs;

  ThemeMode get themeMode => _themeMode;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await loadTheme();
  }

  Future<void> loadTheme() async {
    final saved = _prefs.getString('theme_mode');
    if (saved != null) {
      _themeMode = ThemeMode.values.firstWhere(
        (e) => e.toString() == saved,
        orElse: () => ThemeMode.system,
      );
      notifyListeners();
    }
  }

  Future<void> changeTheme(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString('theme_mode', mode.toString());
    notifyListeners();
  }
}
```

**验收标准**:
- [ ] AppProvider创建成功
- [ ] 继承ChangeNotifier
- [ ] 主题持久化功能正常
- [ ] loadTheme()和changeTheme()方法实现

---

### Step 1.3: 集成主题到main.dart
**优先级**: 🔴 Critical
**依赖**: Step 1.1, Step 1.2

**文件**: `frontend/lib/main.dart` (修改)

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hrc_frontend/theme/app_theme.dart';
import 'package:hrc_frontend/providers/app_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appProvider = AppProvider();
  await appProvider.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return MaterialApp(
          title: 'HRC非遗通',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appProvider.themeMode,
          home: const Scaffold(
            body: Center(
              child: Text('HRC非遗通平台'),
            ),
          ),
        );
      },
    );
  }
}
```

**验收标准**:
- [ ] MultiProvider配置成功
- [ ] AppProvider注册成功
- [ ] 主题切换功能正常
- [ ] 应用启动时自动加载保存的主题

---

## 🧩 Phase 2: 通用UI组件 (Day 4-6)

### Step 2.1: LoadingWidget加载组件
**优先级**: 🔴 Critical
**依赖**: Phase 1完成

**文件**: `frontend/lib/widgets/common/loading_widget.dart`

**功能点**: 0.4 LoadingWidget加载组件

**实现内容**:
```dart
import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;

  const LoadingWidget({
    super.key,
    this.message,
  });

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
            const SizedBox(height: 16),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}
```

**验收标准**:
- [ ] LoadingWidget创建成功
- [ ] 支持自定义加载文案
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试

**测试文件**: `frontend/test/widgets/common/loading_widget_test.dart`

---

### Step 2.2: ErrorWidget错误组件
**优先级**: 🔴 Critical
**依赖**: Phase 1完成

**文件**: `frontend/lib/widgets/common/error_widget.dart`

**功能点**: 0.5 ErrorWidget错误组件

**实现内容**:
```dart
import 'package:flutter/material.dart';

enum ErrorType { network, server, empty }

class AppErrorWidget extends StatelessWidget {
  final ErrorType type;
  final String? message;
  final VoidCallback? onRetry;

  const AppErrorWidget({
    super.key,
    required this.type,
    this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_getIcon(), size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            message ?? _getDefaultMessage(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('重试'),
            ),
          ],
        ],
      ),
    );
  }

  IconData _getIcon() {
    switch (type) {
      case ErrorType.network:
        return Icons.wifi_off;
      case ErrorType.server:
        return Icons.error_outline;
      case ErrorType.empty:
        return Icons.inbox;
    }
  }

  String _getDefaultMessage() {
    switch (type) {
      case ErrorType.network:
        return '网络连接失败，请检查网络设置';
      case ErrorType.server:
        return '服务器错误，请稍后重试';
      case ErrorType.empty:
        return '暂无数据';
    }
  }
}
```

**验收标准**:
- [ ] AppErrorWidget创建成功
- [ ] 支持三种错误类型
- [ ] 提供重试按钮
- [ ] 包含Widget测试

---

### Step 2.3: AppImage图片加载组件
**优先级**: 🟡 Important
**依赖**: Phase 1完成

**文件**: `frontend/lib/widgets/common/app_image.dart`

**功能点**: 0.6 AppImage图片加载组件

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class AppImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => Shimmer.fromColors(
        baseColor: Colors.grey[300]!,
        highlightColor: Colors.grey[100]!,
        child: Container(
          width: width,
          height: height,
          color: Colors.grey[300],
        ),
      ),
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        color: Colors.grey[200],
        child: const Icon(Icons.error_outline, size: 32),
      ),
      memCacheWidth: 400,
      fadeInDuration: const Duration(milliseconds: 300),
    );
  }
}
```

**验收标准**:
- [ ] AppImage创建成功
- [ ] 使用CachedNetworkImage
- [ ] Shimmer占位符
- [ ] 错误占位图
- [ ] 包含Widget测试

---

## 🏠 Phase 3: 底部导航框架 (Day 7)

### Step 3.1: 创建MainBottomNav组件
**优先级**: 🔴 Critical
**依赖**: Phase 1完成

**文件**: `frontend/lib/widgets/main_bottom_nav.dart`

**功能点**: 0.9 底部导航框架

**实现内容**:
```dart
import 'package:flutter/material.dart';

class MainBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      destinations: const [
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
    );
  }
}
```

**验收标准**:
- [ ] MainBottomNav创建成功
- [ ] 使用Material Design 3 NavigationBar
- [ ] 4个导航项配置正确
- [ ] 选中状态视觉反馈正常

---

### Step 3.2: 创建MainScreen主框架
**优先级**: 🔴 Critical
**依赖**: Step 3.1

**文件**: `frontend/lib/screens/home_screen.dart`

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:hrc_frontend/widgets/main_bottom_nav.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const Center(child: Text('首页')),  // 将在后续实现
    const Center(child: Text('交易')),
    const Center(child: Text('资产')),
    const Center(child: Text('我的')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: MainBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
```

**验收标准**:
- [ ] MainScreen创建成功
- [ ] IndexedStack保持页面状态
- [ ] 页面切换平滑无卡顿
- [ ] 底部导航功能正常

---

## 📦 Phase 4: Mock数据服务层 (Day 8-9)

### Step 4.1: MockAssetService资产数据服务
**优先级**: 🔴 Critical
**依赖**: Phase 1完成

**文件**: `frontend/lib/services/mock/mock_asset_service.dart`

**功能点**: 1.8 MockAssetService数据服务

**实现内容**:
```dart
import 'dart:math';

class AssetModel {
  final String id;
  final String name;
  final String description;
  final String exchangeRate;
  final String price;
  final String change;
  final bool isUp;
  final String imageUrl;

  AssetModel({
    required this.id,
    required this.name,
    required this.description,
    required this.exchangeRate,
    required this.price,
    required this.change,
    required this.isUp,
    required this.imageUrl,
  });
}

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
        imageUrl: 'https://picsum.photos/seed/asset1/400/300',
      ),
      // ... 至少20条数据
    ]);
  }

  Future<List<AssetModel>> getAssets({String? category}) async {
    await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(200)));

    if (Random().nextDouble() < 0.05) {
      throw Exception('网络连接失败');
    }

    return _assets;
  }

  Future<AssetModel?> getAssetById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try {
      return _assets.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }
}
```

**验收标准**:
- [ ] MockAssetService创建成功
- [ ] 单例模式实现
- [ ] 至少20条Mock数据
- [ ] 模拟网络延迟和错误率
- [ ] 包含单元测试

---

### Step 4.2: AssetProvider状态管理
**优先级**: 🔴 Critical
**依赖**: Step 4.1

**文件**: `frontend/lib/providers/asset_provider.dart`

**功能点**: 1.9 AssetProvider状态管理

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:hrc_frontend/services/mock/mock_asset_service.dart';

class AssetProvider extends ChangeNotifier {
  final MockAssetService _service = MockAssetService();

  List<AssetModel> _assets = [];
  bool _isLoading = false;
  String? _error;

  List<AssetModel> get assets => _assets;
  bool get isLoading => _isLoading;
  String? get error => _error;

  AssetProvider() {
    _service.initializeMockData();
    fetchAssets();
  }

  Future<void> fetchAssets({String? category}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _assets = await _service.getAssets(category: category);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshAssets() async {
    await fetchAssets();
  }
}
```

**验收标准**:
- [ ] AssetProvider创建成功
- [ ] 继承ChangeNotifier
- [ ] 管理loading/error/data状态
- [ ] fetchAssets()和refreshAssets()方法实现
- [ ] 包含单元测试

---

## 🏡 Phase 5: 首页实现 (Day 10-12)

### Step 5.1: BannerCarousel轮播图组件
**优先级**: 🟡 Important
**依赖**: Phase 2完成

**文件**: `frontend/lib/widgets/banner_carousel.dart`

**功能点**: 1.2 BannerCarousel轮播图

**实现内容**:
```dart
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:hrc_frontend/widgets/common/app_image.dart';

class BannerItem {
  final String url;
  final String title;
  final String description;

  BannerItem({
    required this.url,
    required this.title,
    required this.description,
  });
}

class BannerCarousel extends StatefulWidget {
  final List<BannerItem> items;

  const BannerCarousel({
    super.key,
    required this.items,
  });

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  int _current = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            aspectRatio: 16 / 9,
            autoPlay: true,
            autoPlayInterval: const Duration(seconds: 5),
            enlargeCenterPage: true,
            onPageChanged: (index, reason) {
              setState(() => _current = index);
            },
          ),
          items: widget.items.map((item) {
            return Builder(
              builder: (BuildContext context) {
                return AppImage(
                  imageUrl: item.url,
                  fit: BoxFit.cover,
                );
              },
            );
          }).toList(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: widget.items.asMap().entries.map((entry) {
            return Container(
              width: 8.0,
              height: 8.0,
              margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _current == entry.key
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
```

**验收标准**:
- [ ] BannerCarousel创建成功
- [ ] 16:9宽高比
- [ ] 自动轮播（5秒间隔）
- [ ] 页码指示器
- [ ] 支持手动滑动
- [ ] 包含Widget测试

---

### Step 5.2: AssetMarketScreen首页实现
**优先级**: 🔴 Critical
**依赖**: Phase 4完成, Step 5.1

**文件**: `frontend/lib/screens/tabs/asset_market_screen.dart`

**功能点**: 1.1-1.11 首页完整布局

**实现框架**:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hrc_frontend/providers/asset_provider.dart';
import 'package:hrc_frontend/widgets/banner_carousel.dart';
import 'package:hrc_frontend/widgets/common/loading_widget.dart';
import 'package:hrc_frontend/widgets/common/error_widget.dart';

class AssetMarketScreen extends StatelessWidget {
  const AssetMarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('非遗资产市场'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<AssetProvider>().refreshAssets();
        },
        child: Consumer<AssetProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading && provider.assets.isEmpty) {
              return const LoadingWidget(message: '加载中...');
            }

            if (provider.error != null) {
              return AppErrorWidget(
                type: ErrorType.network,
                message: provider.error,
                onRetry: provider.fetchAssets,
              );
            }

            return CustomScrollView(
              slivers: [
                // Banner轮播图
                SliverToBoxAdapter(
                  child: BannerCarousel(items: _mockBanners),
                ),

                // 平台统计数据
                SliverToBoxAdapter(
                  child: _buildStatistics(),
                ),

                // 功能模块入口
                SliverToBoxAdapter(
                  child: _buildModuleEntries(),
                ),

                // 消息公告
                SliverToBoxAdapter(
                  child: _buildAnnouncement(),
                ),

                // 搜索和分类
                SliverToBoxAdapter(
                  child: _buildSearchAndCategories(),
                ),

                // 资产列表
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final asset = provider.assets[index];
                        return _buildAssetCard(context, asset);
                      },
                      childCount: provider.assets.length,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatistics() {
    // TODO: 实现平台统计数据
    return Container();
  }

  Widget _buildModuleEntries() {
    // TODO: 实现功能模块入口（上链/基金/大厅/活动）
    return Container();
  }

  Widget _buildAnnouncement() {
    // TODO: 实现消息公告横幅
    return Container();
  }

  Widget _buildSearchAndCategories() {
    // TODO: 实现搜索框和分类筛选
    return Container();
  }

  Widget _buildAssetCard(BuildContext context, AssetModel asset) {
    // TODO: 实现资产卡片
    return Container();
  }
}
```

**验收标准**:
- [ ] AssetMarketScreen创建成功
- [ ] AppBar功能完整
- [ ] Banner轮播正常
- [ ] 平台统计显示
- [ ] 4个功能入口按钮
- [ ] 消息公告显示
- [ ] 搜索和分类筛选
- [ ] 资产列表加载
- [ ] 下拉刷新功能
- [ ] loading/error/empty状态处理

---

## 🔄 Phase 6-9: 其他Tab和功能模块实现

根据FEATURE_TASKS.md中的功能点，按以下顺序实现：

### Phase 6: Tab1 - 交易 (Day 13-15)
- 现货交易页面
- NFT交易页面
- 交易历史页面
- MockTradeService和TradeProvider

### Phase 7: Tab2 - 资产 (Day 16-18)
- 钱包资产总览
- NFT收藏页面
- 质押挖矿页面
- MockWalletService和WalletProvider

### Phase 8: Tab3 - 我的 (Day 19-20)
- 个人主页
- 设置页面（主题切换）
- 编辑资料页面

### Phase 9: 上链/基金/大厅/活动功能 (Day 21-25)
- 非遗数字化上链流程
- HRC传承基金页面
- 展览大厅列表和详情
- 活动列表和详情

---

## 🧪 Phase 10: 测试和优化 (Day 26-28)

### Step 10.1: 集成测试
**优先级**: 🔴 Critical
**依赖**: 所有功能模块完成

**测试内容**:
- 完整用户流程测试（启动→首页→活动→详情）
- 底部导航全部页面测试
- 主题切换测试
- 下拉刷新测试
- 10+个集成测试用例

**目标**:
- 单元测试覆盖率 ≥80%
- Widget测试覆盖率 ≥60%
- 集成测试 ≥10个

---

### Step 10.2: 性能优化
**优先级**: 🟡 Important
**依赖**: Step 10.1

**优化项目**:
- 首屏加载时间 < 1.5秒
- 列表滚动帧率 ≥ 55fps
- 图片懒加载验证
- Provider Selector优化
- 内存泄漏检查

---

### Step 10.3: 文档完善
**优先级**: 🟢 Recommended
**依赖**: 所有开发完成

**文档内容**:
- README.md（项目简介、快速开始）
- DEVELOPMENT.md（开发环境配置、代码规范）
- 从app/复用代码的说明

---

## 📊 进度追踪

### 每日站会检查点
- 昨天完成了什么？
- 今天计划做什么？
- 遇到什么阻碍？

### 每周里程碑
- **Week 1**: Phase 0-3完成（基础设施+主题+组件+导航）
- **Week 2**: Phase 4-5完成（Mock服务+首页）
- **Week 3**: Phase 6-8完成（交易/资产/我的Tab）
- **Week 4**: Phase 9完成（上链/基金/大厅/活动）
- **Week 5**: Phase 10完成（测试优化+文档）

### 质量门禁
- ✅ 每个功能点完成后运行相关测试
- ✅ flutter analyze无警告
- ✅ 代码格式化完成
- ✅ Git提交记录清晰

---

## 🚀 快速启动

### 开始开发
```bash
# 1. 克隆项目
cd D:\project\java\aicoding\hrcapp

# 2. 安装依赖
cd frontend
flutter pub get

# 3. 运行应用
flutter run

# 4. 运行测试
flutter test

# 5. 代码检查
flutter analyze

# 6. 代码格式化
flutter format lib/
```

### Git工作流
```bash
# 创建功能分支
git checkout -b feature/phase-1-theme-system

# 提交代码
git add .
git commit -m "feat: 实现Material Design 3主题系统 (功能点0.2-0.3)"

# 推送代码
git push origin feature/phase-1-theme-system
```

---

## 📖 参考文档

- **功能清单**: FEATURE_TASKS.md（71个功能点详细说明）
- **需求文档**: requirements.md（完整功能需求）
- **技术设计**: design.md（架构设计）
- **任务分解**: tasks.md（详细任务）
- **开发计划**: DEVELOPMENT_PLAN.md（Sprint计划）
- **树状计划**: TREE_PLAN.md（最详细的分层计划）

---

**文档状态**: ✅ Ready for Implementation
**下一步**: 从Phase 0开始执行，创建项目结构
**维护人**: HRC Frontend Team
**最后更新**: 2025-10-01
