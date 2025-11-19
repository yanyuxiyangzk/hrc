# Design Document - Frontend UI Optimization

> **文档版本**: v1.0
> **创建日期**: 2025-10-01
> **基于需求**: requirements.md v1.0
> **项目**: HRC非遗通平台 - 前端UI优化
> **负责人**: Frontend Team

---

## 📖 Introduction

### Purpose
本设计文档详细说明HRC非遗通平台前端UI优化的技术实现方案，包括系统架构、组件设计、数据流和代码复用策略。

### Scope
设计范围覆盖：
- Flutter应用架构设计（基于app/目录现有架构）
- Material Design 3主题系统设计
- 核心UI组件库设计
- Mock数据服务层设计
- 状态管理设计（Provider）
- 页面导航和路由设计

### Design Principles
1. **代码复用优先**: 最大化复用app/lib/目录下现有组件和架构
2. **渐进式优化**: 在现有基础上优化，而非重写
3. **组件化**: 构建可复用的UI组件库
4. **性能优先**: 所有设计决策考虑性能影响
5. **可测试性**: 设计支持单元测试和Widget测试

---

## 🏗️ System Architecture

### High-Level Architecture

```mermaid
graph TB
    subgraph "Presentation Layer"
        A[Screens] --> B[Widgets]
        B --> C[Theme System]
    end

    subgraph "Business Logic Layer"
        D[Providers] --> E[Use Cases]
    end

    subgraph "Data Layer"
        F[Repositories] --> G[Data Sources]
        G --> H[Mock Services]
        G --> I[Local Storage]
    end

    A --> D
    D --> F

    style A fill:#8B4513,color:#fff
    style H fill:#DAA520,color:#fff
    style C fill:#D2B48C,color:#333
```

### Architecture Layers

#### 1. Presentation Layer（展示层）
**责任**: UI渲染和用户交互
- **Screens**: 完整页面组件（复用app/lib/screens/*)
- **Widgets**: 可复用UI组件（复用app/lib/widgets/*)
- **Theme System**: Material Design 3主题配置

**技术选型**:
- Material Design 3 组件
- 自定义Widget扩展
- 响应式布局（MediaQuery）

#### 2. Business Logic Layer（业务逻辑层）
**责任**: 状态管理和业务逻辑
- **Providers**: ChangeNotifier状态管理（复用app/lib/providers/*)
- **Use Cases**: 业务用例封装

**技术选型**:
- Provider 6.1.2
- ChangeNotifier
- Consumer/Selector优化

#### 3. Data Layer（数据层）
**责任**: 数据获取和缓存
- **Repositories**: 数据仓储模式
- **Data Sources**: Mock数据源
- **Local Storage**: SharedPreferences (仅主题设置)

**技术选型**:
- 100% Mock数据（参考app/lib/services/*)
- SharedPreferences (主题持久化)
- Future延迟模拟网络请求

---

## 🎨 UI Component Design

### Component Hierarchy

```mermaid
graph TD
    A[App Root] --> B[Theme Provider]
    B --> C[Main Screen]
    C --> D[Bottom Navigation Bar]

    D --> E1[Home Screen]
    D --> E2[Activities Screen]
    D --> E3[Exhibitions Screen]
    D --> E4[Community Screen]
    D --> E5[Profile Screen]

    E1 --> F[Reusable Widgets]
    F --> G1[Banner Widget]
    F --> G2[Activity Card]
    F --> G3[Exhibition Card]
    F --> G4[Post Card]
    F --> G5[Loading Widget]
    F --> G6[Error Widget]

    style A fill:#8B4513,color:#fff
    style F fill:#DAA520,color:#fff
```

### Core Components Design

#### 1. Theme System（主题系统）

**文件**: `frontend/lib/theme/app_theme.dart`

**设计**:
```dart
class AppTheme {
  // 复用app/lib/theme/colors.dart的颜色定义
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary, // #8B4513
      brightness: Brightness.light,
    ),

    // 文本主题
    textTheme: TextTheme(
      displayLarge: TextStyle(...),
      bodyLarge: TextStyle(...),
    ),

    // 组件主题
    cardTheme: CardTheme(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    ),

    appBarTheme: AppBarTheme(...),
    bottomNavigationBarTheme: BottomNavigationBarTheme(...),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
    ),
    // ... 暗色主题配置
  );
}
```

**复用策略**:
- ✅ 复用 `app/lib/theme/colors.dart` 的所有颜色定义
- ✅ 扩展为完整的Material Design 3主题
- ✅ 添加暗色模式支持

#### 2. Bottom Navigation Bar（底部导航栏）

**文件**: `frontend/lib/widgets/main_bottom_nav.dart`

**设计**:
```dart
class MainBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationBar( // Material Design 3组件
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

**复用策略**:
- ✅ 复用 `app/lib/screens/main_screen.dart` 的页面切换逻辑
- 🔄 升级为Material Design 3的NavigationBar组件
- ✨ 添加平滑过渡动画

#### 3. Activity Card（活动卡片）

**文件**: `frontend/lib/widgets/activity_card.dart`

**设计**:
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
            // 图片区域
            AspectRatio(
              aspectRatio: 16 / 9,
              child: CachedNetworkImage(
                imageUrl: activity.imageUrl,
                placeholder: (context, url) => ShimmerPlaceholder(),
                errorWidget: (context, url, error) => ErrorPlaceholder(),
                fit: BoxFit.cover,
              ),
            ),

            // 信息区域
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

**复用策略**:
- ✅ 复用 `app/lib/widgets/activity_card.dart` 的数据模型
- 🔄 优化布局和视觉设计
- ✨ 添加Shimmer加载动画

#### 4. Loading Widget（加载组件）

**文件**: `frontend/lib/widgets/common/loading_widget.dart`

**设计**: 直接复用 `app/lib/widgets/loading_widget.dart`，微调样式

```dart
// 复用现有组件
export 'package:app/lib/widgets/loading_widget.dart';

// 或创建优化版本
class EnhancedLoadingWidget extends StatelessWidget {
  // 在原有基础上添加Material Design 3样式
}
```

---

## 📊 Data Flow Design

### Data Flow Architecture

```mermaid
sequenceDiagram
    participant UI as Screen/Widget
    participant P as Provider
    participant R as Repository
    participant DS as MockDataSource
    participant LS as LocalStorage

    UI->>P: 请求数据
    P->>R: fetchData()
    R->>DS: getMockData()
    DS-->>DS: await Future.delayed(300ms)
    DS-->>R: 返回Mock数据
    R-->>P: 返回数据
    P->>P: notifyListeners()
    P-->>UI: 更新UI

    Note over UI,LS: 主题设置持久化流程
    UI->>P: changeTheme()
    P->>LS: saveThemeMode()
    LS-->>P: 保存成功
    P->>P: notifyListeners()
    P-->>UI: 更新UI
```

### State Management Pattern

#### Provider Structure

**文件**: `frontend/lib/providers/`

```dart
// 1. App Provider (全局状态)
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

// 2. Activity Provider (活动数据)
class ActivityProvider extends ChangeNotifier {
  final ActivityRepository _repository;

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
      _activities = await _repository.getActivities();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshActivities() async {
    // 刷新逻辑
  }
}
```

**复用策略**:
- ✅ 复用 `app/lib/providers/` 中的Provider结构
- 🔄 添加更完善的错误处理和加载状态
- ✨ 优化notifyListeners()调用时机

---

## 🗂️ Mock Data Service Design

### Mock Data Architecture

```mermaid
graph LR
    A[Repository] --> B[MockDataSource]
    B --> C[Mock Data Store]
    C --> D[Activities Data]
    C --> E[Exhibitions Data]
    C --> F[Community Data]
    C --> G[Courses Data]

    B --> H[Delay Simulator]
    H --> I[200-500ms Random]

    style B fill:#DAA520,color:#fff
    style C fill:#D2B48C,color:#333
```

### Mock Service Implementation

**文件结构**:
```
frontend/lib/services/mock/
├── mock_activity_service.dart
├── mock_exhibition_service.dart
├── mock_community_service.dart
├── mock_course_service.dart
└── mock_data_generator.dart
```

**示例实现** (基于app/lib/services/community_service.dart):

```dart
class MockActivityService {
  static final MockActivityService _instance = MockActivityService._internal();
  factory MockActivityService() => _instance;
  MockActivityService._internal();

  final List<HeritageActivity> _activities = [];

  // 初始化Mock数据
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
      // ... 更多Mock数据（至少20条）
    ]);
  }

  // 模拟网络请求获取活动列表
  Future<List<HeritageActivity>> getActivities({
    ActivityFilter filter = ActivityFilter.all,
  }) async {
    // 模拟网络延迟
    await Future.delayed(Duration(milliseconds: 300 + Random().nextInt(200)));

    // 模拟5%网络错误率
    if (Random().nextDouble() < 0.05) {
      throw NetworkException('网络连接失败');
    }

    // 根据筛选条件返回数据
    List<HeritageActivity> filtered;
    switch (filter) {
      case ActivityFilter.all:
        filtered = List.from(_activities);
        break;
      case ActivityFilter.upcoming:
        filtered = _activities.where((a) => a.status == ActivityStatus.upcoming).toList();
        break;
      // ... 其他筛选逻辑
    }

    return filtered;
  }

  // 模拟获取活动详情
  Future<HeritageActivity?> getActivityById(String id) async {
    await Future.delayed(Duration(milliseconds: 200));

    try {
      return _activities.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }
}
```

**Mock数据要求**:
- ✅ 每个服务至少20条Mock数据
- ✅ 数据多样化（不同状态、类型、时间）
- ✅ 模拟网络延迟（200-500ms随机）
- ✅ 模拟5%错误率
- ✅ 使用占位图片服务（picsum.photos）

**复用策略**:
- ✅ 完全复用 `app/lib/services/community_service.dart` 的Mock数据模式
- ✅ 复用 `app/lib/services/activity_service.dart` 的数据结构
- 🔄 统一Mock数据初始化接口

---

## 🎯 Screen Design Specifications

### 1. Home Screen（首页）

**文件**: `frontend/lib/screens/home_screen.dart`

**布局设计**:
```
┌─────────────────────────────────┐
│  AppBar: "HRC非遗通"             │
├─────────────────────────────────┤
│  ┌───────────────────────────┐  │
│  │   Banner轮播图 (16:9)      │  │ <- 自动轮播
│  └───────────────────────────┘  │
│                                  │
│  快捷功能入口 (4列网格)          │
│  ┌────┐ ┌────┐ ┌────┐ ┌────┐  │
│  │上链│ │基金│ │大厅│ │活动│  │
│  └────┘ └────┘ └────┘ └────┘  │
│                                  │
│  推荐活动                        │
│  ┌───────────────────────────┐  │
│  │ Activity Card 1           │  │
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │ Activity Card 2           │  │
│  └───────────────────────────┘  │
│  ...                            │
└─────────────────────────────────┘
```

**组件组合**:
```dart
class HomeScreen extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('HRC非遗通')),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          slivers: [
            // Banner轮播
            SliverToBoxAdapter(
              child: BannerCarousel(items: _banners),
            ),

            // 快捷入口
            SliverToBoxAdapter(
              child: QuickActionsGrid(actions: _quickActions),
            ),

            // 推荐活动
            SliverPadding(
              padding: EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => ActivityCard(activity: _activities[index]),
                  childCount: _activities.length,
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

### 2. Activity List Screen（活动列表）

**文件**: `frontend/lib/screens/activities_screen.dart`

**布局设计**:
```
┌─────────────────────────────────┐
│  AppBar + 筛选按钮               │
├─────────────────────────────────┤
│  [全部] [即将开始] [进行中]      │ <- Tab筛选
├─────────────────────────────────┤
│  ┌───────────────────────────┐  │
│  │ Activity Card 1           │  │
│  └───────────────────────────┘  │
│  ┌───────────────────────────┐  │
│  │ Activity Card 2           │  │
│  └───────────────────────────┘  │
│  ...                            │
│  [加载更多...]                  │
└─────────────────────────────────┘
```

**状态管理**:
```dart
class ActivitiesScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<ActivityProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.activities.isEmpty) {
          return LoadingWidget();
        }

        if (provider.error != null) {
          return ErrorWidget(
            message: provider.error!,
            onRetry: provider.fetchActivities,
          );
        }

        if (provider.activities.isEmpty) {
          return EmptyWidget(message: '暂无活动');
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
    );
  }
}
```

### 3. Community Screen（社区）

**文件**: `frontend/lib/screens/community_screen.dart`

**设计**: 完全复用 `app/lib/screens/community_screen.dart`，仅优化样式

---

## 🔌 Integration with Existing Code

### Code Reuse Strategy

#### 从app/目录复用的组件:

| 组件类型 | 原文件路径 | 复用方式 |
|---------|-----------|---------|
| **主题颜色** | `app/lib/theme/colors.dart` | ✅ 直接复用所有颜色定义 |
| **加载组件** | `app/lib/widgets/loading_widget.dart` | ✅ 直接复用LoadingWidget/LoadingOverlay |
| **错误组件** | `app/lib/widgets/error_widget.dart` | 🔄 复用逻辑，优化样式 |
| **数据模型** | `app/lib/models/*` | ✅ 直接复用所有Model类 |
| **Mock服务** | `app/lib/services/community_service.dart` | ✅ 复用Mock数据模式和结构 |
| **Provider** | `app/lib/providers/*` | 🔄 复用结构，添加错误处理 |

#### 新增/优化的组件:

| 组件 | 文件路径 | 说明 |
|-----|---------|------|
| **主题系统** | `frontend/lib/theme/app_theme.dart` | Material Design 3主题配置 |
| **导航栏** | `frontend/lib/widgets/main_bottom_nav.dart` | 升级为NavigationBar |
| **Banner组件** | `frontend/lib/widgets/banner_carousel.dart` | 新增轮播图组件 |
| **筛选面板** | `frontend/lib/widgets/filter_bottom_sheet.dart` | 优化筛选UI |

---

## 🚨 Error Handling Strategy

### Error Categories

1. **Network Errors** (模拟阶段)
   - 连接超时
   - 请求失败
   - 数据解析错误

2. **Data Validation Errors**
   - 空数据
   - 数据格式错误
   - 业务逻辑错误

3. **State Management Errors**
   - Provider状态不一致
   - 异步操作错误

4. **Widget Build Errors**
   - UI渲染错误
   - 布局溢出

### Error Handling Patterns

#### 1. Global Error Boundary
```dart
void main() {
  FlutterError.onError = (details) {
    // 记录错误
    print('Flutter Error: ${details.exception}');
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return ErrorWidget(
      message: '页面渲染失败',
      onRetry: () => runApp(MyApp()),
    );
  };

  runApp(MyApp());
}
```

#### 2. Provider-Level Error Handling
```dart
class ActivityProvider extends ChangeNotifier {
  String? _error;

  String? get error => _error;

  Future<void> fetchActivities() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _activities = await _repository.getActivities();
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

#### 3. Retry Mechanisms
```dart
class RetryHelper {
  static Future<T> withRetry<T>({
    required Future<T> Function() operation,
    int maxAttempts = 3,
    Duration delay = const Duration(seconds: 1),
  }) async {
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        return await operation();
      } catch (e) {
        if (attempt == maxAttempts) rethrow;
        await Future.delayed(delay * attempt); // 指数退避
      }
    }
    throw Exception('Retry failed');
  }
}
```

---

## 🔄 Migration Strategy

### Phase 1: Setup (1天)

**目标**: 创建frontend/目录结构并配置依赖

**步骤**:
1. 创建目录结构
```bash
mkdir -p frontend/lib/{screens,widgets,providers,services/mock,models,theme,routes}
mkdir -p frontend/test/{unit,widget,integration}
```

2. 配置pubspec.yaml
```yaml
dependencies:
  # 复用app/的依赖版本
  provider: ^6.1.2
  cached_network_image: ^3.3.1
  # ... 其他依赖
```

3. 配置包引用
```dart
// 引用app/作为路径依赖
dependencies:
  app:
    path: ../app
```

### Phase 2: Theme Migration (1天)

**目标**: 迁移主题系统到Material Design 3

**步骤**:
1. 导入现有颜色定义
```dart
import 'package:app/lib/theme/colors.dart';
```

2. 创建MD3主题
```dart
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
    ),
  );
}
```

3. 测试主题切换

### Phase 3: Component Migration (7天)

**目标**: 逐步迁移和优化UI组件

**迁移顺序**:
1. **Day 1-2**: 基础组件（LoadingWidget, ErrorWidget）
2. **Day 3-4**: 卡片组件（ActivityCard, ExhibitionCard）
3. **Day 5-6**: 页面组件（HomeScreen, ActivityListScreen）
4. **Day 7**: 集成测试和调优

### Code Reuse Decision Matrix

| Component Type | Reuse Strategy | Implementation | Example |
|---------------|----------------|----------------|---------|
| **Theme Colors** | ✅ 直接导入 | `import 'package:app/...'` | AppColors.primary |
| **Simple Widgets** | ✅ 直接复用+主题覆盖 | 传递theme参数 | LoadingWidget(color: theme.primary) |
| **Complex Screens** | 🔄 重构优化 | 提取Widget，优化状态 | ActivityScreen → 提取ActivityList Widget |
| **Services** | 🔄 扩展Mock模式 | 继承并扩展 | MockCommunityService extends CommunityService |
| **Models** | ✅ 直接复用 | `export 'package:app/...'` | HeritageActivity |
| **Providers** | 🔄 适配新架构 | 添加错误处理 | ActivityProvider with enhanced error handling |

### Rollback Plan

**Feature Flag System**:
```dart
class FeatureFlags {
  static const bool useNewUI = bool.fromEnvironment('NEW_UI', defaultValue: false);

  static Widget getHomeScreen() {
    return useNewUI
      ? NewHomeScreen()  // frontend/
      : HomeScreen();    // app/
  }
}
```

**Gradual Migration**:
- Week 1: 首页优化（可回滚）
- Week 2: 活动页面优化（可回滚）
- Week 3: 社区页面优化（可回滚）
- Week 4: 全面切换

**Rollback Triggers**:
- 性能下降 >20%
- Crash率增加 >5%
- 用户反馈负面 >30%

---

## 🚀 Performance Optimization

### Optimization Strategies

#### 1. 图片加载优化
```dart
// 使用cached_network_image
CachedNetworkImage(
  imageUrl: imageUrl,
  placeholder: (context, url) => ShimmerPlaceholder(),
  errorWidget: (context, url, error) => ErrorPlaceholder(),
  memCacheWidth: 400, // 限制内存缓存大小
  maxHeightDiskCache: 600,
)
```

#### 2. 列表性能优化
```dart
ListView.builder(
  itemCount: items.length,
  itemBuilder: (context, index) => ItemCard(items[index]),
  cacheExtent: 100, // 预加载范围
  addAutomaticKeepAlives: true,
)
```

#### 3. Provider优化
```dart
// 使用Selector避免不必要的rebuild
Selector<ActivityProvider, List<HeritageActivity>>(
  selector: (context, provider) => provider.activities,
  builder: (context, activities, child) {
    return ListView.builder(...);
  },
)
```

#### 4. 动画优化
- 使用`AnimatedBuilder`而非`setState`
- 复用`AnimationController`
- 使用`const`构造函数减少rebuild

---

## 📱 Navigation Design

### Navigation Structure

```mermaid
graph TD
    A[App Root] --> B[Main Screen]
    B --> C1[Home]
    B --> C2[Activities]
    B --> C3[Exhibitions]
    B --> C4[Community]
    B --> C5[Profile]

    C1 --> D1[Activity Detail]
    C2 --> D1
    C3 --> D2[Exhibition Detail]
    C4 --> D3[Post Detail]
    C4 --> D4[Create Post]
    C5 --> D5[Settings]

    style B fill:#8B4513,color:#fff
```

### Route Configuration

**文件**: `frontend/lib/routes/app_routes.dart`

```dart
class AppRoutes {
  static const String home = '/';
  static const String activityDetail = '/activity/:id';
  static const String exhibitionDetail = '/exhibition/:id';
  static const String postDetail = '/post/:id';
  static const String createPost = '/create-post';
  static const String settings = '/settings';

  static Map<String, WidgetBuilder> get routes => {
    home: (context) => MainScreen(),
    // ... 其他路由
  };

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    // 动态路由处理
  }
}
```

---

## 🧪 Testing Strategy

### Testing Pyramid

```
         ╱────────╲
        ╱ E2E Tests ╲      10%
       ╱────────────╲
      ╱Widget Tests  ╲    30%
     ╱────────────────╲
    ╱   Unit Tests     ╲  60%
   ╱──────────────────────╲
```

### Test Coverage Requirements

- **Unit Tests**: ≥80% (Models, Providers, Services)
- **Widget Tests**: ≥60% (Reusable Widgets)
- **Integration Tests**: ≥40% (Key User Flows)

### Example Tests

```dart
// Unit Test - Provider
testWidgets('ActivityProvider fetches activities', (tester) async {
  final provider = ActivityProvider(MockRepository());
  await provider.fetchActivities();

  expect(provider.activities.length, greaterThan(0));
  expect(provider.isLoading, false);
  expect(provider.error, isNull);
});

// Widget Test - ActivityCard
testWidgets('ActivityCard displays correctly', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: ActivityCard(activity: mockActivity),
    ),
  );

  expect(find.text(mockActivity.title), findsOneWidget);
  expect(find.byType(CachedNetworkImage), findsOneWidget);
});
```

---

## 📊 Technical Specifications

### Dependencies

```yaml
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
```

### Build Configuration

```yaml
# pubspec.yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/icons/

  fonts:
    - family: NotoSansSC
      fonts:
        - asset: fonts/NotoSansSC-Regular.ttf
        - asset: fonts/NotoSansSC-Bold.ttf
          weight: 700
```

---

## 🔒 Security Considerations

### Mock Data Phase
- ✅ 无真实用户数据，安全风险低
- ✅ 无网络请求，无HTTPS需求
- ✅ 仅主题设置需本地存储

### Future API Integration准备
- 预留HTTPS配置
- 预留Token认证机制
- 预留数据加密接口

---

## 📝 Design Decisions Log

| 决策 | 原因 | 权衡 |
|-----|------|------|
| **使用Provider而非Bloc** | 与app/目录保持一致，团队熟悉 | Bloc更适合大型应用，但增加学习成本 |
| **Material Design 3** | 现代化UI，Google官方支持 | 需要Flutter 3.16+，部分旧设备可能不支持 |
| **100% Mock数据** | 前端独立开发，不依赖后端 | 后期需要完整重构数据层 |
| **复用app/组件** | 节省开发时间，保持一致性 | 部分组件可能需要适配MD3 |

---

## 📚 References

### Internal Documentation
- `requirements.md` - 需求文档
- `app/lib/theme/colors.dart` - 颜色定义
- `app/lib/widgets/*` - 可复用组件
- `app/lib/services/community_service.dart` - Mock数据参考

### External Resources
- [Material Design 3](https://m3.material.io/)
- [Flutter Architecture](https://docs.flutter.dev/app-architecture)
- [Provider Package](https://pub.dev/packages/provider)
- [Cached Network Image](https://pub.dev/packages/cached_network_image)

---

## ✅ Design Validation Checklist

- [x] 架构设计完整（Presentation/Logic/Data三层）
- [x] 组件设计清晰（复用策略明确）
- [x] 数据流设计合理（Provider + Mock）
- [x] 性能优化策略明确
- [x] 测试策略定义
- [x] 与现有代码集成方案清晰
- [x] 符合requirements.md所有需求

---

**Document Status**: ✅ **READY** - 可以进入任务分解阶段
**Next Step**: 创建 tasks.md 任务分解文档
**Maintained by**: HRC Frontend Team
**Last Updated**: 2025-10-01
