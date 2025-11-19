# Task Breakdown - Frontend UI Optimization

> **规范**: frontend-ui-optimization
> **版本**: v1.0
> **基于**: requirements.md v1.0, design.md v1.0
> **创建日期**: 2025-10-01

---

## 📋 任务组织策略

### 任务分解原则
- **原子性**: 每个任务仅涉及1-3个文件
- **时间可控**: 单任务完成时间15-30分钟
- **独立性**: 尽量减少任务间依赖
- **可验证**: 每个任务有明确的完成标准

### 执行顺序
按Phase顺序执行，Phase内任务可并行。标记⚡的任务可与Phase 1同步进行。

---

## Phase 1: 项目初始化和环境配置 (1天)

### [ ] TASK-1.1: 创建frontend/目录结构

**文件**:
- `frontend/pubspec.yaml` (create)
- `frontend/lib/main.dart` (create)
- `frontend/analysis_options.yaml` (create)

**需求映射**: Setup for all User Stories

**描述**: 初始化Flutter项目结构，配置依赖和lint规则

**验收标准**:
- [ ] frontend/目录结构完整：lib/, test/, assets/
- [ ] pubspec.yaml包含所有依赖（provider: ^6.1.2, cached_network_image: ^3.3.1等）
- [ ] analysis_options.yaml配置Flutter lint规则
- [ ] flutter pub get执行成功，无依赖错误
- [ ] 基础main.dart可运行，显示"Hello World"

**技术细节**:
```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2
  cached_network_image: ^3.3.1
  shared_preferences: ^2.2.2
  shimmer: ^3.0.0
  carousel_slider: ^4.2.1
  intl: ^0.18.1
```

**相关文件**: design.md Technical Specifications section

---

### [ ] TASK-1.2: 配置app/包引用

**文件**:
- `frontend/pubspec.yaml` (edit)

**需求映射**: Technical Requirements - Code Reuse

**描述**: 配置frontend/对app/的路径依赖，启用代码复用

**验收标准**:
- [ ] pubspec.yaml添加app包路径依赖：`app: path: ../app`
- [ ] 可成功导入`package:app/lib/theme/colors.dart`
- [ ] 可成功导入`package:app/lib/models/*`
- [ ] flutter pub get无错误
- [ ] 测试导入：`import 'package:app/lib/theme/colors.dart';`能编译通过

**技术细节**:
```yaml
dependencies:
  app:
    path: ../app
```

**相关文件**: design.md Integration with Existing Code

---

## Phase 2: 主题系统实现 (1-2天)

### [ ] TASK-2.1: 创建Material Design 3主题配置

**文件**:
- `frontend/lib/theme/app_theme.dart` (create)

**需求映射**: US-1.1 主题系统升级

**描述**: 创建完整的Material Design 3主题配置，包括亮色/暗色模式

**验收标准**:
- [ ] AppTheme类包含lightTheme和darkTheme
- [ ] 使用Material Design 3：useMaterial3: true
- [ ] 复用AppColors.primary (#8B4513) 作为seedColor
- [ ] 配置完整的TextTheme（displayLarge, bodyLarge等）
- [ ] 配置组件主题：CardTheme, AppBarTheme, BottomNavigationBarTheme
- [ ] 暗色主题使用Brightness.dark
- [ ] 圆角规范：Card 12dp, Button 8dp

**技术细节**:
```dart
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary, // 复用app/的颜色
      brightness: Brightness.light,
    ),
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),
    // ... 完整主题配置
  );
}
```

**相关文件**: design.md Core Components Design - Theme System

---

### [ ] TASK-2.2: 实现主题Provider和持久化

**文件**:
- `frontend/lib/providers/app_provider.dart` (create)

**需求映射**: US-1.1 Acceptance Criteria - 主题切换持久化

**描述**: 创建AppProvider管理主题状态，使用SharedPreferences持久化

**验收标准**:
- [ ] AppProvider继承ChangeNotifier
- [ ] 管理ThemeMode状态（system/light/dark）
- [ ] changeTheme()方法切换主题并持久化
- [ ] loadTheme()方法从SharedPreferences加载
- [ ] 主题切换触发notifyListeners()
- [ ] 应用启动自动加载保存的主题
- [ ] 包含单元测试验证持久化逻辑

**技术细节**:
```dart
class AppProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  Future<void> changeTheme(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setString('theme_mode', mode.toString());
    notifyListeners();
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
}
```

**相关文件**: design.md Data Flow Design - State Management

---

### [ ] TASK-2.3: 集成主题系统到main.dart

**文件**:
- `frontend/lib/main.dart` (edit)

**需求映射**: US-1.1 主题系统升级

**描述**: 在MaterialApp中集成主题系统和Provider

**验收标准**:
- [ ] 使用MultiProvider包裹MaterialApp
- [ ] 注册AppProvider
- [ ] MaterialApp配置theme/darkTheme/themeMode
- [ ] 应用启动时调用loadTheme()
- [ ] 主题切换实时生效，无需重启
- [ ] 支持系统主题自动切换

**技术细节**:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appProvider = AppProvider();
  await appProvider.loadTheme();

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
  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, child) {
        return MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appProvider.themeMode,
          home: MainScreen(),
        );
      },
    );
  }
}
```

**相关文件**: design.md System Architecture

---

## Phase 3: 通用UI组件实现 (3-4天)

### [ ] TASK-3.1: 优化LoadingWidget组件

**文件**:
- `frontend/lib/widgets/common/loading_widget.dart` (create)

**需求映射**: US-8.1 加载状态组件

**描述**: 基于app/lib/widgets/loading_widget.dart优化为MD3风格

**验收标准**:
- [ ] 复用app/的LoadingWidget逻辑
- [ ] 适配Material Design 3样式
- [ ] 支持自定义加载文案
- [ ] 适配亮色/暗色主题
- [ ] 加载超过5秒显示超时提示
- [ ] 提供重试按钮
- [ ] 包含Widget测试

**技术细节**:
```dart
class EnhancedLoadingWidget extends StatelessWidget {
  final String? message;
  final VoidCallback? onTimeout;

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

**相关文件**: app/lib/widgets/loading_widget.dart, design.md Core Components

---

### [ ] TASK-3.2: 创建ErrorWidget组件

**文件**:
- `frontend/lib/widgets/common/error_widget.dart` (create)

**需求映射**: US-8.2 错误状态组件

**描述**: 创建友好的错误提示组件，支持网络/服务器/空状态

**验收标准**:
- [ ] 支持三种错误类型：network/server/empty
- [ ] 显示清晰的错误信息
- [ ] 提供重试按钮（network/server）
- [ ] 提供操作引导（empty）
- [ ] 适配亮色/暗色主题
- [ ] 设计美观友好
- [ ] 包含Widget测试验证所有错误类型

**技术细节**:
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

**相关文件**: design.md Error Handling Strategy

---

### [ ] TASK-3.3: 创建图片加载组件

**文件**:
- `frontend/lib/widgets/common/app_image.dart` (create)

**需求映射**: US-8.3 图片加载组件

**描述**: 封装CachedNetworkImage，添加占位符和错误处理

**验收标准**:
- [ ] 使用CachedNetworkImage库
- [ ] 显示Shimmer占位符
- [ ] 图片加载失败显示错误占位图
- [ ] 平滑淡入动画
- [ ] 保持宽高比
- [ ] 支持点击预览（可选）
- [ ] 避免布局抖动
- [ ] 限制内存缓存大小（memCacheWidth: 400）
- [ ] 包含Widget测试

**技术细节**:
```dart
class AppImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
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
      memCacheWidth: 400,
      maxHeightDiskCache: 600,
      fadeInDuration: Duration(milliseconds: 300),
    );
  }
}
```

**相关文件**: design.md Performance Optimization

---

### [ ] TASK-3.4: 创建ActivityCard组件

**文件**:
- `frontend/lib/widgets/activity_card.dart` (create)

**需求映射**: US-3.1 活动列表优化

**描述**: 创建精美的活动卡片组件

**验收标准**:
- [ ] 使用Card组件，圆角12dp
- [ ] 16:9图片区域使用AspectRatio
- [ ] 使用AppImage加载图片
- [ ] 显示活动标题（最多2行，省略号）
- [ ] 显示地点信息（图标+文字）
- [ ] 显示时间信息
- [ ] InkWell点击效果
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试

**技术细节**:
```dart
class ActivityCard extends StatelessWidget {
  final HeritageActivity activity;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: AppImage(
                imageUrl: activity.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    activity.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 16),
                      SizedBox(width: 4),
                      Text(activity.location),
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

**相关文件**: app/lib/widgets/activity_card.dart, design.md Core Components

---

### ⚡ [ ] TASK-3.5: 创建ExhibitionCard组件

**文件**:
- `frontend/lib/widgets/exhibition_card.dart` (create)

**需求映射**: US-4.1 展览列表和详情

**描述**: 创建展览卡片组件（类似ActivityCard）

**验收标准**:
- [ ] 复用ActivityCard的设计模式
- [ ] 显示展览封面图
- [ ] 显示展览名称和简介
- [ ] 显示展览时间和地点
- [ ] Card布局美观统一
- [ ] 包含Widget测试

**并行提示**: 可与TASK-3.4同时开发，设计模式相同

**相关文件**: design.md Screen Specifications

---

### ⚡ [ ] TASK-3.6: 创建PostCard组件

**文件**:
- `frontend/lib/widgets/post_card.dart` (create)

**需求映射**: US-6.1 社区帖子列表

**描述**: 创建社区帖子卡片组件

**验收标准**:
- [ ] 显示作者头像和昵称
- [ ] 显示帖子标题和内容摘要
- [ ] 显示帖子图片（如有，最多3张）
- [ ] 显示点赞/评论/分享数量
- [ ] 点击跳转到详情页
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试

**并行提示**: 可与TASK-3.4同时开发

**相关文件**: design.md Screen Specifications

---

## Phase 4: 底部导航和主框架 (2天)

### [ ] TASK-4.1: 创建MainBottomNav组件

**文件**:
- `frontend/lib/widgets/main_bottom_nav.dart` (create)

**需求映射**: US-1.2 底部导航栏优化

**描述**: 使用Material Design 3的NavigationBar组件

**验收标准**:
- [ ] 使用NavigationBar（非BottomNavigationBar）
- [ ] 4个导航项：首页/交易/资产/我的
- [ ] 使用outlined和filled图标区分选中状态
- [ ] 导航项有点击动画效果
- [ ] 选中状态有明显视觉反馈
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试

**技术细节**:
```dart
class MainBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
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
    );
  }
}
```

**相关文件**: app/lib/screens/main_screen.dart, design.md Core Components

---

### [ ] TASK-4.2: 创建MainScreen主框架

**文件**:
- `frontend/lib/screens/main_screen.dart` (create)

**需求映射**: US-1.2 底部导航栏优化

**描述**: 创建主框架，集成底部导航和页面切换

**验收标准**:
- [ ] 使用Scaffold + MainBottomNav
- [ ] 使用IndexedStack保持页面状态
- [ ] 页面切换平滑无卡顿
- [ ] 保持当前页面滚动位置
- [ ] 4个页面占位符（HomeScreen/TradeScreen/WalletScreen/ProfileScreen）
- [ ] 包含Widget测试

**技术细节**:
```dart
class MainScreen extends StatefulWidget {
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    HomeScreen(),        // 首页 (非遗资产市场)
    TradeScreen(),       // 交易
    WalletScreen(),      // 资产
    ProfileScreen(),     // 我的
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

**相关文件**: design.md Navigation Design

---

## Phase 5: Mock数据服务层 (2-3天)

### [ ] TASK-5.1: 创建MockActivityService

**文件**:
- `frontend/lib/services/mock/mock_activity_service.dart` (create)

**需求映射**: Technical Requirements - Mock Data

**描述**: 创建活动数据Mock服务，模拟网络延迟和错误

**验收标准**:
- [ ] 单例模式实现
- [ ] initializeMockData()初始化至少20条数据
- [ ] 使用picsum.photos占位图片
- [ ] getActivities()模拟200-500ms延迟
- [ ] 模拟5%网络错误率
- [ ] 支持ActivityFilter筛选（all/upcoming/ongoing）
- [ ] getActivityById()获取单条数据
- [ ] 数据多样化（不同状态/类型/时间）
- [ ] 包含单元测试

**技术细节**:
```dart
class MockActivityService {
  static final MockActivityService _instance = MockActivityService._internal();
  factory MockActivityService() => _instance;
  MockActivityService._internal();

  final List<HeritageActivity> _activities = [];

  void initializeMockData() {
    if (_activities.isNotEmpty) return;

    final now = DateTime.now();
    _activities.addAll([
      HeritageActivity(
        id: '1',
        title: '苗族银饰制作工艺展示',
        description: '传统苗族银饰锻造技艺现场展示...',
        imageUrl: 'https://picsum.photos/seed/activity1/400/300',
        location: '贵州省黔东南州',
        startDate: now.add(Duration(days: 7)),
        endDate: now.add(Duration(days: 9)),
        category: '传统技艺',
        participants: 156,
        maxParticipants: 200,
        status: ActivityStatus.upcoming,
      ),
      // ... 至少20条数据
    ]);
  }

  Future<List<HeritageActivity>> getActivities({
    ActivityFilter filter = ActivityFilter.all,
  }) async {
    await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(200)));

    if (Random().nextDouble() < 0.05) {
      throw NetworkException('网络连接失败');
    }

    // 筛选逻辑...
  }
}
```

**相关文件**: app/lib/services/community_service.dart, design.md Mock Data Service

---

### ⚡ [ ] TASK-5.2: 创建MockExhibitionService

**文件**:
- `frontend/lib/services/mock/mock_exhibition_service.dart` (create)

**需求映射**: Technical Requirements - Mock Data

**描述**: 创建展览数据Mock服务（模式同TASK-5.1）

**验收标准**:
- [ ] 单例模式，至少20条展览数据
- [ ] 模拟网络延迟和错误
- [ ] 支持筛选功能
- [ ] 包含单元测试

**并行提示**: 可与TASK-5.1同时开发，模式相同

---

### ⚡ [ ] TASK-5.3: 创建MockCommunityService

**文件**:
- `frontend/lib/services/mock/mock_community_service.dart` (create)

**需求映射**: Technical Requirements - Mock Data

**描述**: 创建社区帖子Mock服务（模式同TASK-5.1）

**验收标准**:
- [ ] 单例模式，至少20条帖子数据
- [ ] 模拟网络延迟和错误
- [ ] 支持获取帖子列表/详情/评论
- [ ] 包含单元测试

**并行提示**: 可与TASK-5.1同时开发，可参考app/lib/services/community_service.dart

**相关文件**: app/lib/services/community_service.dart

---

### ⚡ [ ] TASK-5.4: 创建MockCourseService

**文件**:
- `frontend/lib/services/mock/mock_course_service.dart` (create)

**需求映射**: US-5.1 课程列表优化

**描述**: 创建课程数据Mock服务

**验收标准**:
- [ ] 单例模式，至少20条课程数据
- [ ] 包含讲师/评分/学习人数/时长
- [ ] 模拟网络延迟和错误
- [ ] 支持搜索和分类筛选
- [ ] 包含单元测试

**并行提示**: 可与TASK-5.1同时开发

---

## Phase 6: Provider状态管理层 (2-3天)

### [ ] TASK-6.1: 创建ActivityProvider

**文件**:
- `frontend/lib/providers/activity_provider.dart` (create)

**需求映射**: US-3.1 活动列表优化, Design - State Management

**描述**: 创建ActivityProvider管理活动数据状态

**验收标准**:
- [ ] 继承ChangeNotifier
- [ ] 依赖MockActivityService
- [ ] 管理activities列表、isLoading、error状态
- [ ] fetchActivities()方法加载数据
- [ ] refreshActivities()方法刷新数据
- [ ] 完善的错误处理（NetworkException, DataException）
- [ ] 正确的notifyListeners()调用时机
- [ ] 包含单元测试验证状态转换

**技术细节**:
```dart
class ActivityProvider extends ChangeNotifier {
  final MockActivityService _service = MockActivityService();

  List<HeritageActivity> _activities = [];
  bool _isLoading = false;
  String? _error;

  List<HeritageActivity> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchActivities() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activities = await _service.getActivities();
    } on NetworkException catch (e) {
      _error = '网络连接失败，请检查网络设置';
    } on DataException catch (e) {
      _error = '数据加载失败，请稍后重试';
    } catch (e) {
      _error = '发生未知错误：${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

**相关文件**: design.md Data Flow Design - Provider Structure

---

### ⚡ [ ] TASK-6.2: 创建ExhibitionProvider

**文件**:
- `frontend/lib/providers/exhibition_provider.dart` (create)

**需求映射**: US-4.1 展览列表和详情

**描述**: 创建ExhibitionProvider（模式同TASK-6.1）

**验收标准**:
- [ ] 复用ActivityProvider的模式
- [ ] 管理展览数据状态
- [ ] 完善错误处理
- [ ] 包含单元测试

**并行提示**: 可与TASK-6.1同时开发

---

### ⚡ [ ] TASK-6.3: 创建CommunityProvider

**文件**:
- `frontend/lib/providers/community_provider.dart` (create)

**需求映射**: US-6.1 社区帖子列表

**描述**: 创建CommunityProvider管理帖子状态

**验收标准**:
- [ ] 管理帖子列表、加载、错误状态
- [ ] 支持下拉刷新
- [ ] 包含单元测试

**并行提示**: 可与TASK-6.1同时开发

---

## Phase 7: 首页实现 (3天)

### [ ] TASK-7.1: 创建BannerCarousel组件

**文件**:
- `frontend/lib/widgets/banner_carousel.dart` (create)

**需求映射**: US-2.2 轮播图组件

**描述**: 创建自动轮播图组件

**验收标准**:
- [ ] 使用carousel_slider库
- [ ] 16:9宽高比
- [ ] 自动轮播（3秒间隔）
- [ ] 显示页码指示器
- [ ] 支持手动滑动切换
- [ ] 图片加载使用AppImage
- [ ] 点击跳转到详情页
- [ ] 包含Widget测试

**技术细节**:
```dart
class BannerCarousel extends StatelessWidget {
  final List<BannerItem> items;

  @override
  Widget build(BuildContext context) {
    return CarouselSlider(
      options: CarouselOptions(
        aspectRatio: 16 / 9,
        autoPlay: true,
        autoPlayInterval: Duration(seconds: 3),
        enlargeCenterPage: true,
      ),
      items: items.map((item) {
        return Builder(
          builder: (BuildContext context) {
            return GestureDetector(
              onTap: () => _navigateToDetail(context, item),
              child: AppImage(
                imageUrl: item.imageUrl,
                fit: BoxFit.cover,
              ),
            );
          },
        );
      }).toList(),
    );
  }
}
```

**相关文件**: design.md Screen Specifications - Home Screen

---

### [ ] TASK-7.2: 创建QuickActionsGrid组件

**文件**:
- `frontend/lib/widgets/quick_actions_grid.dart` (create)

**需求映射**: US-2.1 首页布局优化 - 快捷功能入口

**描述**: 创建4列功能快捷入口网格

**验收标准**:
- [ ] GridView 4列布局
- [ ] 显示图标和文字
- [ ] 点击跳转到对应页面
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试

**技术细节**:
```dart
class QuickActionsGrid extends StatelessWidget {
  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        childAspectRatio: 1,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return InkWell(
          onTap: action.onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(action.icon, size: 32),
              SizedBox(height: 8),
              Text(action.label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        );
      },
    );
  }
}
```

---

### [ ] TASK-7.3: 实现HomeScreen

**文件**:
- `frontend/lib/screens/home_screen.dart` (create)

**需求映射**: US-2.1 首页布局优化

**描述**: 组合Banner、快捷入口、推荐活动实现完整首页

**验收标准**:
- [ ] 使用CustomScrollView + Slivers
- [ ] 集成BannerCarousel
- [ ] 集成QuickActionsGrid
- [ ] 集成推荐活动列表（使用ActivityCard）
- [ ] 支持RefreshIndicator下拉刷新
- [ ] 加载状态显示LoadingWidget
- [ ] 错误状态显示ErrorWidget
- [ ] AppBar标题"HRC非遗通"
- [ ] 包含Widget测试

**技术细节**:
```dart
class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ActivityProvider>().fetchActivities();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('HRC非遗通')),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: Consumer<ActivityProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading && provider.activities.isEmpty) {
              return LoadingWidget();
            }

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: BannerCarousel(items: _banners)),
                SliverToBoxAdapter(child: QuickActionsGrid(actions: _quickActions)),
                SliverPadding(
                  padding: EdgeInsets.all(16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => ActivityCard(activity: provider.activities[index]),
                      childCount: provider.activities.length,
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
}
```

**相关文件**: design.md Screen Design Specifications - Home Screen

---

## Phase 8: 活动页面实现 (2-3天)

### [ ] TASK-8.1: 实现ActivitiesScreen

**文件**:
- `frontend/lib/screens/activities_screen.dart` (create)

**需求映射**: US-3.1 活动列表优化

**描述**: 实现活动列表页面，支持筛选和刷新

**验收标准**:
- [ ] 使用Consumer<ActivityProvider>监听状态
- [ ] 加载状态显示LoadingWidget
- [ ] 错误状态显示ErrorWidget（带重试）
- [ ] 空状态显示EmptyWidget
- [ ] 列表使用ListView.builder
- [ ] 支持RefreshIndicator刷新
- [ ] AppBar包含筛选按钮
- [ ] 包含Widget测试

**技术细节**:
```dart
class ActivitiesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('非遗活动'),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
      ),
      body: Consumer<ActivityProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.activities.isEmpty) {
            return LoadingWidget();
          }

          if (provider.error != null) {
            return AppErrorWidget(
              type: ErrorType.network,
              message: provider.error!,
              onRetry: provider.fetchActivities,
            );
          }

          if (provider.activities.isEmpty) {
            return AppErrorWidget(
              type: ErrorType.empty,
              message: '暂无活动',
            );
          }

          return RefreshIndicator(
            onRefresh: provider.refreshActivities,
            child: ListView.builder(
              itemCount: provider.activities.length,
              itemBuilder: (context, index) {
                return ActivityCard(activity: provider.activities[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
```

**相关文件**: design.md Screen Specifications - Activity List Screen

---

### [ ] TASK-8.2: 创建FilterBottomSheet组件

**文件**:
- `frontend/lib/widgets/filter_bottom_sheet.dart` (create)

**需求映射**: US-3.2 活动筛选功能

**描述**: 创建底部筛选面板

**验收标准**:
- [ ] showModalBottomSheet弹出
- [ ] 显示活动类型选项
- [ ] 显示地区选项
- [ ] 显示时间范围选项
- [ ] 支持重置筛选条件
- [ ] 应用筛选后关闭面板
- [ ] 平滑弹出动画
- [ ] 包含Widget测试

**技术细节**:
```dart
class FilterBottomSheet extends StatefulWidget {
  final ActivityFilter initialFilter;
  final ValueChanged<ActivityFilter> onApply;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 筛选选项...
          Row(
            children: [
              TextButton(
                onPressed: _reset,
                child: Text('重置'),
              ),
              Spacer(),
              ElevatedButton(
                onPressed: () {
                  widget.onApply(_filter);
                  Navigator.pop(context);
                },
                child: Text('应用'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
```

---

### [ ] TASK-8.3: 实现ActivityDetailScreen

**文件**:
- `frontend/lib/screens/activity_detail_screen.dart` (create)

**需求映射**: US-3.1 Acceptance Criteria - 活动详情页

**描述**: 实现活动详情页面

**验收标准**:
- [ ] 显示活动大图（可滑动查看多图）
- [ ] 显示活动标题和描述
- [ ] 显示时间、地点、类别
- [ ] 显示参与人数/名额
- [ ] 支持收藏操作
- [ ] 支持分享操作
- [ ] 支持报名操作（UI占位）
- [ ] 包含Widget测试

---

## Phase 9: 展览和社区页面 (3天)

### ⚡ [ ] TASK-9.1: 实现ExhibitionsScreen

**文件**:
- `frontend/lib/screens/exhibitions_screen.dart` (create)

**需求映射**: US-4.1 展览列表和详情

**描述**: 实现展览列表页面（模式同ActivitiesScreen）

**验收标准**:
- [ ] 使用Consumer<ExhibitionProvider>
- [ ] 支持加载/错误/空状态
- [ ] 使用ExhibitionCard展示
- [ ] 支持下拉刷新
- [ ] 包含Widget测试

**并行提示**: 可与TASK-9.2同时开发

---

### ⚡ [ ] TASK-9.2: 实现CommunityScreen

**文件**:
- `frontend/lib/screens/community_screen.dart` (create)

**需求映射**: US-6.1 社区帖子列表

**描述**: 实现社区帖子列表页面

**验收标准**:
- [ ] 使用Consumer<CommunityProvider>
- [ ] 使用PostCard展示帖子
- [ ] 支持下拉刷新
- [ ] 浮动按钮跳转发布页面
- [ ] 包含Widget测试

**并行提示**: 可与TASK-9.1同时开发

**相关文件**: app/lib/screens/community_screen.dart (可复用布局)

---

### [ ] TASK-9.3: 实现ExhibitionDetailScreen

**文件**:
- `frontend/lib/screens/exhibition_detail_screen.dart` (create)

**需求映射**: US-4.1 Acceptance Criteria - 展览详情

**描述**: 实现展览详情页面

**验收标准**:
- [ ] 展览大图轮播
- [ ] 详细介绍文本
- [ ] 时间地点信息
- [ ] 支持分享和收藏
- [ ] 包含Widget测试

---

## Phase 10: 个人中心和设置 (2天)

### [ ] TASK-10.1: 实现ProfileScreen

**文件**:
- `frontend/lib/screens/profile_screen.dart` (create)

**需求映射**: US-7.1 个人主页UI优化

**描述**: 实现个人中心页面

**验收标准**:
- [ ] 显示用户头像和昵称（Mock数据）
- [ ] 显示用户等级和积分（Mock数据）
- [ ] 功能菜单列表（我的收藏/我的活动/设置等）
- [ ] 整体设计美观统一
- [ ] 适配亮色/暗色主题
- [ ] 包含Widget测试

**技术细节**:
```dart
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildUserHeader(),
            ),
          ),
          SliverList(
            delegate: SliverChildListDelegate([
              _buildMenuItem(Icons.favorite, '我的收藏'),
              _buildMenuItem(Icons.event, '我的活动'),
              _buildMenuItem(Icons.settings, '设置'),
              // ... 更多菜单项
            ]),
          ),
        ],
      ),
    );
  }
}
```

---

### [ ] TASK-10.2: 实现SettingsScreen

**文件**:
- `frontend/lib/screens/settings_screen.dart` (create)

**需求映射**: US-1.1 主题切换功能

**描述**: 实现设置页面，包含主题切换

**验收标准**:
- [ ] 主题模式切换（跟随系统/亮色/暗色）
- [ ] 使用Consumer<AppProvider>
- [ ] SwitchListTile或RadioListTile选择主题
- [ ] 切换实时生效
- [ ] 包含Widget测试

**技术细节**:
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
              ListTile(title: Text('主题设置', style: Theme.of(context).textTheme.titleSmall)),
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

---

## Phase 11: 集成测试和优化 (2-3天)

### [ ] TASK-11.1: 创建集成测试

**文件**:
- `frontend/test/integration/app_test.dart` (create)

**需求映射**: Design - Testing Strategy

**描述**: 创建关键用户流程的集成测试

**验收标准**:
- [ ] 测试启动到首页流程
- [ ] 测试底部导航切换流程
- [ ] 测试活动列表加载流程
- [ ] 测试主题切换流程
- [ ] 测试下拉刷新流程
- [ ] 所有测试通过

**技术细节**:
```dart
void main() {
  testWidgets('Complete app navigation flow', (tester) async {
    await tester.pumpWidget(MyApp());
    await tester.pumpAndSettle();

    // 验证首页加载
    expect(find.text('HRC非遗通'), findsOneWidget);

    // 测试底部导航
    await tester.tap(find.text('活动'));
    await tester.pumpAndSettle();
    expect(find.text('非遗活动'), findsOneWidget);

    // 测试主题切换
    // ...
  });
}
```

**相关文件**: design.md Testing Strategy

---

### [ ] TASK-11.2: 性能优化验证

**文件**:
- `frontend/test/performance/performance_test.dart` (create)

**需求映射**: Technical Requirements - Performance Requirements

**描述**: 验证性能指标是否达标

**验收标准**:
- [ ] 首屏加载时间 < 1.5秒（使用TimelineTask）
- [ ] 列表滚动帧率 ≥ 55fps（使用Flutter DevTools）
- [ ] 图片懒加载正常工作
- [ ] Provider Selector避免不必要rebuild
- [ ] 无内存泄漏
- [ ] 生成性能测试报告

**技术细节**:
```dart
void main() {
  test('Home screen initial load performance', () async {
    final timeline = await timelineTask(() async {
      // 模拟首屏加载
    });

    final duration = timeline.duration;
    expect(duration.inMilliseconds, lessThan(1500));
  });
}
```

**相关文件**: design.md Performance Optimization

---

### [ ] TASK-11.3: 无障碍功能验证

**文件**:
- `frontend/test/accessibility/a11y_test.dart` (create)

**需求映射**: US-1.1 Acceptance Criteria - 无障碍功能

**描述**: 验证无障碍功能是否符合要求

**验收标准**:
- [ ] 所有交互元素触摸目标 ≥ 44x44dp
- [ ] 色彩对比度 ≥ 4.5:1（使用accessibility_tools）
- [ ] 支持字体缩放100%-200%无布局溢出
- [ ] 所有图片有Semantics标签
- [ ] 所有按钮有Semantics标签
- [ ] 生成无障碍测试报告

**技术细节**:
```dart
void main() {
  testWidgets('Touch target size validation', (tester) async {
    await tester.pumpWidget(MyApp());

    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpAndSettle();

    // 验证所有可点击元素尺寸
    expect(tester.getSize(find.byType(ElevatedButton)).width, greaterThanOrEqualTo(44));

    handle.dispose();
  });
}
```

---

### [ ] TASK-11.4: 文档和README

**文件**:
- `frontend/README.md` (create)
- `frontend/DEVELOPMENT.md` (create)

**需求映射**: Project Documentation

**描述**: 创建项目文档和开发指南

**验收标准**:
- [ ] README.md包含项目简介
- [ ] README.md包含快速开始指南
- [ ] README.md包含目录结构说明
- [ ] DEVELOPMENT.md包含开发环境配置
- [ ] DEVELOPMENT.md包含代码规范
- [ ] DEVELOPMENT.md包含测试指南
- [ ] 包含从app/复用代码的说明

**技术细节**:
```markdown
# HRC非遗通前端 - Frontend UI Optimization

## 项目简介
本项目是HRC非遗通平台的前端UI优化版本，基于Flutter框架和Material Design 3设计系统。

## 快速开始
1. 安装依赖: `flutter pub get`
2. 运行应用: `flutter run`
3. 运行测试: `flutter test`

## 目录结构
- lib/screens/ - 页面组件
- lib/widgets/ - 可复用UI组件
- lib/providers/ - 状态管理
- lib/services/mock/ - Mock数据服务
- lib/theme/ - 主题配置

## 代码复用
本项目复用app/目录下的以下组件：
- Theme colors: `app/lib/theme/colors.dart`
- Models: `app/lib/models/*`
- Service patterns: `app/lib/services/*`
```

---

## 📊 任务统计

### 总览
- **总任务数**: 35个
- **总估算时间**: 18-24天
- **可并行任务**: 15个（标记⚡）
- **关键路径任务**: 20个

### 按Phase统计
| Phase | 任务数 | 估算时间 | 可并行 |
|-------|--------|----------|--------|
| Phase 1 | 2 | 1天 | 0 |
| Phase 2 | 3 | 1-2天 | 0 |
| Phase 3 | 6 | 3-4天 | 3 |
| Phase 4 | 2 | 2天 | 0 |
| Phase 5 | 4 | 2-3天 | 3 |
| Phase 6 | 3 | 2-3天 | 2 |
| Phase 7 | 3 | 3天 | 0 |
| Phase 8 | 3 | 2-3天 | 0 |
| Phase 9 | 3 | 3天 | 2 |
| Phase 10 | 2 | 2天 | 0 |
| Phase 11 | 4 | 2-3天 | 0 |

### 按文件类型统计
- **Widgets**: 10个任务
- **Screens**: 9个任务
- **Providers**: 4个任务
- **Services**: 4个任务
- **Theme/Config**: 3个任务
- **Tests**: 4个任务
- **Documentation**: 1个任务

---

## 🎯 优先级建议

### P0 - 必须完成（MVP）
- Phase 1-4: 基础框架和导航
- TASK-3.1, 3.2, 3.4: 核心UI组件
- TASK-5.1, 6.1: 活动数据流
- TASK-7.3, 8.1: 首页和活动页面

### P1 - 应该完成（完整体验）
- TASK-3.5, 3.6: 展览和社区卡片
- Phase 9: 展览和社区页面
- Phase 10: 个人中心
- TASK-7.1, 7.2: Banner和快捷入口

### P2 - 可以延后（优化项）
- TASK-8.2: 筛选面板
- TASK-11.2, 11.3: 性能和无障碍测试

---

## 📋 验收检查清单

### 功能完整性
- [ ] 所有User Stories对应功能实现
- [ ] 5个主要页面全部完成
- [ ] 底部导航和页面切换正常
- [ ] 主题切换功能正常
- [ ] Mock数据服务正常

### 质量标准
- [ ] 所有Widget有对应测试
- [ ] 单元测试覆盖率 ≥ 80%
- [ ] Widget测试覆盖率 ≥ 60%
- [ ] 集成测试覆盖关键流程
- [ ] 性能指标达标
- [ ] 无障碍功能达标

### 代码质量
- [ ] 遵循Flutter/Dart代码规范
- [ ] 复用app/目录组件
- [ ] 无lint警告
- [ ] 代码注释覆盖率 ≥ 60%

---

**文档状态**: ✅ **READY FOR VALIDATION**
**下一步**: 运行 spec-task-validator 验证任务质量
**维护人**: HRC Frontend Team
**最后更新**: 2025-10-01
