# Pose鸭项目结构说明

## 1. 文档目标

本文档用于约定 Pose鸭 项目的目录组织方式，确保客户端、服务端、后台和文档资产在仓库内具备统一且可扩展的结构。

## 2. 仓库推荐结构

```text
pose-camera/
  docs/
    development/
      CAMERA_PARITY_BASELINE.md
      CAMERA_DEVICE_QA_CHECKLIST.md
      PROJECT_STRUCTURE.md
      TECHNICAL_DESIGN.md
    progress/
      PROGRESS_TRACKER.md
    requirements/
      PRD.md

  apps/
    mobile/
    api/
    admin/

  packages/
    shared/
    config/

  scripts/

  README.md
```

## 3. 目录职责说明

### 3.1 docs

用于存放需求、技术设计、项目结构、进度记录等非代码文档。

- `development/`：技术设计、工程结构、开发规范
- `progress/`：里程碑、周期记录、风险与决策追踪
- `requirements/`：PRD、需求澄清、范围定义

### 3.2 apps

用于存放实际业务应用。

- `mobile/`：Flutter 移动端工程
- `api/`：NestJS 服务端工程
- `admin/`：Next.js 管理后台工程

### 3.3 packages

用于存放可复用模块与共享配置。

- `shared/`：共享类型、常量、接口定义、业务模型
- `config/`：ESLint、TypeScript、Prettier、构建配置等共享配置

如果 MVP 阶段尚未形成真实复用需求，可以先保留目录，不必立即复杂化。

### 3.4 scripts

用于存放初始化脚本、构建脚本、数据导入脚本和开发辅助工具。

## 4. 移动端目录建议

`apps/mobile` 推荐采用 feature-first 结构。相机模块已引入原生平台能力，因此除 Flutter `lib/` 外，还会涉及 `ios/Runner` 与 `android/app/src/main/kotlin` 下的原生实现：

```text
apps/mobile/
  lib/
    app/
    core/
    features/
      camera/
        native_camera/
        presentation/
        data/
    shared/
    l10n/

  ios/
    Runner/
      NativeCameraPlugin.swift

  android/
    app/src/main/kotlin/com/example/pose_camera_mobile/
      MainActivity.kt
      camera/

  test/
  pubspec.yaml
```

### 4.1 app

放置应用启动、全局路由、基础注入等入口文件。

### 4.2 core

放置跨业务模块共享的基础设施能力，例如：

- 网络请求
- 权限管理
- 主题配置
- 存储封装
- 通用工具函数
- 全局公共组件

### 4.3 features

按业务模块拆分，例如：

- `camera`
- `pose_library`
- `pose_detail`
- `favorites`
- `recreate_pose`

每个 feature 内建议再拆为：

- `native_camera/`：Flutter 与原生相机的 bridge、状态模型、PlatformView 包装（仅相机模块需要）
- `presentation/`
- `domain/`
- `data/`

### 4.4 shared

放置跨 feature 共享的模型、provider、仓储接口等。

## 5. 服务端目录建议

`apps/api` 推荐采用模块化 NestJS 结构：

```text
apps/api/
  src/
    app.module.ts
    common/
    modules/
      auth/
      users/
      poses/
      categories/
      favorites/
      uploads/
    prisma/

  prisma/
  test/
  package.json
```

### 5.1 common

放置通用基础能力：

- DTO 基类
- 异常处理
- 守卫与拦截器
- 通用工具
- 返回结构封装

### 5.2 modules

按业务能力划分服务模块，便于按功能扩展和维护。

### 5.3 prisma

用于数据库 schema、迁移文件与种子数据管理。

## 6. 管理后台目录建议

`apps/admin` 推荐采用页面与业务域结合的结构：

```text
apps/admin/
  src/
    app/
    components/
    services/
    features/
      pose-management/
      category-management/
      banner-management/
```

后台重点面向内容运营，不需要过早复杂化，但应保证“姿势模板管理”具备清晰边界。

## 7. 开发阶段建议

### 7.1 当前阶段

当前仓库仍处于文档阶段，可以先保持：

```text
docs/
README.md
```

### 7.2 工程初始化阶段

进入开发时按以下顺序创建目录：

1. `apps/mobile`
2. `apps/api`
3. `apps/admin`
4. `packages/shared`
5. `scripts`

### 7.3 演进原则

- 优先保持目录清晰，避免过早抽象
- 有真实复用再沉淀 `packages`
- 以业务边界而不是技术分层命名顶层目录
- 文档始终与代码结构同步更新

## 8. 当前结论

推荐仓库以 `docs + apps + packages + scripts` 作为中长期结构基础。

对于 Pose鸭 当前阶段，先把文档体系和移动端 MVP 路径明确，再逐步补齐服务端和后台工程，是最稳妥的推进方式。
