# Git分支策略文档

> **文档版本**: v1.0
> **创建日期**: 2025-10-01
> **项目**: HRC非遗通平台优化
> **维护者**: DevOps/Backend团队

## 📋 分支策略概述

本项目采用改进的Git Flow分支策略，适配12周敏捷开发周期，确保代码质量和团队协作效率。

---

## 🌳 分支结构

### 主要分支 (Long-lived Branches)

#### `main` - 生产分支
- **用途**: 生产环境代码，始终保持可部署状态
- **保护级别**: 🔴 最高 (强制代码审查 + CI通过)
- **合并来源**: 仅接受来自`develop`的合并
- **部署**: 自动触发生产环境部署
- **标签**: 所有生产版本必须打tag (v1.0.0, v1.1.0等)

**分支保护规则**:
- ✅ 必须通过Pull Request合并
- ✅ 至少1个代码审查批准
- ✅ 所有CI检查通过(测试覆盖率≥80%)
- ✅ 禁止直接push
- ✅ 禁止force push

#### `develop` - 开发主分支
- **用途**: 开发环境集成分支，包含最新开发完成的功能
- **保护级别**: 🟡 中等 (要求CI通过)
- **合并来源**: 接受`feature/*`, `bugfix/*`, `hotfix/*`
- **部署**: 自动触发开发环境部署
- **同步**: 每个Sprint结束时合并到`main`

**分支保护规则**:
- ✅ 必须通过Pull Request合并
- ✅ 所有CI检查通过
- ⚠️ 代码审查推荐但非强制
- ✅ 禁止force push

---

### 临时分支 (Short-lived Branches)

#### `feature/*` - 功能开发分支
- **命名规范**: `feature/<task-id>-<short-description>`
- **示例**: `feature/task-1.1-environment-setup`, `feature/task-2.3-asset-api`
- **创建自**: `develop`
- **合并到**: `develop`
- **生命周期**: 1-5天 (单个任务完成后删除)

**创建流程**:
```bash
git checkout develop
git pull origin develop
git checkout -b feature/task-1.1-environment-setup
```

**完成流程**:
```bash
# 1. 确保代码已提交
git add .
git commit -m "feat(task-1.1): complete environment configuration"

# 2. 推送到远程
git push -u origin feature/task-1.1-environment-setup

# 3. 创建Pull Request到develop
# 4. 等待CI通过和代码审查
# 5. 合并后删除分支
git checkout develop
git pull origin develop
git branch -d feature/task-1.1-environment-setup
```

#### `bugfix/*` - Bug修复分支
- **命名规范**: `bugfix/<issue-id>-<short-description>`
- **示例**: `bugfix/issue-42-auth-validation-error`
- **创建自**: `develop`
- **合并到**: `develop`
- **生命周期**: 0.5-2天

#### `hotfix/*` - 紧急修复分支
- **命名规范**: `hotfix/<version>-<critical-issue>`
- **示例**: `hotfix/v1.0.1-security-vulnerability`
- **创建自**: `main` (生产环境紧急修复)
- **合并到**: `main` **和** `develop` (双向合并)
- **生命周期**: 0.5-1天 (最高优先级)

**紧急修复流程**:
```bash
# 1. 从main创建hotfix分支
git checkout main
git pull origin main
git checkout -b hotfix/v1.0.1-security-fix

# 2. 修复并测试
git add .
git commit -m "hotfix: patch security vulnerability in auth"

# 3. 推送并创建PR到main
git push -u origin hotfix/v1.0.1-security-fix

# 4. 合并到main后,同步到develop
git checkout develop
git merge hotfix/v1.0.1-security-fix
git push origin develop

# 5. 在main上打tag
git checkout main
git tag -a v1.0.1 -m "Hotfix: Security vulnerability patch"
git push origin v1.0.1
```

#### `release/*` - 发布准备分支 (可选)
- **命名规范**: `release/v<version>`
- **示例**: `release/v1.0.0`
- **创建自**: `develop`
- **合并到**: `main` **和** `develop`
- **用途**: 发布前最后的测试和文档更新
- **生命周期**: 1-3天

---

## 📝 提交消息规范 (Conventional Commits)

### 格式
```
<type>(<scope>): <subject>

<body>

<footer>
```

### Type类型
- `feat`: 新功能 (feature)
- `fix`: Bug修复
- `docs`: 文档更新
- `style`: 代码格式调整(不影响功能)
- `refactor`: 重构(不是新功能也不是修复)
- `perf`: 性能优化
- `test`: 测试相关
- `chore`: 构建/工具链相关
- `ci`: CI配置修改

### Scope范围
按照任务ID或模块划分:
- `task-1.1`: 环境配置
- `task-2.3`: Asset API
- `auth`: 认证模块
- `wallet`: 钱包模块
- `nft`: NFT模块
- `fund`: 基金模块

### 示例
```bash
# 功能开发
git commit -m "feat(task-2.3): implement asset upload API with Baidu BOS integration"

# Bug修复
git commit -m "fix(auth): resolve JWT token expiration edge case"

# 文档更新
git commit -m "docs(api): update authentication endpoint documentation"

# 重构
git commit -m "refactor(wallet): extract balance calculation to separate service"

# 性能优化
git commit -m "perf(nft): add database index for category and listing status"
```

### 完整示例 (多行提交)
```bash
git commit -m "feat(task-2.4): complete asset digitization feature

- Implement image upload to Baidu BOS
- Integrate Baidu AI cultural value evaluation
- Connect to Baidu NFT API for minting
- Add unit tests with 85% coverage

Closes #TASK-2.4
Co-Authored-By: Claude <noreply@anthropic.com>"
```

---

## 🔄 工作流程

### 日常开发流程

```mermaid
graph TB
    A[从develop拉取最新代码] --> B[创建feature分支]
    B --> C[编写代码+测试]
    C --> D[本地提交]
    D --> E{功能完成?}
    E -->|否| C
    E -->|是| F[推送到远程]
    F --> G[创建Pull Request]
    G --> H[CI自动检查]
    H --> I{CI通过?}
    I -->|否| J[修复问题]
    J --> C
    I -->|是| K[代码审查]
    K --> L{审查通过?}
    L -->|否| M[修改代码]
    M --> C
    L -->|是| N[合并到develop]
    N --> O[删除feature分支]
```

### Sprint发布流程

```mermaid
graph LR
    A[Sprint结束] --> B[develop冻结]
    B --> C[集成测试]
    C --> D{测试通过?}
    D -->|否| E[修复Bug]
    E --> C
    D -->|是| F[创建PR: develop→main]
    F --> G[最终审查]
    G --> H[合并到main]
    H --> I[打版本tag]
    I --> J[部署到生产环境]
```

---

## 🛡️ 分支保护策略

### GitHub/GitLab分支保护配置

**`main`分支**:
```yaml
protected_branches:
  main:
    require_pull_request: true
    required_approving_review_count: 1
    require_status_checks: true
    required_status_checks:
      - ci/lint
      - ci/test
      - ci/build
    enforce_admins: true
    allow_force_pushes: false
    allow_deletions: false
```

**`develop`分支**:
```yaml
protected_branches:
  develop:
    require_pull_request: true
    required_approving_review_count: 0
    require_status_checks: true
    required_status_checks:
      - ci/lint
      - ci/test
    enforce_admins: false
    allow_force_pushes: false
    allow_deletions: false
```

---

## 📅 Sprint周期与分支管理

### 12周开发周期对应分支策略

**Sprint 1-2 (Week 1-4)**: 基础功能开发
- 主要分支: `feature/task-1.*`, `feature/task-2.*`
- 合并频率: 每完成一个task合并到develop
- 发布: Sprint 2结束时合并develop到main (v0.1.0)

**Sprint 3-5 (Week 5-9)**: 核心功能开发
- 主要分支: `feature/task-3.*`, `feature/task-4.*`, `feature/task-5.*`
- 合并频率: 每完成一个task合并到develop
- 发布: Sprint 5结束时合并develop到main (v0.5.0)

**Sprint 6-7 (Week 10-12)**: 优化与测试
- 主要分支: `feature/task-6.*`, `feature/task-7.*`, `bugfix/*`
- 合并频率: 每天合并到develop
- 发布: Sprint 7结束时合并develop到main (v1.0.0)

---

## 🚨 冲突解决

### 处理合并冲突
```bash
# 1. 确保develop最新
git checkout develop
git pull origin develop

# 2. 切换到feature分支并rebase
git checkout feature/task-1.1-env-setup
git rebase develop

# 3. 如果有冲突,手动解决
# 编辑冲突文件,解决冲突标记

# 4. 标记冲突已解决
git add <resolved-file>
git rebase --continue

# 5. 强制推送(rebase后需要)
git push origin feature/task-1.1-env-setup --force-with-lease
```

### 避免冲突的最佳实践
- ✅ 每天至少一次从develop拉取最新代码
- ✅ 保持feature分支小而短(1-5天完成)
- ✅ 及早发现冲突,及时沟通解决
- ✅ 使用`git pull --rebase`代替`git pull`

---

## 📊 分支命名速查表

| 分支类型 | 命名格式 | 示例 | 生命周期 |
|---------|---------|------|---------|
| 功能开发 | `feature/<task-id>-<desc>` | `feature/task-2.3-asset-api` | 1-5天 |
| Bug修复 | `bugfix/<issue-id>-<desc>` | `bugfix/issue-42-auth-error` | 0.5-2天 |
| 紧急修复 | `hotfix/<version>-<desc>` | `hotfix/v1.0.1-security-fix` | 0.5-1天 |
| 发布准备 | `release/v<version>` | `release/v1.0.0` | 1-3天 |

---

## ✅ 检查清单

### 创建Pull Request前
- [ ] 代码已本地测试通过
- [ ] 遵循代码规范(ESLint/Prettier通过)
- [ ] 添加或更新了单元测试
- [ ] 测试覆盖率≥80%
- [ ] 更新了相关文档
- [ ] 提交消息符合Conventional Commits规范
- [ ] 从develop拉取了最新代码并解决冲突

### 审查Pull Request时
- [ ] 代码逻辑正确无明显bug
- [ ] 遵循项目架构和设计模式
- [ ] 代码可读性良好,有必要注释
- [ ] 测试覆盖关键路径
- [ ] 无性能或安全问题
- [ ] 符合验收标准

---

## 📚 参考资料

- [Git Flow原始论文](https://nvie.com/posts/a-successful-git-branching-model/)
- [Conventional Commits规范](https://www.conventionalcommits.org/)
- [GitHub Flow简化模型](https://docs.github.com/en/get-started/quickstart/github-flow)

---

**文档维护**: 随项目演进持续更新

**技术支持**: devops@hrcplatform.com
