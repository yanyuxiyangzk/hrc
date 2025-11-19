# UI 改造任务清单（ui-revamp）

## 任务状态标记
- [ ] 待开始
- [-] 进行中
- [x] 已完成

## 任务列表

- [x] 建立品牌主题与色板
  - files: `frontend/lib/providers/app_provider.dart`, `frontend/lib/theme/brand_theme.dart`, `frontend/lib/theme/app_colors.dart`, `frontend/lib/theme/app_theme.dart`
  - implements: Requirements/主题统一、颜色落地
  - success: ✅ 应用可切换浅/深色主题，墨韵蓝和琉璃金品牌方案已落地
  - completed: 2025-10-12 - 品牌色彩已调整为墨韵蓝#1E3A8A+琉璃金#F59E0B方案
  - _Prompt:
    Implement the task for spec ui-revamp, first run spec-workflow-guide to get the workflow guide then implement the task:
    Role: Flutter theming engineer
    Task: Create `brand_theme.dart` and extend `ThemeProvider` to expose `ThemeData` with brand `ColorScheme`; wire into `main.dart`.
    Restrictions: Do not break existing routes/providers; avoid heavy filters globally.
    _Leverage: Existing `ThemeProvider`, `MaterialApp` wiring in `main.dart`.
    _Requirements: Requirements/品牌与视觉基调, 核心体验/主题统一
    Success: Hot reload shows updated theme colors across `LoginScreen`.

- [ ] 创建玻璃态导航组件 GlassNavBar
  - files: `frontend/lib/widgets/glass_nav_bar.dart`, `frontend/lib/screens/main_screen.dart`
  - implements: Requirements/玻璃态导航
  - success: 导航呈现半透明磨砂与高光，随滚动调整透明度
  - _Prompt:
    Implement the task for spec ui-revamp, first run spec-workflow-guide to get the workflow guide then implement the task:
    Role: Flutter UI components engineer
    Task: Build `GlassNavBar` using `BackdropFilter` and gradient border; integrate with `MainScreen` bottom nav.
    Restrictions: Keep blur area small; respect disableAnimations.
    _Leverage: Existing BottomNavigation structure.
    _Requirements: Design/GlassNavBar
    Success: Navigation visually matches glass effect and performs smoothly.

- [ ] 创建金属压印标题组件 EmbossedTitle
  - files: `frontend/lib/widgets/embossed_title.dart`, `frontend/lib/screens/login_screen.dart`
  - implements: Requirements/金属压印标题
  - success: 标题呈现金属渐变与压印阴影，交互时有轻微光效
  - _Prompt:
    Implement the task for spec ui-revamp, first run spec-workflow-guide to get the workflow guide then implement the task:
    Role: Flutter graphics UI engineer
    Task: Create `EmbossedTitle` using `ShaderMask`/`Paint` gradient and shadow layers; use in `LoginScreen`.
    Restrictions: Avoid custom painters with heavy per-frame work.
    _Leverage: Existing `Text` styles.
    _Requirements: Design/EmbossedTitle
    Success: Visual inspection shows embossed effect with brand gold.

- [ ] 改造通用按钮与表单（光效/玻璃）
  - files: `frontend/lib/widgets/common_button.dart`, `frontend/lib/widgets/common_form.dart`
  - implements: Requirements/动态光效, 通用风格统一
  - success: 按钮/输入框具备统一光效与状态样式（hover/press/focus）
  - _Prompt:
    Implement the task for spec ui-revamp, first run spec-workflow-guide to get the workflow guide then implement the task:
    Role: Flutter UX engineer
    Task: Update common widgets to use brand theme, add glow/shimmer states, glass backgrounds for inputs.
    Restrictions: Keep performance budget; respect disableAnimations.
    _Leverage: Existing common components.
    _Requirements: Design/Glow & Shimmer, Glass patterns
    Success: Login form looks consistent with new design.

- [ ] 登录页风格重构
  - files: `frontend/lib/screens/login_screen.dart`
  - implements: Requirements/关键页面-登录
  - success: 登录页采用 EmbossedTitle、玻璃态输入框与品牌按钮
  - _Prompt:
    Implement the task for spec ui-revamp, first run spec-workflow-guide to get the workflow guide then implement the task:
    Role: Flutter UI implementation engineer
    Task: Replace header/title with `EmbossedTitle`, apply glass inputs and glow buttons; ensure navigation works.
    Restrictions: Do not alter auth flow; use theme variables.
    _Leverage: New widgets from previous tasks.
    _Requirements: Design/Page refactor
    Success: Visual and interaction checks pass; no route loops.

- [ ] 暗色模式与动效开关
  - files: `frontend/lib/providers/theme_provider.dart`, `frontend/lib/main.dart`
  - implements: Requirements/可访问性与降级策略
  - success: 可切换暗色模式；系统“减少动画”时自动关闭动效
  - _Prompt:
    Implement the task for spec ui-revamp, first run spec-workflow-guide to get the workflow guide then implement the task:
    Role: Flutter accessibility engineer
    Task: Add motion toggle and dark mode variants; propagate through provider to widgets.
    Restrictions: Do not add heavy filters; keep API simple.
    _Leverage: ThemeProvider
    _Requirements: Requirements/非功能需求, Design/Motion
    Success: Toggle verified; performance stable.