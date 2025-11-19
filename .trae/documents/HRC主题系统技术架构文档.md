# HRC非遗通平台 - 主题系统技术架构文档

## 1. 架构设计

```mermaid
graph TD
    A[Flutter应用] --> B[MyApp主入口]
    B --> C[MultiProvider状态管理]
    C --> D[AppProvider主题管理器]
    D --> E[SharedPreferences本地存储]
    D --> F[AppTheme主题配置]
    
    subgraph "表现层"
        B
        G[UI组件]
    end
    
    subgraph "业务逻辑层"
        C
        D
    end
    
    subgraph "数据层"
        E
        F
    end
    
    F --> G
    D --> G
```

## 2. 技术描述

- **前端**: Flutter 3.16+ + Material Design 3 + Provider状态管理
- **本地存储**: SharedPreferences
- **状态管理**: Provider (ChangeNotifier)

## 3. 路由定义

主题系统作为全局功能，不涉及独立路由，通过Provider在整个应用中提供主题状态。

| 组件 | 用途 |
|------|------|
| AppTheme | 全局主题配置类，定义亮色和暗色主题 |
| AppProvider | 主题状态管理器，处理主题切换和持久化 |
| MyApp | 应用主入口，集成主题系统 |

## 4. API定义

### 4.1 核心API

主题管理相关接口：

**AppProvider.changeTheme()**
```dart
Future<void> changeTheme(ThemeMode mode)
```

参数：
| 参数名 | 参数类型 | 是否必需 | 描述 |
|--------|----------|----------|------|
| mode | ThemeMode | true | 主题模式：light/dark/system |

返回值：
| 参数名 | 参数类型 | 描述 |
|--------|----------|------|
| void | Future<void> | 异步操作完成标识 |

**AppProvider.loadTheme()**
```dart
Future<void> loadTheme()
```

功能：从本地存储加载用户保存的主题偏好

示例：
```dart
// 切换到暗色主题
await appProvider.changeTheme(ThemeMode.dark);

// 切换到亮色主题  
await appProvider.changeTheme(ThemeMode.light);

// 跟随系统主题
await appProvider.changeTheme(ThemeMode.system);
```

## 5. 数据模型

### 5.1 主题状态模型

```dart
class AppProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  SharedPreferences? _prefs;
  
  ThemeMode get themeMode => _themeMode;
  
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await loadTheme();
  }
  
  Future<void> loadTheme() async {
    final saved = _prefs?.getString('theme_mode');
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
    await _prefs?.setString('theme_mode', mode.toString());
    notifyListeners();
  }
}
```

### 5.2 主题配置模型

```dart
class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF1890FF),
      brightness: Brightness.light,
    ),
  );
  
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF0D47A1),
      brightness: Brightness.dark,
    ),
  );
}
```

### 5.3 本地存储结构

主题偏好存储在SharedPreferences中：

```
Key: 'theme_mode'
Value: 'ThemeMode.light' | 'ThemeMode.dark' | 'ThemeMode.system'
```