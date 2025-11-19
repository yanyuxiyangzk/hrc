# Project Structure Steering Document

## 项目整体结构
```
hrcapp/
├── .claude/                    # Claude Code 配置和steering文档
│   ├── steering/              # 项目指导文档
│   ├── agents/                # 专用代理配置
│   ├── commands/              # 自定义命令
│   └── templates/             # 文档模板
├── app/                       # React Web应用
├── archive/                   # 历史文档和旧版本
├── node_modules/              # 依赖包
├── *.md                       # 项目文档
└── package.json               # 项目配置
```

## 应用程序结构

### Web应用结构 (app/)
```
app/
├── public/                    # 静态资源
├── src/                       # 源代码
│   ├── components/            # 可复用组件
│   │   ├── common/           # 通用组件
│   │   ├── forms/            # 表单组件
│   │   ├── layout/           # 布局组件
│   │   └── ui/               # UI基础组件
│   ├── pages/                # 页面组件
│   │   ├── auth/             # 认证相关页面
│   │   ├── trading/          # 交易相关页面
│   │   ├── assets/           # 资产管理页面
│   │   └── profile/          # 用户中心页面
│   ├── hooks/                # 自定义Hooks
│   ├── services/             # API服务层
│   ├── store/                # 状态管理
│   ├── types/                # TypeScript类型定义
│   ├── utils/                # 工具函数
│   ├── styles/               # 样式文件
│   ├── assets/               # 静态资源
│   ├── App.tsx               # 应用主组件
│   └── main.tsx              # 应用入口点
├── package.json              # 依赖配置
├── tsconfig.json             # TypeScript配置
├── vite.config.ts            # Vite构建配置
└── eslint.config.js          # ESLint配置
```

### Flutter应用结构 (计划重建)
```
flutter_app/
├── lib/
│   ├── core/                 # 核心功能
│   │   ├── constants/        # 常量定义
│   │   ├── errors/           # 错误处理
│   │   ├── network/          # 网络配置
│   │   └── utils/            # 工具函数
│   ├── features/             # 功能模块
│   │   ├── auth/             # 用户认证
│   │   ├── trading/          # 交易功能
│   │   ├── assets/           # 资产管理
│   │   ├── profile/          # 用户中心
│   │   └── shared/           # 共享组件
│   ├── shared/               # 共享资源
│   │   ├── widgets/          # 通用组件
│   │   ├── models/           # 数据模型
│   │   ├── services/         # 服务层
│   │   └── providers/        # 状态管理
│   └── main.dart             # 应用入口
├── assets/                   # 静态资源
│   ├── images/               # 图片资源
│   ├── icons/                # 图标资源
│   └── fonts/                # 字体资源
├── test/                     # 测试文件
├── pubspec.yaml              # 依赖配置
└── analysis_options.yaml     # 代码分析配置
```

## 命名约定

### 文件和目录命名
- **目录**: 小写字母 + 下划线 (snake_case)
- **React组件**: PascalCase (UserProfile.tsx)
- **普通文件**: camelCase (userService.ts)
- **常量文件**: UPPER_SNAKE_CASE
- **样式文件**: kebab-case (.module.css)

### 代码命名规范
- **变量/函数**: camelCase
- **常量**: UPPER_SNAKE_CASE
- **类/组件**: PascalCase
- **接口**: PascalCase + I前缀 (IUserData)
- **类型**: PascalCase + Type后缀 (UserType)

### Git提交规范
```
<type>(<scope>): <description>

type: feat|fix|docs|style|refactor|test|chore
scope: auth|trading|ui|api|config
description: 简洁描述变更内容

例如：
feat(trading): add stablecoin exchange functionality
fix(auth): resolve login validation issue
ui(assets): improve asset card design
```

## 目录组织原则

### 按功能模块组织
- 每个功能模块独立目录
- 模块内包含相关的组件、服务、类型
- 避免深层嵌套，最多3-4层

### 分层架构
- **表现层**: 组件和页面
- **服务层**: API调用和业务逻辑
- **数据层**: 状态管理和数据模型
- **工具层**: 通用工具和配置

## 代码组织规范

### 导入顺序
```typescript
// 1. 第三方库
import React from 'react';
import { Box, Button } from '@chakra-ui/react';

// 2. 内部模块 (绝对路径)
import { useAuth } from '@/hooks/useAuth';
import { UserService } from '@/services/UserService';

// 3. 相对路径导入
import './Component.styles.css';
```

### 组件结构
```typescript
// 1. 导入
// 2. 类型定义
// 3. 组件主体
// 4. 样式对象 (如果使用CSS-in-JS)
// 5. 默认导出
```

## 配置文件结构

### TypeScript配置
- `tsconfig.json`: 基础配置
- `tsconfig.app.json`: 应用配置
- `tsconfig.node.json`: Node.js配置

### 构建配置
- `vite.config.ts`: Vite构建配置
- `eslint.config.js`: 代码规范配置
- `package.json`: 依赖和脚本配置

## 文档组织

### 项目级文档
- `README.md`: 项目概览和快速开始
- `PROJECT_OVERVIEW.md`: 详细项目说明
- `TECHNICAL_ARCHITECTURE.md`: 技术架构文档
- `API_SPECIFICATION.md`: API接口文档

### 模块级文档
- 每个主要模块包含README说明
- 复杂组件包含使用示例
- API服务包含接口说明

## 资源文件组织

### 静态资源
```
assets/
├── images/
│   ├── logos/               # Logo相关
│   ├── icons/               # 图标
│   ├── backgrounds/         # 背景图
│   └── avatars/             # 头像
├── fonts/                   # 字体文件
└── data/                    # 静态数据文件
```

### 样式文件
```
styles/
├── globals.css              # 全局样式
├── variables.css            # CSS变量
├── components/              # 组件样式
└── pages/                   # 页面样式
```

## 测试文件组织
- 测试文件与源文件同目录
- 使用 `.test.ts` 或 `.spec.ts` 后缀
- 集成测试放在独立的 `tests/` 目录

## 环境配置
- `.env.local`: 本地开发环境
- `.env.development`: 开发环境
- `.env.production`: 生产环境
- `.env.example`: 环境变量模板

## 版本控制
- `.gitignore`: Git忽略文件配置
- 不提交构建产物和依赖
- 敏感配置文件不入库
- 使用LFS管理大文件

## 部署结构
```
deploy/
├── docker/                  # Docker配置
├── k8s/                     # Kubernetes配置
├── nginx/                   # Nginx配置
└── scripts/                 # 部署脚本
```