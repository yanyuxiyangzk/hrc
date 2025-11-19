# UI Royal Gold Theme - Design Document

## 概述

本设计文档定义了HRC平台的"皇家金+墨韵黑"主题系统，旨在创造一个既体现传统文化底蕴又具有现代科技感的用户界面。设计将传统的皇家金色与现代的墨韵黑色相结合，营造出高端、典雅、专业的视觉体验。

## 与指导文档的对齐

### 项目愿景对齐
- **文化传承**：皇家金色体现传统文化的珍贵与尊贵
- **现代科技**：墨韵黑色展现现代科技的专业与稳重
- **用户体验**：高对比度色彩搭配确保良好的可读性和可访问性

### 技术架构对齐
- 基于现有Flutter Material Design 3框架
- 兼容现有的Provider状态管理系统
- 保持现有组件结构，仅更新色彩定义

## 代码复用分析

### 现有资源复用
1. **主题系统结构**：
   - `lib/theme/colors.dart` - 主色彩定义文件
   - `lib/utils/theme_colors.dart` - 工具色彩类
   - `main.dart` - 主题配置入口

2. **组件复用**：
   - 所有现有UI组件保持结构不变
   - 仅更新色彩引用和主题配置
   - 保持现有的Material Design组件体系

3. **需要更新的文件**：
   - `lib/theme/colors.dart` - 更新为皇家金色系
   - `lib/utils/theme_colors.dart` - 更新为墨韵黑色系
   - `main.dart` - 更新主题配置
   - 各screen文件中的硬编码颜色值

## 架构设计

### 色彩系统架构
```
AppTheme
├── Primary Colors (皇家金色系)
│   ├── Royal Gold (#D4AF37)
│   ├── Dark Gold (#B8860B)
│   └── Light Gold (#F7E98E)
├── Secondary Colors (墨韵黑色系)
│   ├── Ink Black (#1C1C1E)
│   ├── Dark Gray (#2C2C2E)
│   └── Medium Gray (#48484A)
├── Accent Colors (强调色)
│   ├── Warm Gold (#FFD700)
│   └── Deep Black (#000000)
└── Functional Colors (功能色)
    ├── Success (#38A169)
    ├── Warning (#D69E2E)
    ├── Error (#E53E3E)
    └── Info (#3182CE)
```

### 主题配置架构
```
MaterialApp
├── ThemeData
│   ├── ColorScheme (基于皇家金色种子)
│   ├── AppBarTheme (墨韵黑背景)
│   ├── BottomNavigationBarTheme (皇家金选中色)
│   ├── CardTheme (浅色背景)
│   ├── ElevatedButtonTheme (皇家金主色)
│   └── TextTheme (墨韵黑文本)
└── Custom Theme Extensions
    ├── AppColors (自定义色彩)
    └── ThemeColors (工具色彩)
```

## 组件和接口设计

### 1. 色彩定义组件

#### AppColors 类更新
```dart
class AppColors {
  // 主色调 - 皇家金色系
  static const Color primary = Color(0xFFD4AF37);      // 皇家金
  static const Color primaryLight = Color(0xFFF7E98E);  // 浅金色
  static const Color primaryDark = Color(0xFFB8860B);   // 深金色
  
  // 辅助色 - 墨韵黑色系
  static const Color secondary = Color(0xFF1C1C1E);     // 墨韵黑
  static const Color secondaryLight = Color(0xFF48484A); // 中灰色
  static const Color secondaryDark = Color(0xFF000000);  // 纯黑色
  
  // 强调色
  static const Color accent = Color(0xFFFFD700);        // 暖金色
  static const Color accentDark = Color(0xFF2C2C2E);    // 深灰色
}
```

#### ThemeColors 类更新
```dart
class ThemeColors {
  // 主色调 - 皇家金
  static const Color primary = Color(0xFFD4AF37);
  // 辅助色 - 深金色
  static const Color secondary = Color(0xFFB8860B);
  // 强调色 - 暖金色
  static const Color accent = Color(0xFFFFD700);
  // 背景色 - 浅灰白
  static const Color background = Color(0xFFFAFAFA);
  // 卡片背景色 - 纯白
  static const Color cardBg = Color(0xFFFFFFFF);
  // 文本主色 - 墨韵黑
  static const Color textPrimary = Color(0xFF1C1C1E);
  // 文本次要色 - 深灰
  static const Color textSecondary = Color(0xFF2C2C2E);
  // 文本辅助色 - 中灰
  static const Color textTertiary = Color(0xFF48484A);
}
```

### 2. 主题配置组件

#### MaterialApp 主题配置
```dart
MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: Colors.white,
      background: AppColors.background,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textPrimary,
      onBackground: AppColors.textPrimary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.secondary,
      foregroundColor: AppColors.primary,
      elevation: 0,
    ),
    bottomNavigationBarTheme: BottomNavigationBarTheme(
      selectedItemColor: AppColors.primary,
      unselectedItemColor: AppColors.textTertiary,
      backgroundColor: Colors.white,
    ),
  ),
)
```

### 3. 组件样式接口

#### 按钮样式
- **主要按钮**：皇家金背景，白色文字
- **次要按钮**：透明背景，皇家金边框，皇家金文字
- **文本按钮**：皇家金文字，无背景

#### 卡片样式
- **背景色**：纯白色 (#FFFFFF)
- **边框**：浅灰色 (#E5E5E7)
- **阴影**：淡黑色阴影 (0x0A000000)

#### 导航样式
- **AppBar**：墨韵黑背景，皇家金文字和图标
- **BottomNavigationBar**：白色背景，皇家金选中色，中灰色未选中色

## 数据模型

### 主题配置模型
```dart
class RoyalGoldThemeConfig {
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final Color backgroundColor;
  final Color textPrimaryColor;
  final Color textSecondaryColor;
  
  const RoyalGoldThemeConfig({
    this.primaryColor = const Color(0xFFD4AF37),
    this.secondaryColor = const Color(0xFF1C1C1E),
    this.accentColor = const Color(0xFFFFD700),
    this.backgroundColor = const Color(0xFFFAFAFA),
    this.textPrimaryColor = const Color(0xFF1C1C1E),
    this.textSecondaryColor = const Color(0xFF2C2C2E),
  });
}
```

### 色彩状态模型
```dart
enum ThemeMode {
  light,
  dark,
  system,
}

class ThemeState {
  final ThemeMode mode;
  final RoyalGoldThemeConfig config;
  final bool isCustomTheme;
  
  const ThemeState({
    required this.mode,
    required this.config,
    this.isCustomTheme = true,
  });
}
```

## 错误处理

### 色彩兼容性处理
1. **颜色对比度检查**：确保所有文本与背景的对比度符合WCAG 2.1 AA标准
2. **色盲友好性**：提供高对比度模式选项
3. **暗色模式兼容**：预留暗色模式的色彩定义

### 主题切换错误处理
1. **主题加载失败**：回退到默认主题
2. **色彩解析错误**：使用预定义的安全色彩值
3. **状态同步错误**：重新初始化主题状态

## 测试策略

### 1. 视觉回归测试
- 对比新旧主题的UI截图
- 验证所有组件的色彩应用正确性
- 检查不同屏幕尺寸下的显示效果

### 2. 可访问性测试
- 色彩对比度测试
- 色盲模拟测试
- 屏幕阅读器兼容性测试

### 3. 性能测试
- 主题切换响应时间
- 内存使用情况
- 渲染性能影响

### 4. 兼容性测试
- 不同Android版本兼容性
- 不同iOS版本兼容性
- 不同设备分辨率适配

## 实施计划

### 阶段1：核心色彩系统更新
1. 更新 `AppColors` 类定义
2. 更新 `ThemeColors` 类定义
3. 更新 `main.dart` 主题配置

### 阶段2：组件样式适配
1. 更新AppBar样式
2. 更新BottomNavigationBar样式
3. 更新按钮和卡片样式

### 阶段3：屏幕级别适配
1. 更新各个screen文件中的硬编码颜色
2. 统一使用主题色彩引用
3. 验证整体视觉一致性

### 阶段4：测试和优化
1. 执行全面的视觉和功能测试
2. 性能优化和兼容性调整
3. 用户反馈收集和迭代优化

## 成功指标

1. **视觉一致性**：所有界面元素使用统一的皇家金+墨韵黑色彩系统
2. **可访问性达标**：色彩对比度符合WCAG 2.1 AA标准
3. **性能保持**：主题更新不影响应用性能
4. **用户满意度**：用户对新主题的接受度和满意度
5. **代码质量**：主题代码结构清晰，易于维护和扩展