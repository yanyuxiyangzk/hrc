# HRC非遗通 前端UI重设计 - 实施任务清单

## 项目信息

- **设计方案**: 方案A - 传统文化现代演绎
- **技术栈**: Flutter 3.16+, Dart 3.2+
- **目标目录**: `D:\project\java\aicoding\hrcapp\frontend`
- **预计周期**: 12周 (3个月)
- **开始时间**: 2025-10-02

---

## 任务分解结构

### Phase 0: 项目准备与清理 (Week 1)

#### 任务 0.1: 清理现有frontend代码
- [ ] 备份当前frontend目录到 `frontend.backup.2025-10-02`
- [ ] 保留必要的配置文件 (pubspec.yaml, analysis_options.yaml)
- [ ] 清理旧的UI代码,保留providers和services
- [ ] 更新依赖包到最新稳定版本
- **参考**: 保留app目录的models和providers作为参考
- **文件位置**: `frontend/`
- **预计时间**: 4小时

#### 任务 0.2: 安装必要依赖包
- [ ] 更新pubspec.yaml添加新依赖:
  - `google_fonts: ^6.1.0` (思源字体支持)
  - `flutter_svg: ^2.0.9` (SVG图标)
  - `animations: ^2.0.11` (页面转场动画)
  - `shimmer: ^3.0.0` (骨架屏)
  - `cached_network_image: ^3.3.1` (图片缓存)
- [ ] 运行 `flutter pub get`
- [ ] 验证所有依赖安装成功
- **文件位置**: `frontend/pubspec.yaml`
- **预计时间**: 2小时

---

### Phase 1: 主题系统搭建 (Week 1-2)

#### 任务 1.1: 创建方案A色彩系统
- [ ] 创建 `lib/theme/app_colors.dart`
- [ ] 定义主色调:
  ```dart
  // 主色调
  static const primaryBlue = Color(0xFF1E3A8A);      // 墨韵蓝
  static const primaryBlueLight = Color(0xFF3B82F6); // 墨韵蓝-浅
  static const primaryBlueDark = Color(0xFF1E40AF);  // 墨韵蓝-深

  // 强调色
  static const accentGold = Color(0xFFF59E0B);       // 琉璃金
  static const accentGreen = Color(0xFF10B981);      // 青瓷绿
  static const accentRed = Color(0xFFEF4444);        // 朱砂红

  // 中性色
  static const bgPaper = Color(0xFFF8F9FA);          // 宣纸白
  static const textGray = Color(0xFF6B7280);         // 水墨灰
  static const dividerGray = Color(0xFFE5E7EB);      // 淡墨灰
  static const textDark = Color(0xFF111827);         // 深墨黑
  ```
- [ ] 定义渐变色:
  ```dart
  static const culturalGradient = LinearGradient(
    colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const goldGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFFCD34D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  ```
- **文件位置**: `frontend/lib/theme/app_colors.dart`
- **参考**: `design.md` 中方案A色彩系统
- **预计时间**: 4小时

#### 任务 1.2: 创建字体系统
- [ ] 创建 `lib/theme/app_text_styles.dart`
- [ ] 配置Google Fonts:
  ```dart
  // 标题字体 - 思源宋体
  static TextStyle headlineLarge = GoogleFonts.notoSerifSC(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textDark,
  );

  // 正文字体 - 苹方/思源黑体
  static TextStyle bodyMedium = GoogleFonts.notoSansSC(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textDark,
  );

  // 数字字体 - Roboto/DIN替代
  static TextStyle numberLarge = GoogleFonts.roboto(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: 0.5,
  );
  ```
- [ ] 定义完整的字号规范:
  - 超大标题: 28px
  - 大标题: 24px
  - 中标题: 18px
  - 正文: 16px
  - 小字: 14px
  - 辅助: 12px
- **文件位置**: `frontend/lib/theme/app_text_styles.dart`
- **参考**: `design.md` 中方案A字体系统
- **预计时间**: 6小时

#### 任务 1.3: 创建Material Design 3主题
- [ ] 更新 `lib/theme/app_theme.dart`
- [ ] 配置亮色主题:
  ```dart
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: AppColors.primaryBlue,
      secondary: AppColors.accentGold,
      background: AppColors.bgPaper,
      surface: Colors.white,
      error: AppColors.accentRed,
    ),
    textTheme: TextTheme(
      headlineLarge: AppTextStyles.headlineLarge,
      bodyMedium: AppTextStyles.bodyMedium,
      // ... 其他文本样式
    ),
    cardTheme: CardTheme(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      shadowColor: Colors.black.withOpacity(0.08),
    ),
    // ... 其他组件主题
  );
  ```
- [ ] 配置暗色主题 (适配深色模式)
- [ ] 定义组件主题:
  - AppBarTheme (简洁AppBar)
  - CardTheme (16px圆角卡片)
  - ButtonTheme (48px高度按钮)
  - InputDecorationTheme (输入框样式)
- **文件位置**: `frontend/lib/theme/app_theme.dart`
- **参考**: `design.md` 中方案A组件规范
- **预计时间**: 8小时

---

### Phase 2: 基础组件库 (Week 2-3)

#### 任务 2.1: 文化装饰组件
- [ ] 创建 `lib/widgets/decorations/cultural_border.dart`
- [ ] 实现祥云纹样边框装饰
- [ ] 实现回纹边框装饰
- [ ] 实现印章图标组件
- [ ] 实现水墨渐变背景
- **示例代码**:
  ```dart
  class CulturalBorder extends StatelessWidget {
    final Widget child;
    final CulturalBorderType type; // yunwen(祥云), huiwen(回纹), seal(印章)

    @override
    Widget build(BuildContext context) {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: AppColors.accentGold.withOpacity(0.3),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            _buildTopDecoration(), // 顶部祥云装饰
            Expanded(child: child),
          ],
        ),
      );
    }
  }
  ```
- **文件位置**: `frontend/lib/widgets/decorations/`
- **参考**: `design.md` 中文化装饰元素
- **预计时间**: 12小时

#### 任务 2.2: 卡片组件
- [ ] 创建 `lib/widgets/cards/cultural_card.dart`
- [ ] 实现基础卡片 (16px圆角,淡阴影)
- [ ] 实现金色边框卡片 (用于重要信息)
- [ ] 实现渐变背景卡片 (用于总资产)
- [ ] 实现资产列表卡片 (左图右文布局)
- **示例代码**:
  ```dart
  class CulturalCard extends StatelessWidget {
    final Widget child;
    final bool hasGoldBorder;
    final bool hasGradient;

    @override
    Widget build(BuildContext context) {
      return Container(
        decoration: BoxDecoration(
          gradient: hasGradient ? AppColors.culturalGradient : null,
          border: hasGoldBorder
            ? Border.all(color: AppColors.accentGold, width: 1)
            : null,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: child,
      );
    }
  }
  ```
- **文件位置**: `frontend/lib/widgets/cards/`
- **参考**: `design.md` 中卡片设计规范
- **预计时间**: 10小时

#### 任务 2.3: 按钮组件
- [ ] 创建 `lib/widgets/buttons/cultural_button.dart`
- [ ] 实现主按钮 (文化渐变背景)
- [ ] 实现次要按钮 (边框样式)
- [ ] 实现金色按钮 (VIP功能专用)
- [ ] 实现圆形图标按钮 (功能入口)
- **示例代码**:
  ```dart
  class CulturalButton extends StatelessWidget {
    final String text;
    final VoidCallback onPressed;
    final ButtonType type; // primary, secondary, gold

    @override
    Widget build(BuildContext context) {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          gradient: type == ButtonType.primary
            ? AppColors.culturalGradient
            : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: type == ButtonType.primary ? [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.3),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ] : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(12),
            child: Center(
              child: Text(text, style: AppTextStyles.buttonText),
            ),
          ),
        ),
      );
    }
  }
  ```
- **文件位置**: `frontend/lib/widgets/buttons/`
- **参考**: `design.md` 中按钮设计规范
- **预计时间**: 8小时

#### 任务 2.4: 图片加载组件
- [ ] 创建 `lib/widgets/common/cultural_image.dart`
- [ ] 集成cached_network_image
- [ ] 实现Shimmer骨架屏加载
- [ ] 实现文化纹样占位图
- [ ] 实现错误占位图
- [ ] 添加圆角和阴影支持
- **文件位置**: `frontend/lib/widgets/common/cultural_image.dart`
- **参考**: 现有 `frontend/lib/widgets/common/app_image.dart`
- **预计时间**: 6小时

#### 任务 2.5: Loading和Error组件
- [ ] 更新 `lib/widgets/common/loading_widget.dart`
- [ ] 实现文化纹样loading动画 (祥云旋转)
- [ ] 更新 `lib/widgets/common/error_widget.dart`
- [ ] 优化错误提示文案和重试按钮
- **文件位置**: `frontend/lib/widgets/common/`
- **参考**: 现有组件基础上优化
- **预计时间**: 4小时

---

### Phase 3: 导航框架 (Week 3)

#### 任务 3.1: 底部Tab导航
- [ ] 创建 `lib/widgets/navigation/main_bottom_nav.dart`
- [ ] 实现4个Tab图标和文字:
  - 🏛️ 首页 (传统建筑轮廓图标)
  - 💰 交易 (古钱币形状图标)
  - 📦 资产 (宝箱形状图标)
  - 👤 我的 (印章形状图标)
- [ ] 设计SVG图标或使用自定义Icons
- [ ] 实现选中状态 (金色高亮)
- [ ] 添加平滑过渡动画
- **示例代码**:
  ```dart
  class MainBottomNav extends StatelessWidget {
    final int currentIndex;
    final Function(int) onTap;

    @override
    Widget build(BuildContext context) {
      return NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        height: 64,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.accentGold.withOpacity(0.1),
        destinations: [
          NavigationDestination(
            icon: Icon(CulturalIcons.home), // 自定义图标
            selectedIcon: Icon(CulturalIcons.home, color: AppColors.accentGold),
            label: '首页',
          ),
          // ... 其他Tab
        ],
      );
    }
  }
  ```
- **文件位置**: `frontend/lib/widgets/navigation/main_bottom_nav.dart`
- **参考**: `design.md` 中导航架构设计
- **预计时间**: 8小时

#### 任务 3.2: 主框架页面
- [ ] 创建 `lib/screens/main_screen.dart`
- [ ] 实现IndexedStack保持页面状态
- [ ] 集成4个Tab页面:
  - AssetMarketScreen (首页)
  - TradingScreen (交易)
  - WalletScreen (资产)
  - ProfileScreen (我的)
- [ ] 实现页面切换动画 (CrossFade 200ms)
- **文件位置**: `frontend/lib/screens/main_screen.dart`
- **参考**: 现有 `frontend/lib/screens/main_screen.dart` 优化升级
- **预计时间**: 4小时

---

### Phase 4: 首页 - 资产市场 (Week 4-5)

#### 任务 4.1: Banner轮播图组件
- [ ] 创建 `lib/widgets/home/cultural_banner.dart`
- [ ] 实现16:9宽高比轮播图
- [ ] 添加祥云纹样边框装饰
- [ ] 实现渐变遮罩确保文字可读性
- [ ] 实现金色点状页码指示器
- [ ] 添加自动轮播 (5秒间隔)
- [ ] 支持手动滑动
- **示例Banner数据**:
  ```dart
  final banners = [
    BannerItem(
      image: 'assets/images/banner_suzhou.jpg',
      title: '苏绣-百鸟朝凤',
      subtitle: '国家级非遗传承人作品',
    ),
    BannerItem(
      image: 'assets/images/banner_jing.jpg',
      title: '景泰蓝-龙凤呈祥',
      subtitle: '限量版NFT发行',
    ),
    // ...
  ];
  ```
- **文件位置**: `frontend/lib/widgets/home/cultural_banner.dart`
- **参考**: `design.md` 中首页Banner设计
- **预计时间**: 10小时

#### 任务 4.2: 平台数据卡片
- [ ] 创建 `lib/widgets/home/platform_stats_card.dart`
- [ ] 实现2x2网格布局:
  - 💎 总资产
  - 📈 24h成交
  - 👥 用户数
  - 🏆 非遗品类
- [ ] 使用DIN字体显示数字
- [ ] 淡金色边框装饰
- [ ] 数字动态计数动画
- **文件位置**: `frontend/lib/widgets/home/platform_stats_card.dart`
- **参考**: `design.md` 中首页平台数据设计
- **预计时间**: 8小时

#### 任务 4.3: 功能快捷入口
- [ ] 创建 `lib/widgets/home/quick_actions.dart`
- [ ] 实现4个功能入口:
  - 🔗 上链 (资产数字化)
  - 💰 基金 (传承基金)
  - 🏛️ 大厅 (交易大厅)
  - 🎭 活动 (非遗活动)
- [ ] 圆角卡片设计 (16px)
- [ ] 自定义文化图标
- [ ] 悬浮阴影效果
- [ ] 点击涟漪动画
- **文件位置**: `frontend/lib/widgets/home/quick_actions.dart`
- **参考**: `design.md` 中功能入口设计
- **预计时间**: 6小时

#### 任务 4.4: 公告横幅
- [ ] 创建 `lib/widgets/home/announcement_banner.dart`
- [ ] 实现横向滚动公告
- [ ] 📣 图标 + 公告文字
- [ ] 淡色背景 (#FFF9E6)
- [ ] 点击查看详情
- **文件位置**: `frontend/lib/widgets/home/announcement_banner.dart`
- **参考**: `design.md` 中公告横幅设计
- **预计时间**: 4小时

#### 任务 4.5: 热门资产列表
- [ ] 创建 `lib/widgets/home/asset_list_item.dart`
- [ ] 实现左图右文布局:
  - 左侧: 资产图片 (圆角12px, 80x80)
  - 右侧上: 资产名称 + 稳定币类型
  - 右侧中: 价格 (DIN字体)
  - 右侧下: 涨跌幅 (绿涨红跌)
- [ ] 点击跳转资产详情
- [ ] 添加微妙的hover效果
- **文件位置**: `frontend/lib/widgets/home/asset_list_item.dart`
- **参考**: `design.md` 中资产列表设计
- **预计时间**: 8小时

#### 任务 4.6: 首页整合
- [ ] 创建/更新 `lib/screens/tabs/asset_market_screen.dart`
- [ ] 整合所有首页组件:
  - AppBar (搜索/通知按钮)
  - Banner轮播图
  - 平台数据卡片
  - 功能快捷入口
  - 公告横幅
  - 热门资产列表 (20个资产)
- [ ] 实现下拉刷新
- [ ] 实现上拉加载更多
- [ ] loading/error/empty状态处理
- [ ] 整体页面滚动优化
- **文件位置**: `frontend/lib/screens/tabs/asset_market_screen.dart`
- **参考**: `design.md` 中首页完整设计
- **预计时间**: 12小时

---

### Phase 5: 交易页面 (Week 6-7)

#### 任务 5.1: NFT卡片组件
- [ ] 创建 `lib/widgets/trade/nft_card.dart`
- [ ] 实现NFT卡片设计:
  - 图片区域 (1:1比例, 圆角16px)
  - 金色边框标识限量版
  - 作品名称
  - 价格 (DIN字体)
  - 版号显示 (#001/100)
- [ ] 悬浮时轻微放大动画 (scale 1.02)
- [ ] 点击跳转NFT详情
- **文件位置**: `frontend/lib/widgets/trade/nft_card.dart`
- **参考**: `design.md` 中NFT卡片设计
- **预计时间**: 10小时

#### 任务 5.2: NFT筛选系统
- [ ] 创建 `lib/widgets/trade/nft_filter_bar.dart`
- [ ] 实现品类筛选下拉框:
  - 全部
  - 苏绣
  - 景泰蓝
  - 木雕
  - 陶瓷
  - 剪纸
  - 玉雕
- [ ] 实现价格区间筛选
- [ ] 实现稀有度筛选
- [ ] 实现排序: 最新/价格/热度
- **文件位置**: `frontend/lib/widgets/trade/nft_filter_bar.dart`
- **参考**: `design.md` 中NFT筛选系统
- **预计时间**: 8小时

#### 任务 5.3: NFT详情弹窗
- [ ] 创建 `lib/widgets/trade/nft_detail_sheet.dart`
- [ ] 实现底部弹窗:
  - 全屏图片预览
  - 资产详细信息
  - 艺术家/传承人信息
  - 评估报告摘要
  - 价格历史走势图 (简单折线图)
  - 立即购买/出价按钮
- [ ] 滑动关闭交互
- **文件位置**: `frontend/lib/widgets/trade/nft_detail_sheet.dart`
- **参考**: `design.md` 中NFT详情设计
- **预计时间**: 12小时

#### 任务 5.4: NFT交易页面
- [ ] 创建/更新 `lib/screens/trade/nft_trade_screen.dart`
- [ ] 实现2列网格布局
- [ ] 整合NFT卡片组件
- [ ] 整合筛选系统
- [ ] 实现下拉刷新
- [ ] 实现上拉加载更多
- [ ] loading/error/empty状态
- **文件位置**: `frontend/lib/screens/trade/nft_trade_screen.dart`
- **参考**: app目录 `nft_trade_screen.dart`
- **预计时间**: 10小时

#### 任务 5.5: 现货交易页面
- [ ] 更新 `lib/screens/trade/spot_trade_screen.dart`
- [ ] 应用方案A视觉风格
- [ ] 优化买入/卖出切换UI
- [ ] 优化资产选择器
- [ ] 优化交易表单
- [ ] 添加文化装饰元素
- **文件位置**: `frontend/lib/screens/trade/spot_trade_screen.dart`
- **参考**: 现有实现 + 方案A风格
- **预计时间**: 8小时

#### 任务 5.6: 交易历史页面
- [ ] 更新 `lib/screens/trade/trade_history_screen.dart`
- [ ] 应用方案A视觉风格
- [ ] 优化状态筛选UI
- [ ] 优化交易记录卡片
- [ ] 添加时间轴设计
- **文件位置**: `frontend/lib/screens/trade/trade_history_screen.dart`
- **参考**: 现有实现 + 方案A风格
- **预计时间**: 6小时

#### 任务 5.7: 交易主页整合
- [ ] 更新 `lib/screens/tabs/trade_screen.dart`
- [ ] 实现3个Tab切换:
  - NFT交易
  - 现货交易
  - 交易历史
- [ ] 优化Tab切换动画
- [ ] 应用方案A视觉风格
- **文件位置**: `frontend/lib/screens/tabs/trade_screen.dart`
- **参考**: 现有实现 + 方案A风格
- **预计时间**: 4小时

---

### Phase 6: 资产页面 (Week 8)

#### 任务 6.1: 总资产卡片
- [ ] 创建 `lib/widgets/wallet/total_asset_card.dart`
- [ ] 实现金色渐变背景卡片
- [ ] 显示总资产 (USDT计价, 28px DIN字体)
- [ ] 显示昨日收益 (绿色高亮)
- [ ] 添加金色纹样装饰
- **文件位置**: `frontend/lib/widgets/wallet/total_asset_card.dart`
- **参考**: `design.md` 中资产卡片设计
- **预计时间**: 6小时

#### 任务 6.2: 稳定币列表项
- [ ] 创建 `lib/widgets/wallet/stablecoin_list_item.dart`
- [ ] 实现稳定币卡片布局:
  - 左侧: 币种图标 (圆形, 48x48)
  - 中间上: 币种名称 + 符号
  - 中间下: 数量 + 等值金额
  - 右侧上: 昨日涨跌幅
  - 右侧下: 快捷操作按钮 (转账/兑换)
- **文件位置**: `frontend/lib/widgets/wallet/stablecoin_list_item.dart`
- **参考**: `design.md` 中资产列表设计
- **预计时间**: 8小时

#### 任务 6.3: 资产页面整合
- [ ] 更新 `lib/screens/tabs/wallet_screen.dart`
- [ ] 整合总资产卡片
- [ ] 整合稳定币列表
- [ ] 实现3个Tab:
  - 钱包总览
  - NFT收藏
  - 质押挖矿
- [ ] 应用方案A视觉风格
- [ ] 实现下拉刷新
- **文件位置**: `frontend/lib/screens/tabs/wallet_screen.dart`
- **参考**: 现有实现 + 方案A风格
- **预计时间**: 10小时

---

### Phase 7: 我的页面 (Week 9)

#### 任务 7.1: 用户信息卡片
- [ ] 创建 `lib/widgets/profile/user_info_card.dart`
- [ ] 实现文化渐变背景
- [ ] 显示头像 (圆形, 80x80)
- [ ] 显示用户名和角色
- [ ] 显示认证徽章 (金色)
- [ ] 显示用户ID (印章样式)
- [ ] 实名认证/KYC认证状态
- **文件位置**: `frontend/lib/widgets/profile/user_info_card.dart`
- **参考**: `design.md` 中用户信息卡片设计
- **预计时间**: 8小时

#### 任务 7.2: 功能菜单列表
- [ ] 创建 `lib/widgets/profile/menu_list.dart`
- [ ] 实现菜单项组件:
  - 左侧: 图标 (文化风格)
  - 中间: 菜单文字
  - 右侧: 未读数 (红色圆点) + 箭头
- [ ] 实现功能菜单:
  - 📦 我的资产
  - 💰 交易记录
  - ❤️ 我的收藏 (显示数量)
  - 🏛️ 传承基金
  - 🔔 消息通知 (显示未读数)
  - ❓ 帮助中心
- [ ] 分割线使用淡墨灰
- **文件位置**: `frontend/lib/widgets/profile/menu_list.dart`
- **参考**: `design.md` 中功能菜单设计
- **预计时间**: 6小时

#### 任务 7.3: 设置页面
- [ ] 创建 `lib/screens/settings_screen.dart`
- [ ] 实现主题切换:
  - ☀️ 跟随系统
  - 🌞 亮色模式
  - 🌙 暗色模式
- [ ] 实现语言选择 (预留)
- [ ] 实现账户安全入口
- [ ] 实现清除缓存
- [ ] 实现关于我们
- [ ] 显示版本号
- **文件位置**: `frontend/lib/screens/settings_screen.dart`
- **参考**: 现有实现 + 方案A风格
- **预计时间**: 6小时

#### 任务 7.4: 个人中心页面整合
- [ ] 更新 `lib/screens/tabs/profile_screen.dart`
- [ ] 整合用户信息卡片
- [ ] 整合功能菜单列表
- [ ] 添加退出登录按钮
- [ ] 应用方案A视觉风格
- **文件位置**: `frontend/lib/screens/tabs/profile_screen.dart`
- **参考**: 现有实现 + 方案A风格
- **预计时间**: 4小时

---

### Phase 8: 核心功能页面 (Week 10-11)

#### 任务 8.1: 资产详情页面
- [ ] 创建 `lib/screens/asset_detail_screen.dart`
- [ ] 实现资产图片轮播
- [ ] 实现资产基本信息展示
- [ ] 实现价值构成展示 (饼图)
- [ ] 实现评估报告摘要
- [ ] 实现价格历史走势
- [ ] 实现购买/收藏按钮
- [ ] 应用方案A视觉风格
- **文件位置**: `frontend/lib/screens/asset_detail_screen.dart`
- **参考**: app目录 `hrc_asset_detail_screen.dart`
- **预计时间**: 16小时

#### 任务 8.2: 传承基金页面
- [ ] 创建 `lib/screens/foundation_screen.dart`
- [ ] 实现基金概览卡片:
  - 基金总额
  - 累计注入
  - 已使用金额
- [ ] 实现功能入口:
  - 收益注入
  - 基金管理
  - 扶持项目
  - 活态传承
- [ ] 实现最近活动列表
- [ ] 应用方案A视觉风格 (金色主题)
- **文件位置**: `frontend/lib/screens/foundation_screen.dart`
- **参考**: app目录 `hrc_foundation_screen.dart`
- **预计时间**: 12小时

#### 任务 8.3: 资产数字化流程
- [ ] 创建资产上传页面
- [ ] 创建AI评估页面
- [ ] 创建专家审核页面
- [ ] 创建价值锚定页面
- [ ] 创建NFT铸造页面
- [ ] 实现完整流程导航
- [ ] 应用方案A视觉风格
- **文件位置**: `frontend/lib/screens/digitization/`
- **参考**: app目录非遗数字化相关页面
- **预计时间**: 24小时

---

### Phase 9: 交互动画优化 (Week 11)

#### 任务 9.1: 页面转场动画
- [ ] 实现Fade + SlideFromRight进入动画 (300ms)
- [ ] 实现Fade + SlideToLeft退出动画 (250ms)
- [ ] 实现Tab切换CrossFade (200ms)
- [ ] 优化路由动画配置
- **文件位置**: `frontend/lib/routes/app_router.dart`
- **参考**: `design.md` 中交互设计规范
- **预计时间**: 6小时

#### 任务 9.2: 微交互动画
- [ ] 实现按钮点击缩放效果 (scale 0.95)
- [ ] 实现卡片悬浮放大效果 (scale 1.02)
- [ ] 实现下拉刷新动画
- [ ] 实现骨架屏Shimmer动画
- [ ] 实现Toast提示动画
- **文件位置**: 各组件文件
- **参考**: `design.md` 中反馈机制
- **预计时间**: 8小时

#### 任务 9.3: 数字计数动画
- [ ] 创建 `lib/widgets/animations/number_counter.dart`
- [ ] 实现数字递增动画
- [ ] 应用到总资产/平台数据显示
- **文件位置**: `frontend/lib/widgets/animations/number_counter.dart`
- **预计时间**: 4小时

---

### Phase 10: 测试与优化 (Week 12)

#### 任务 10.1: 功能测试
- [ ] 测试所有页面导航
- [ ] 测试所有交互功能
- [ ] 测试下拉刷新/上拉加载
- [ ] 测试主题切换
- [ ] 测试错误处理
- [ ] 修复发现的bug
- **预计时间**: 12小时

#### 任务 10.2: 性能优化
- [ ] 优化图片加载和缓存
- [ ] 优化列表滚动性能
- [ ] 优化动画帧率
- [ ] 减少Widget重建
- [ ] 内存泄漏检查
- **预计时间**: 8小时

#### 任务 10.3: UI/UX优化
- [ ] 检查所有页面间距和对齐
- [ ] 优化颜色对比度
- [ ] 优化文字可读性
- [ ] 优化触摸目标大小 (≥44px)
- [ ] 优化加载和错误状态
- **预计时间**: 8小时

#### 任务 10.4: 代码质量
- [ ] 代码格式化 (`dart format`)
- [ ] Lint检查 (`flutter analyze`)
- [ ] 移除unused imports
- [ ] 添加必要注释
- [ ] 优化代码结构
- **预计时间**: 6小时

#### 任务 10.5: 文档完善
- [ ] 更新README.md
- [ ] 创建组件使用文档
- [ ] 创建开发指南
- [ ] 创建CHANGELOG
- [ ] 生成最终报告
- **预计时间**: 8小时

---

## 总任务统计

### 任务数量
- **Phase 0**: 2个任务
- **Phase 1**: 3个任务 (主题系统)
- **Phase 2**: 5个任务 (基础组件)
- **Phase 3**: 2个任务 (导航框架)
- **Phase 4**: 6个任务 (首页)
- **Phase 5**: 7个任务 (交易页)
- **Phase 6**: 3个任务 (资产页)
- **Phase 7**: 4个任务 (我的页)
- **Phase 8**: 3个任务 (核心功能)
- **Phase 9**: 3个任务 (动画)
- **Phase 10**: 5个任务 (测试优化)
- **总计**: 43个主要任务

### 时间预估
- **Phase 0**: 6小时
- **Phase 1**: 18小时
- **Phase 2**: 40小时
- **Phase 3**: 12小时
- **Phase 4**: 48小时
- **Phase 5**: 54小时
- **Phase 6**: 24小时
- **Phase 7**: 24小时
- **Phase 8**: 52小时
- **Phase 9**: 18小时
- **Phase 10**: 42小时
- **总计**: 338小时 ≈ **12周** (按每周30小时计算)

---

## 里程碑

### Milestone 1: 基础框架完成 (Week 3)
- ✅ 主题系统搭建完成
- ✅ 基础组件库完成
- ✅ 导航框架完成
- **交付物**: 可运行的空白框架

### Milestone 2: 核心页面完成 (Week 7)
- ✅ 首页完成
- ✅ 交易页完成
- **交付物**: 2个核心页面可用

### Milestone 3: 基础功能完成 (Week 9)
- ✅ 资产页完成
- ✅ 我的页完成
- **交付物**: 4个主Tab全部完成

### Milestone 4: 完整功能上线 (Week 11)
- ✅ 核心功能页面完成
- ✅ 交互动画完成
- **交付物**: 功能完整的应用

### Milestone 5: 正式发布 (Week 12)
- ✅ 测试完成
- ✅ 优化完成
- ✅ 文档完成
- **交付物**: 生产就绪版本

---

## 风险与依赖

### 技术风险
- **风险**: 自定义文化图标制作复杂
- **缓解**: 优先使用现有Material Icons,后期替换

- **风险**: 复杂动画可能影响性能
- **缓解**: 优先实现功能,动画可简化

### 资源依赖
- **依赖**: 需要高质量的非遗作品图片
- **方案**: 使用Mock图片,后期对接真实API

- **依赖**: 需要字体文件授权
- **方案**: Google Fonts提供免费思源字体

### 时间风险
- **风险**: 实际开发时间可能超出预估
- **缓解**: 采用敏捷开发,优先核心功能

---

## 下一步行动

1. **立即开始**: 从Phase 0开始执行
2. **每日进度**: 跟踪任务完成情况
3. **每周回顾**: 检查进度和调整计划
4. **持续沟通**: 及时反馈问题和风险

---

**文档版本**: v1.0
**创建时间**: 2025-10-02
**状态**: ✅ 已就绪,等待开始执行
