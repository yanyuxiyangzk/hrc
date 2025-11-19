# UI Royal Gold Theme - Tasks Document

## 阶段1：核心色彩系统更新

- [ ] 1. 更新主色彩定义文件 AppColors
  - File: lib/theme/colors.dart
  - 将现有的棕色/金色主题更新为皇家金色系
  - 定义主色调、辅助色、强调色的完整色彩体系
  - Purpose: 建立统一的皇家金色彩基础
  - _Leverage: 现有的 AppColors 类结构_
  - _Requirements: 1.1, 1.2_
  - _Prompt: Role: UI/UX Designer specializing in color systems and Material Design | Task: Update AppColors class with Royal Gold color system following requirements 1.1 and 1.2, maintaining existing class structure while replacing brown/gold colors with Royal Gold (#D4AF37), Dark Gold (#B8860B), and Light Gold (#F7E98E) | Restrictions: Must maintain existing color property names, ensure WCAG 2.1 AA contrast compliance, preserve gradient definitions | Success: All color values updated to Royal Gold system, contrast ratios verified, existing component references remain functional_

- [ ] 2. 更新工具色彩类 ThemeColors
  - File: lib/utils/theme_colors.dart
  - 将蓝色主题更新为墨韵黑+皇家金配色
  - 更新文本色、背景色、边框色等功能性颜色
  - Purpose: 统一工具类色彩定义，支持墨韵黑主题
  - _Leverage: 现有的 ThemeColors 类结构_
  - _Requirements: 1.3, 1.4_
  - _Prompt: Role: Flutter Developer with expertise in theme systems and color management | Task: Transform ThemeColors class from blue theme to Ink Black + Royal Gold system following requirements 1.3 and 1.4, updating primary (#D4AF37), secondary (#B8860B), accent (#FFD700), textPrimary (#1C1C1E), textSecondary (#2C2C2E), background (#FAFAFA) | Restrictions: Must preserve all existing property names, maintain backward compatibility, ensure proper contrast for accessibility | Success: All colors updated to new theme, existing component integrations work seamlessly, accessibility standards maintained_

- [ ] 3. 更新主应用主题配置
  - File: lib/main.dart
  - 更新 MaterialApp 的 ColorScheme 配置
  - 将种子颜色从蓝色改为皇家金色
  - Purpose: 在应用级别应用新的色彩主题
  - _Leverage: 现有的 MaterialApp 和 ThemeData 配置_
  - _Requirements: 2.1_
  - _Prompt: Role: Flutter Developer specializing in Material Design 3 and theme configuration | Task: Update MaterialApp theme configuration in main.dart following requirement 2.1, changing ColorScheme.fromSeed from blue (#1890FF) to Royal Gold (#D4AF37), configuring primary, secondary, surface colors appropriately | Restrictions: Must maintain Material Design 3 compliance, preserve existing theme structure, ensure proper color inheritance | Success: App launches with Royal Gold theme, all Material components inherit correct colors, theme consistency across the application_

## 阶段2：导航和核心组件适配

- [ ] 4. 更新底部导航栏主题
  - File: lib/screens/main_screen.dart
  - 更新 BottomNavigationBar 的选中颜色配置
  - 确保与新主题的一致性
  - Purpose: 统一导航组件的视觉风格
  - _Leverage: 现有的 BottomNavigationBar 配置_
  - _Requirements: 2.2_
  - _Prompt: Role: Flutter UI Developer with expertise in navigation components and Material Design | Task: Update BottomNavigationBar theme in main_screen.dart following requirement 2.2, changing selectedItemColor from Theme.of(context).primaryColor to use Royal Gold theme colors, ensuring visual consistency | Restrictions: Must maintain existing navigation structure, preserve functionality, ensure proper color contrast for selected/unselected states | Success: Navigation bar displays with Royal Gold selected items, proper contrast maintained, navigation functionality preserved_

- [ ] 5. 更新首页导航栏配置
  - File: lib/screens/home_screen.dart
  - 移除硬编码的蓝色值 (0xFF1890FF)
  - 使用主题色彩引用替代
  - Purpose: 消除硬编码颜色，统一使用主题系统
  - _Leverage: 更新后的 ThemeColors 类_
  - _Requirements: 2.3_
  - _Prompt: Role: Flutter Developer focused on theme consistency and code maintainability | Task: Remove hardcoded blue color (0xFF1890FF) from home_screen.dart following requirement 2.3, replace with ThemeColors.primary references, ensure proper theme integration | Restrictions: Must not break existing functionality, maintain visual hierarchy, use only theme-based color references | Success: No hardcoded colors remain, navigation uses theme colors consistently, visual appearance matches design specifications_

- [ ] 6. 更新AppBar主题样式
  - File: Multiple screen files with AppBar usage
  - 统一所有AppBar的背景色和前景色
  - 应用墨韵黑背景和皇家金文字/图标
  - Purpose: 创建一致的页面头部视觉体验
  - _Leverage: 各screen文件中的现有AppBar配置_
  - _Requirements: 2.4_
  - _Prompt: Role: Flutter UI Developer specializing in AppBar theming and visual consistency | Task: Update all AppBar configurations across screen files following requirement 2.4, applying Ink Black background (#1C1C1E) and Royal Gold foreground colors, ensuring consistent header styling | Restrictions: Must preserve existing AppBar functionality, maintain proper contrast ratios, update all screen files systematically | Success: All AppBars display with consistent Ink Black background and Royal Gold text/icons, proper accessibility maintained across all screens_

## 阶段3：组件样式统一

- [ ] 7. 更新卡片和容器样式
  - File: Multiple screen files with Container and Card widgets
  - 统一卡片背景色、边框色、阴影效果
  - 应用新的色彩系统到所有容器组件
  - Purpose: 确保所有容器组件的视觉一致性
  - _Leverage: 现有的Container和Card组件配置_
  - _Requirements: 3.1_
  - _Prompt: Role: Flutter UI Developer with expertise in Material Design cards and container styling | Task: Update all Card and Container components following requirement 3.1, applying consistent white backgrounds (#FFFFFF), light gray borders (#E5E5E7), and subtle shadows, ensuring visual harmony with Royal Gold theme | Restrictions: Must maintain existing layout structure, preserve component functionality, apply changes systematically across all files | Success: All cards and containers display with consistent styling, proper visual hierarchy maintained, theme integration complete_

- [ ] 8. 更新按钮样式主题
  - File: Multiple screen files with button components
  - 统一ElevatedButton、TextButton、OutlinedButton样式
  - 应用皇家金色主按钮和相应的次要按钮样式
  - Purpose: 创建一致的交互元素视觉体验
  - _Leverage: 现有的按钮组件和Material Design按钮主题_
  - _Requirements: 3.2_
  - _Prompt: Role: Flutter UI Developer specializing in button theming and interaction design | Task: Update all button styles following requirement 3.2, configuring ElevatedButton with Royal Gold background and white text, TextButton with Royal Gold text, OutlinedButton with Royal Gold border and text | Restrictions: Must preserve button functionality, maintain proper touch targets, ensure accessibility compliance | Success: All buttons display with consistent Royal Gold styling, proper interaction states maintained, accessibility standards met_

- [ ] 9. 更新文本样式和颜色
  - File: Multiple screen files with Text widgets
  - 替换所有硬编码的文本颜色
  - 使用墨韵黑色系的文本颜色层次
  - Purpose: 建立清晰的文本层次和可读性
  - _Leverage: 更新后的 ThemeColors 文本颜色定义_
  - _Requirements: 3.3_
  - _Prompt: Role: Flutter Developer with expertise in typography and text styling | Task: Update all Text widget colors following requirement 3.3, replacing hardcoded colors with ThemeColors.textPrimary (#1C1C1E), textSecondary (#2C2C2E), textTertiary (#48484A) based on text hierarchy | Restrictions: Must maintain text readability, preserve existing text structure, ensure proper contrast ratios | Success: All text displays with consistent Ink Black color system, proper hierarchy established, readability maintained across all content_

## 阶段4：特殊组件和交互状态

- [ ] 10. 更新表单组件样式
  - File: Screen files with form inputs and validation
  - 统一TextField、Dropdown等表单组件的主题
  - 应用皇家金色的焦点状态和边框样式
  - Purpose: 创建一致的表单交互体验
  - _Leverage: 现有的表单组件和Material Design输入主题_
  - _Requirements: 4.1_
  - _Prompt: Role: Flutter Developer specializing in form design and input component theming | Task: Update all form components following requirement 4.1, applying Royal Gold focus colors, proper border styling, and consistent input field appearance across TextField, DropdownButton, and other form elements | Restrictions: Must maintain form functionality, preserve validation states, ensure proper accessibility for form inputs | Success: All form components display with consistent Royal Gold focus states, proper visual feedback maintained, form usability preserved_

- [ ] 11. 更新图标和装饰元素
  - File: Multiple screen files with Icon widgets and decorative elements
  - 统一图标颜色使用主题色彩
  - 更新装饰性元素的配色方案
  - Purpose: 确保所有视觉元素的主题一致性
  - _Leverage: 现有的Icon组件和装饰元素_
  - _Requirements: 4.2_
  - _Prompt: Role: Flutter UI Developer with expertise in iconography and visual consistency | Task: Update all Icon widgets and decorative elements following requirement 4.2, applying appropriate theme colors (Royal Gold for primary icons, Ink Black for secondary icons), ensuring visual harmony | Restrictions: Must preserve icon functionality, maintain visual hierarchy, use semantic color choices for different icon types | Success: All icons display with appropriate theme colors, visual consistency maintained, proper semantic color usage implemented_

- [ ] 12. 更新加载和状态指示器
  - File: Screen files with loading indicators and progress bars
  - 统一CircularProgressIndicator、LinearProgressIndicator样式
  - 应用皇家金色的进度指示器主题
  - Purpose: 创建一致的加载和进度反馈体验
  - _Leverage: 现有的进度指示器组件_
  - _Requirements: 4.3_
  - _Prompt: Role: Flutter Developer specializing in progress indicators and loading states | Task: Update all progress indicators following requirement 4.3, configuring CircularProgressIndicator and LinearProgressIndicator with Royal Gold colors, ensuring consistent loading state appearance | Restrictions: Must maintain loading functionality, preserve animation performance, ensure proper visibility against backgrounds | Success: All progress indicators display with Royal Gold colors, loading states are visually consistent, performance maintained_

## 阶段5：测试和验证

- [ ] 13. 执行视觉回归测试
  - File: 所有更新的screen文件
  - 对比更新前后的UI截图
  - 验证色彩应用的正确性和一致性
  - Purpose: 确保UI更新的质量和一致性
  - _Leverage: Flutter测试框架和截图对比工具_
  - _Requirements: 5.1_
  - _Prompt: Role: QA Engineer with expertise in Flutter testing and visual regression testing | Task: Perform comprehensive visual regression testing following requirement 5.1, capturing screenshots of all updated screens, comparing before/after states, documenting any inconsistencies or issues | Restrictions: Must test on multiple device sizes, verify color accuracy, ensure no functionality regressions | Success: All screens display correctly with Royal Gold theme, no visual regressions detected, color consistency verified across all components_

- [ ] 14. 验证可访问性合规性
  - File: 所有UI组件
  - 检查色彩对比度是否符合WCAG 2.1 AA标准
  - 测试色盲友好性和高对比度模式
  - Purpose: 确保新主题的可访问性标准
  - _Leverage: 可访问性测试工具和色彩对比度检查器_
  - _Requirements: 5.2_
  - _Prompt: Role: Accessibility Specialist with expertise in WCAG guidelines and color accessibility | Task: Verify accessibility compliance following requirement 5.2, testing color contrast ratios, color blindness compatibility, and high contrast mode support for the Royal Gold theme | Restrictions: Must meet WCAG 2.1 AA standards, test with accessibility tools, ensure compatibility with assistive technologies | Success: All color combinations meet accessibility standards, theme is color-blind friendly, high contrast mode functions properly_

- [ ] 15. 性能和兼容性测试
  - File: 整个应用
  - 测试主题更新对应用性能的影响
  - 验证在不同设备和系统版本上的兼容性
  - Purpose: 确保主题更新不影响应用性能和兼容性
  - _Leverage: Flutter性能分析工具和设备测试_
  - _Requirements: 5.3_
  - _Prompt: Role: Performance Engineer with expertise in Flutter optimization and cross-platform compatibility | Task: Conduct performance and compatibility testing following requirement 5.3, measuring rendering performance, memory usage, and testing across different Android/iOS versions and device configurations | Restrictions: Must maintain existing performance benchmarks, test on representative device range, identify any performance regressions | Success: No performance degradation detected, theme works consistently across all target devices and OS versions, memory usage remains optimal_

## 完成标准

### 视觉标准
- [ ] 所有界面元素使用统一的皇家金+墨韵黑色彩系统
- [ ] 色彩对比度符合WCAG 2.1 AA标准
- [ ] 视觉层次清晰，信息架构合理

### 技术标准
- [ ] 无硬编码颜色值，全部使用主题系统
- [ ] 代码结构清晰，易于维护
- [ ] 性能无回归，兼容性良好

### 用户体验标准
- [ ] 界面美观，符合品牌调性
- [ ] 交互反馈清晰，操作流畅
- [ ] 可访问性良好，支持无障碍使用

## 风险和缓解措施

### 风险1：色彩对比度不足
- **缓解措施**：使用对比度检查工具验证所有色彩组合
- **应急方案**：调整色彩饱和度和明度以满足可访问性要求

### 风险2：现有功能受影响
- **缓解措施**：分阶段更新，每个阶段后进行功能测试
- **应急方案**：保留原始文件备份，必要时快速回滚

### 风险3：性能影响
- **缓解措施**：使用性能分析工具监控渲染性能
- **应急方案**：优化主题配置，减少不必要的重绘操作