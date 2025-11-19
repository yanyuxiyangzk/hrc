# UI/UX现代化设计规范

以非遗文化传承与稳定币金融为核心的现代化界面设计系统，打造简洁大气、文化底蕴深厚的用户体验。

## 🎨 设计理念

### 核心理念
```yaml
文化传承:
  - 传统工艺的数字化呈现
  - 非遗元素的现代化表达
  - 文化符号的视觉化设计
  - 匠心精神的界面体现

金融科技:
  - 稳定币交易的专业表达
  - 数据可视化的清晰呈现
  - 金融安全的视觉保障
  - 投资理财的便捷操作

设计原则:
  - 简洁至上: 去除冗余，突出核心
  - 大气稳重: 体现金融产品的可靠性
  - 文化融合: 传统与现代的完美结合
  - 用户友好: 降低认知负担，提升操作效率
```

## 🌈 视觉系统设计

### 色彩体系
```dart
// lib/theme/app_colors.dart
class AppColors {
  // 主色调 - 苏绣红 (代表传统文化)
  static const Color primary = Color(0xFFD32F2F);
  static const Color primaryLight = Color(0xFFFFCDD2);
  static const Color primaryDark = Color(0xFFB71C1C);

  // 辅助色 - 古典金 (代表财富和稳定)
  static const Color secondary = Color(0xFFFFB300);
  static const Color secondaryLight = Color(0xFFFFF3C4);
  static const Color secondaryDark = Color(0xFFFF8F00);

  // 功能色彩
  static const Color success = Color(0xFF4CAF50);    // 盈利/成功
  static const Color warning = Color(0xFFFF9800);    // 警告/中性
  static const Color error = Color(0xFFF44336);      // 亏损/错误
  static const Color info = Color(0xFF2196F3);       // 信息/链接

  // 中性色彩
  static const Color neutral50 = Color(0xFFFAFAFA);
  static const Color neutral100 = Color(0xFFF5F5F5);
  static const Color neutral200 = Color(0xFFEEEEEE);
  static const Color neutral300 = Color(0xFFE0E0E0);
  static const Color neutral400 = Color(0xFFBDBDBD);
  static const Color neutral500 = Color(0xFF9E9E9E);
  static const Color neutral600 = Color(0xFF757575);
  static const Color neutral700 = Color(0xFF616161);
  static const Color neutral800 = Color(0xFF424242);
  static const Color neutral900 = Color(0xFF212121);

  // 背景渐变
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFFD32F2F),
      Color(0xFFFFB300),
    ],
  );

  static const LinearGradient heritageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF8E24AA),
      Color(0xFF3F51B5),
    ],
  );

  static const LinearGradient stablecoinGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1976D2),
      Color(0xFF00ACC1),
    ],
  );
}
```

### 字体系统
```dart
// lib/theme/app_typography.dart
class AppTypography {
  static const String fontFamily = 'PingFang SC';

  // 标题字体
  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.25,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0,
  );

  static const TextStyle h4 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0.15,
  );

  // 正文字体
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.15,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0.25,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.3,
    letterSpacing: 0.4,
  );

  // 数字字体 (金融数据专用)
  static const TextStyle number = TextStyle(
    fontFamily: 'SF Mono',
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0.5,
  );

  static const TextStyle numberLarge = TextStyle(
    fontFamily: 'SF Mono',
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.1,
    letterSpacing: 0.25,
  );

  // 装饰字体 (文化元素)
  static const TextStyle decorative = TextStyle(
    fontFamily: 'STKaiti',
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 1.6,
    letterSpacing: 1.0,
  );
}
```

### 图标系统
```dart
// lib/theme/app_icons.dart
class AppIcons {
  // 非遗文化相关图标
  static const IconData heritage = Icons.account_balance;
  static const IconData craft = Icons.brush;
  static const IconData tradition = Icons.auto_awesome;
  static const IconData master = Icons.person_pin;
  static const IconData artwork = Icons.palette;

  // 稳定币金融图标
  static const IconData stablecoin = Icons.monetization_on;
  static const IconData trading = Icons.trending_up;
  static const IconData portfolio = Icons.pie_chart;
  static const IconData yield_farming = Icons.agriculture;
  static const IconData staking = Icons.lock;

  // 功能图标
  static const IconData wallet = Icons.account_balance_wallet;
  static const IconData security = Icons.security;
  static const IconData notification = Icons.notifications;
  static const IconData analytics = Icons.analytics;
  static const IconData community = Icons.group;
}
```

## 🧩 组件库设计

### 基础组件

#### 现代化按钮组件
```dart
// lib/widgets/design_system/modern_button.dart
class ModernButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final ModernButtonStyle style;
  final ModernButtonSize size;
  final Widget? icon;
  final bool isLoading;
  final bool isDisabled;

  const ModernButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.style = ModernButtonStyle.primary,
    this.size = ModernButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isDisabled = false,
  }) : super(key: key);

  @override
  State<ModernButton> createState() => _ModernButtonState();
}

class _ModernButtonState extends State<ModernButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) => _animationController.reverse(),
      onTapCancel: () => _animationController.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              height: _getHeight(),
              decoration: BoxDecoration(
                gradient: _getGradient(),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: _getShadowColor(),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: widget.isDisabled || widget.isLoading ? null : widget.onPressed,
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: _getPadding(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.icon != null && !widget.isLoading) ...[
                          widget.icon!,
                          const SizedBox(width: 8),
                        ],
                        if (widget.isLoading)
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        else
                          Text(
                            widget.text,
                            style: _getTextStyle(),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  double _getHeight() {
    switch (widget.size) {
      case ModernButtonSize.small:
        return 36;
      case ModernButtonSize.medium:
        return 48;
      case ModernButtonSize.large:
        return 56;
    }
  }

  EdgeInsets _getPadding() {
    switch (widget.size) {
      case ModernButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 16);
      case ModernButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 24);
      case ModernButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 32);
    }
  }

  Gradient _getGradient() {
    if (widget.isDisabled) {
      return LinearGradient(
        colors: [AppColors.neutral300, AppColors.neutral400],
      );
    }

    switch (widget.style) {
      case ModernButtonStyle.primary:
        return AppColors.primaryGradient;
      case ModernButtonStyle.heritage:
        return AppColors.heritageGradient;
      case ModernButtonStyle.stablecoin:
        return AppColors.stablecoinGradient;
      case ModernButtonStyle.outline:
        return LinearGradient(
          colors: [Colors.transparent, Colors.transparent],
        );
    }
  }

  Color _getShadowColor() {
    if (widget.isDisabled) return Colors.transparent;

    switch (widget.style) {
      case ModernButtonStyle.primary:
        return AppColors.primary.withOpacity(0.3);
      case ModernButtonStyle.heritage:
        return const Color(0xFF8E24AA).withOpacity(0.3);
      case ModernButtonStyle.stablecoin:
        return AppColors.info.withOpacity(0.3);
      case ModernButtonStyle.outline:
        return Colors.transparent;
    }
  }

  TextStyle _getTextStyle() {
    final baseStyle = widget.size == ModernButtonSize.large
        ? AppTypography.bodyLarge
        : AppTypography.bodyMedium;

    return baseStyle.copyWith(
      color: widget.style == ModernButtonStyle.outline
          ? AppColors.primary
          : Colors.white,
      fontWeight: FontWeight.w600,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}

enum ModernButtonStyle { primary, heritage, stablecoin, outline }
enum ModernButtonSize { small, medium, large }
```

#### 文化主题卡片组件
```dart
// lib/widgets/design_system/heritage_card.dart
class HeritageCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? imageUrl;
  final Widget? trailing;
  final VoidCallback? onTap;
  final HeritageCardStyle style;

  const HeritageCard({
    Key? key,
    required this.title,
    required this.subtitle,
    this.imageUrl,
    this.trailing,
    this.onTap,
    this.style = HeritageCardStyle.traditional,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: _getBackgroundGradient(),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // 图片或图标
                if (imageUrl != null)
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              gradient: AppColors.heritageGradient,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                              size: 30,
                            ),
                          );
                        },
                      ),
                    ),
                  )
                else
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: AppColors.heritageGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                const SizedBox(width: 16),

                // 文本内容
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTypography.h4.copyWith(
                          color: _getTitleColor(),
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: AppTypography.bodyMedium.copyWith(
                          color: _getSubtitleColor(),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),

                // 尾部组件
                if (trailing != null) ...[
                  const SizedBox(width: 12),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  LinearGradient _getBackgroundGradient() {
    switch (style) {
      case HeritageCardStyle.traditional:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            AppColors.neutral50,
          ],
        );
      case HeritageCardStyle.modern:
        return LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryLight.withOpacity(0.1),
            AppColors.secondaryLight.withOpacity(0.1),
          ],
        );
      case HeritageCardStyle.premium:
        return AppColors.heritageGradient;
    }
  }

  Color _getTitleColor() {
    switch (style) {
      case HeritageCardStyle.traditional:
      case HeritageCardStyle.modern:
        return AppColors.neutral900;
      case HeritageCardStyle.premium:
        return Colors.white;
    }
  }

  Color _getSubtitleColor() {
    switch (style) {
      case HeritageCardStyle.traditional:
      case HeritageCardStyle.modern:
        return AppColors.neutral600;
      case HeritageCardStyle.premium:
        return Colors.white.withOpacity(0.8);
    }
  }
}

enum HeritageCardStyle { traditional, modern, premium }
```

#### 稳定币数据展示组件
```dart
// lib/widgets/design_system/stablecoin_display.dart
class StablecoinDisplay extends StatefulWidget {
  final String symbol;
  final String name;
  final double balance;
  final double value;
  final double change;
  final double changePercent;
  final bool showChart;

  const StablecoinDisplay({
    Key? key,
    required this.symbol,
    required this.name,
    required this.balance,
    required this.value,
    required this.change,
    required this.changePercent,
    this.showChart = true,
  }) : super(key: key);

  @override
  State<StablecoinDisplay> createState() => _StablecoinDisplayState();
}

class _StablecoinDisplayState extends State<StablecoinDisplay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppColors.stablecoinGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.info.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 头部信息
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.symbol,
                            style: AppTypography.h3.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.name,
                            style: AppTypography.bodyMedium.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '稳定币',
                          style: AppTypography.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 余额和价值
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '余额',
                        style: AppTypography.bodyMedium.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.balance.toStringAsFixed(2)} ${widget.symbol}',
                        style: AppTypography.numberLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '≈ ¥${widget.value.toStringAsFixed(2)}',
                        style: AppTypography.bodyLarge.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 涨跌信息
                  Row(
                    children: [
                      Icon(
                        widget.change >= 0 ? Icons.trending_up : Icons.trending_down,
                        color: widget.change >= 0 ? AppColors.success : AppColors.error,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.change >= 0 ? '+' : ''}${widget.change.toStringAsFixed(4)}',
                        style: AppTypography.number.copyWith(
                          color: widget.change >= 0 ? AppColors.success : AppColors.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: (widget.changePercent >= 0 ? AppColors.success : AppColors.error)
                              .withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${widget.changePercent >= 0 ? '+' : ''}${widget.changePercent.toStringAsFixed(2)}%',
                          style: AppTypography.bodySmall.copyWith(
                            color: widget.changePercent >= 0 ? AppColors.success : AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (widget.showChart) ...[
                    const SizedBox(height: 20),
                    // 这里可以添加小型图表组件
                    Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          '24小时价格走势',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
```

### 动画系统
```dart
// lib/animations/heritage_animations.dart
class HeritageAnimations {
  // 传统文化渐现动画
  static Widget fadeInFromBottom(
    Widget child, {
    Duration duration = const Duration(milliseconds: 600),
    Curve curve = Curves.easeOutCubic,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: duration,
      curve: curve,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 30),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  // 金币旋转动画
  static Widget rotatingCoin(Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(seconds: 2),
      builder: (context, value, child) {
        return Transform.rotate(
          angle: value * 2 * pi,
          child: child,
        );
      },
      child: child,
    );
  }

  // 水波纹扩散动画
  static Widget rippleEffect(
    Widget child, {
    Color color = Colors.blue,
    Duration duration = const Duration(milliseconds: 1000),
  }) {
    return AnimatedContainer(
      duration: duration,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          for (int i = 1; i <= 3; i++)
            BoxShadow(
              color: color.withOpacity(0.3 / i),
              blurRadius: 10.0 * i,
              spreadRadius: 5.0 * i,
            ),
        ],
      ),
      child: child,
    );
  }
}
```

## 🏗️ 主题系统实现

### 完整主题配置
```dart
// lib/theme/app_theme.dart
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),

      // AppBar主题
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: AppColors.neutral900,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(
          color: AppColors.neutral900,
        ),
      ),

      // 卡片主题
      cardTheme: CardTheme(
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      // 输入框主题
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.neutral100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.error,
            width: 2,
          ),
        ),
      ),

      // 底部导航主题
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.neutral500,
        type: BottomNavigationBarType.fixed,
        elevation: 20,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: AppTypography.fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.dark,
      ),

      scaffoldBackgroundColor: AppColors.neutral900,

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(
          color: Colors.white,
        ),
      ),

      cardTheme: CardTheme(
        color: AppColors.neutral800,
        elevation: 8,
        shadowColor: Colors.black.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.neutral800,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primary,
            width: 2,
          ),
        ),
      ),

      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.neutral800,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.neutral500,
        type: BottomNavigationBarType.fixed,
        elevation: 20,
      ),
    );
  }
}
```

## 📱 核心页面UI优化示例

### 钱包首页现代化设计
```dart
// lib/screens/modern_wallet_screen.dart
class ModernWalletScreen extends StatefulWidget {
  @override
  State<ModernWalletScreen> createState() => _ModernWalletScreenState();
}

class _ModernWalletScreenState extends State<ModernWalletScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 毛玻璃效果AppBar
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: Colors.transparent,
            flexibleSpace: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.9),
                        Colors.white.withOpacity(0.7),
                      ],
                    ),
                  ),
                  child: FlexibleSpaceBar(
                    title: Text(
                      '我的钱包',
                      style: AppTypography.h3.copyWith(
                        color: AppColors.neutral900,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    centerTitle: true,
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.qr_code_scanner),
                ),
                onPressed: () {},
              ),
              const SizedBox(width: 8),
            ],
          ),

          // 总资产卡片
          SliverToBoxAdapter(
            child: HeritageAnimations.fadeInFromBottom(
              Container(
                margin: const EdgeInsets.all(16),
                child: _buildTotalAssetCard(),
              ),
            ),
          ),

          // 稳定币列表
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '稳定币资产',
                    style: AppTypography.h4.copyWith(
                      color: AppColors.neutral900,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                StablecoinDisplay(
                  symbol: 'SXC',
                  name: '苏绣币',
                  balance: 15420.50,
                  value: 15420.50,
                  change: 0.0012,
                  changePercent: 0.08,
                ),
                StablecoinDisplay(
                  symbol: 'GQC',
                  name: '古琴币',
                  balance: 8750.25,
                  value: 8750.25,
                  change: -0.0005,
                  changePercent: -0.03,
                ),
                StablecoinDisplay(
                  symbol: 'MDC',
                  name: '木雕币',
                  balance: 12300.75,
                  value: 12300.75,
                  change: 0.0018,
                  changePercent: 0.15,
                ),
              ],
            ),
          ),

          // 快速操作
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              child: _buildQuickActions(),
            ),
          ),

          // 最近交易
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildRecentTransactions(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalAssetCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '总资产',
                style: AppTypography.bodyLarge.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '非遗金融',
                  style: AppTypography.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '¥36,471.50',
            style: AppTypography.numberLarge.copyWith(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.trending_up,
                color: AppColors.success,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '+¥124.35 (+0.34%)',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '24小时',
                style: AppTypography.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '快速操作',
          style: AppTypography.h4.copyWith(
            color: AppColors.neutral900,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ModernButton(
                text: '转账',
                icon: Icon(Icons.send, color: Colors.white),
                style: ModernButtonStyle.primary,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ModernButton(
                text: '收款',
                icon: Icon(Icons.qr_code, color: Colors.white),
                style: ModernButtonStyle.stablecoin,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ModernButton(
                text: '兑换',
                icon: Icon(Icons.swap_horiz, color: Colors.white),
                style: ModernButtonStyle.heritage,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRecentTransactions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '最近交易',
              style: AppTypography.h4.copyWith(
                color: AppColors.neutral900,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                '查看全部',
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // 交易记录列表
        ...List.generate(5, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: index % 2 == 0
                        ? AppColors.primaryGradient
                        : AppColors.stablecoinGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    index % 2 == 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        index % 2 == 0 ? '转出到苏绣大师' : '收到来自收藏家',
                        style: AppTypography.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${index + 1}小时前',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.neutral600,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${index % 2 == 0 ? '-' : '+'}${(1000 + index * 100).toStringAsFixed(2)} SXC',
                      style: AppTypography.number.copyWith(
                        color: index % 2 == 0 ? AppColors.error : AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '≈ ¥${(1000 + index * 100).toStringAsFixed(2)}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.neutral600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
```

这个现代化的UI设计系统完美结合了非遗文化元素和稳定币金融特色，创造出简洁大气、具有深厚文化底蕴的用户界面。设计系统包含了完整的色彩体系、字体规范、组件库和动画效果，确保整个应用的视觉一致性和用户体验的现代化水准。