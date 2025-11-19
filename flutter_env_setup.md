# Flutter开发环境搭建指南

## 概述
本文档提供HRC非遗通项目Flutter开发环境的完整搭建指南，确保开发环境在Windows/macOS/Linux平台的一致性和稳定性。

## 环境要求
- Flutter SDK 3.16+
- Android Studio (最新稳定版)
- VS Code (可选，推荐)
- Xcode (仅macOS，用于iOS开发)
- Git (版本控制)

## 详细安装步骤

### 1. 安装Flutter SDK 3.16+

#### Windows
```bash
# 下载Flutter SDK
# 访问 https://docs.flutter.dev/get-started/install/windows
# 解压到 C:\flutter

# 配置环境变量
# 将 C:\flutter\bin 添加到系统PATH
```

#### macOS
```bash
# 使用Homebrew安装
brew install --cask flutter

# 或手动下载安装
# 下载并解压到 ~/flutter
# 添加到 ~/.zshrc 或 ~/.bash_profile
export PATH="$PATH:/Users/[username]/flutter/bin"
```

#### Linux
```bash
# 下载Flutter SDK
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
tar xf flutter_linux_3.16.0-stable.tar.xz

# 添加到PATH
echo 'export PATH="$PATH:`pwd`/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
```

### 2. 安装Android Studio

1. 下载并安装Android Studio：https://developer.android.com/studio
2. 启动Android Studio，完成初始设置
3. 安装Android SDK和必要组件：
   - Android SDK Platform-Tools
   - Android SDK Build-Tools
   - Android 13 (API level 33) 或更高版本
4. 创建Android虚拟设备(AVD)：
   - 选择Pixel 7 Pro或类似设备
   - 选择最新的Android系统镜像

### 3. 安装VS Code及插件

1. 下载并安装VS Code：https://code.visualstudio.com/
2. 安装必要插件：
   - Flutter (提供Flutter开发支持)
   - Dart (Dart语言支持)
   - Bracket Pair Colorizer (代码高亮)
   - GitLens (Git增强)

### 4. 配置iOS开发环境 (仅macOS)

```bash
# 安装Xcode
# 从App Store下载安装Xcode (最新版本)

# 安装Xcode命令行工具
sudo xcode-select --install

# 同意Xcode许可协议
sudo xcodebuild -license accept

# 安装iOS模拟器
open -a Simulator
```

### 5. 验证Flutter安装

```bash
# 运行Flutter doctor检查
flutter doctor

# 期望输出示例：
# [✓] Flutter (Channel stable, 3.16.0)
# [✓] Android toolchain - develop for Android devices
# [✓] Xcode - develop for iOS and macOS (仅macOS)
# [✓] Chrome - develop for the web
# [✓] Android Studio
# [✓] VS Code
# [✓] Connected device
```

### 6. 创建测试项目验证环境

```bash
# 创建新的Flutter项目
flutter create test_project
cd test_project

# 获取依赖
flutter pub get

# 运行项目 (Android)
flutter run

# 运行项目 (iOS - 仅macOS)
flutter run -d ios
```

### 7. 配置代码格式化和lint规则

创建 `analysis_options.yaml` 文件：
```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  exclude:
    - "**/*.g.dart"
    - "**/*.freezed.dart"

linter:
  rules:
    prefer_single_quotes: true
    sort_child_properties_last: true
    use_key_in_widget_constructors: true
```

### 8. 设置Git hooks用于代码质量检查

创建 `.githooks/pre-commit` 文件：
```bash
#!/bin/sh
# Flutter代码质量检查
flutter analyze
if [ $? -ne 0 ]; then
  echo "Flutter analyze failed. Please fix the issues before committing."
  exit 1
fi

flutter test
if [ $? -ne 0 ]; then
  echo "Flutter tests failed. Please fix the issues before committing."
  exit 1
fi
```

设置Git hooks：
```bash
chmod +x .githooks/pre-commit
git config core.hooksPath .githooks
```

## 常见问题解决

### Flutter doctor检查失败
1. **Android license status unknown**
   ```bash
   flutter doctor --android-licenses
   ```

2. **Xcode not properly installed**
   ```bash
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   ```

3. **Flutter SDK path issues**
   ```bash
   which flutter
   echo $PATH
   ```

### 性能优化建议
- 启用Flutter Web支持：`flutter config --enable-web`
- 启用Windows/macOS/Linux桌面支持（如需要）
- 配置IDE内存分配（Android Studio: 4GB+ RAM推荐）

## 验收标准
- [ ] `flutter doctor` 命令所有检查项通过
- [ ] 能够成功创建Flutter项目
- [ ] Android模拟器正常运行Flutter应用
- [ ] iOS模拟器正常运行Flutter应用（macOS）
- [ ] VS Code Flutter插件正常工作
- [ ] 代码格式化和lint规则生效
- [ ] Git hooks正常运行

## 下一步
环境搭建完成后，可以继续进行Flutter APP项目初始化，建立HRC非遗通项目的具体架构和依赖配置。