# UI 改造技术设计（ui-revamp）

## 技术栈与范围
- Flutter Web（运行目录：`frontend`）
- 主要改动：`lib/theme/`、`lib/providers/theme_provider.dart`、`lib/widgets/*`、`lib/screens/*`、`lib/main.dart`

## 主题与色板
- 在 `ThemeProvider` 中新增品牌主题：
  - `ColorScheme`：
    - `primary: Color(0xFF1E3A8A)` 墨韵蓝（传统青花瓷）
    - `secondary: Color(0xFFF59E0B)` 琉璃金（皇家金器）
    - `surface: Color(0xFFFFFFFF)` 卡片白（浅色）/ `0xFF1F2937`（暗色）
    - `background: Color(0xFFFAFAFA)` 宣纸白（浅色）/ `0xFF111827`（暗色）
    - `error: Color(0xFFEF4444)` 朱砂红
    - `onPrimary: Colors.white`（浅色）/ `Colors.white`（暗色）
  - 统一尺寸：`radius=16`、`shadowBlur=16`、`shadowSpread=0~2`、`duration=200ms`、`curve=Curves.easeOut`
  - 已实现文件：`app_colors.dart`、`app_theme.dart`

## 玻璃态导航（Glassmorphism）
- 组件：`GlassNavBar`（新建 `lib/widgets/glass_nav_bar.dart`）
- 技术实现：
  - `ClipRRect` + `BackdropFilter(ImageFilter.blur(sigmaX: 20, sigmaY: 20))`
  - 半透明层：`Colors.white.withOpacity(0.12)` + 边界高光线性渐变
  - 滚动监听：根据滚动位置调整透明度与阴影高度

## 金属压印标题（EmbossedTitle）
- 组件：`EmbossedTitle`（新建 `lib/widgets/embossed_title.dart`）
- 技术实现：
  - 文本渐变：`ShaderMask` 或 `Paint` 渐变填充（琉璃金 `#F59E0B` 到浅金 `#FCD34D`）
  - 压印效果：双层 `Shadow`（内阴影模拟用叠层）与轻微描边
  - 动态光效：`AnimatedSwitcher`/`AnimatedOpacity` 控制微动

## 动态光效（Glow / Shimmer）
- 组件增强：`CommonButton`、图标与卡片统一增加光效能力
- 技术实现：
  - Glow：`BoxShadow(color: accentGold.withOpacity(0.25), blurRadius: 12)`，交互时过渡到更亮的值
  - Shimmer：`Shimmer` 风格（自研轻量版或引入包），避免性能开销过大
  - Motion：`ImplicitlyAnimatedWidget` 与 `AnimationController` 结合关键交互
  - 品牌金光效：琉璃金 `#F59E0B` 配合30%透明度

## 通用组件改造
- `common_button.dart`：
  - 采用墨韵蓝主色、圆角16px与光效，loading/disabled 状态统一
  - 重要操作使用琉璃金渐变
- `common_form.dart`：
  - 输入框玻璃态背景、聚焦高光（墨韵蓝描边）、错误态朱砂红提示与清除按钮
- `card`/`dialog`：
  - 半透明玻璃底板、投影与高光，支持深浅色
  - 卡片背景：浅色 `#FFFFFF`，暗色 `#1F2937`

## 页面改造
- 登录页：
  - 顶部 `EmbossedTitle` 与品牌徽标（圆形金属徽章）
  - 表单与按钮采用玻璃与光效规范
- 主界面/BottomNavigation：
  - 使用 `GlassNavBar`，选中项有柔光与金属标签效果

## 动效与系统设置
- Respect 系统“减少动画”设置（`MediaQuery.of(context).disableAnimations` 或自定义开关）
- 所有动效在该设置下降级为静态样式

## 结构与目录
- `lib/theme/brand_theme.dart`：集中定义色板、尺寸与通用样式变量（待创建）
- `lib/theme/app_colors.dart`：当前色彩定义（已存在）
- `lib/theme/app_theme.dart`：主题配置（已存在）
- `lib/widgets/glass_nav_bar.dart`、`lib/widgets/embossed_title.dart`（待创建）
- `lib/providers/app_provider.dart`：主题模式与动效开关（已存在）

## 风险与规避
- Web 上的模糊与阴影成本较高：控制 blur 阶段与面积，避免大面积高斯模糊
- Shimmer 实现需轻量：可基于 `AnimatedGradient` 实现，避免持续重绘

## 验收与度量
- 首屏与导航稳定 60fps（Chrome DevTools Performance）
- 明确对比度与暗色模式下的文本可读性（墨韵蓝 #1E3A8A 与白色对比度 ≥ 4.5:1）
- 登录与主导航视觉达到墨韵蓝+琉璃金品牌风格一致性
- brand_theme.dart 文件已创建，设计变量集中管理