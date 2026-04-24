# Pose鸭

Pose鸭是一款帮助用户完成姿势对齐、构图参考和智能抓拍的拍照辅助工具。

## 文档结构

```text
docs/
  development/
    PROJECT_STRUCTURE.md
    TECHNICAL_DESIGN.md
    UI_IMPLEMENTATION_PLAN.md
  progress/
    PROGRESS_TRACKER.md
  requirements/
    PRD.md
apps/
  api/
  mobile/
```

## 快速入口

- 产品需求文档：[PRD](D:/Github/pose-camera/docs/requirements/PRD.md)
- 技术设计文档：[TECHNICAL_DESIGN](D:/Github/pose-camera/docs/development/TECHNICAL_DESIGN.md)
- UI 实施计划：[UI_IMPLEMENTATION_PLAN](D:/Github/pose-camera/docs/development/UI_IMPLEMENTATION_PLAN.md)
- 项目结构说明：[PROJECT_STRUCTURE](D:/Github/pose-camera/docs/development/PROJECT_STRUCTURE.md)
- 项目进度跟踪：[PROGRESS_TRACKER](D:/Github/pose-camera/docs/progress/PROGRESS_TRACKER.md)

## 当前阶段

M3 + M4 核心链路完成，MVP 主流程代码完备，待真机验证。

### 已完成

- `apps/api`：NestJS + PostgreSQL + Prisma 全部核心接口均为真实数据库查询（categories / poses / users / favorites / reference-templates）；keypoints 数据结构已在 seed 中定义
- `apps/mobile`：Camera 页面集成 ML Kit Pose Detection（stream 模式），实时检测人体关键点，计算与选中姿势的相似度（0–100%），骨架叠层可视化；分数 ≥ 85% 持续约 1 秒后自动拍摄；Album 展示真实拍摄结果；完整流程：选姿势 → 骨架对齐 → 自动抓拍 → 相册查看

### 当前建议

1. 真机验证 ML Kit 骨架检测与坐标对齐（优先 Android）
2. 根据实测调优相似度阈值与计算算法（当前为简单归一化距离）
3. AlbumStore 持久化（解决重启后照片列表丢失）
4. 完善 Profile / 收藏前端集成（`users/me`、`favorites` 接口已就绪）

## 本地开发启动流程

推荐按“数据库 -> API -> 移动端”的顺序启动。

### 1. 启动 PostgreSQL

在项目根目录执行：

```bash
docker compose up -d
```

默认会启动本地 PostgreSQL：

- Host: `localhost`
- Port: `55432`
- Database: `pose_camera`
- Username: `postgres`
- Password: `postgres`

### 2. 启动 API

进入 `apps/api`：

```bash
cd apps/api
pnpm install
pnpm prisma:generate
pnpm prisma:migrate
pnpm prisma:seed
pnpm start:dev
```

如果只是日常开发，初始化完成后通常只需要执行：

```bash
cd apps/api
pnpm start:dev
```

接口健康检查：

```text
http://localhost:3000/api/health
```

如需查看数据库内容：

```bash
cd apps/api
pnpm prisma:studio
```

### 3. 启动 Flutter 移动端

进入 `apps/mobile`：

```bash
cd apps/mobile
flutter pub get
flutter run
```

### 4. Android 模拟器调试

推荐优先使用 Android 模拟器进行开发验证：

1. 先在 Android Studio 的 Device Manager 中启动模拟器
2. 在 `apps/mobile` 执行 `flutter devices`，确认 Flutter 已识别到模拟器
3. 再执行 `flutter run`

当前项目已对 Android 模拟器配置 API 地址，无需额外修改，默认访问：

```text
http://10.0.2.2:3000
```

### 5. 常用开发命令

API：

```bash
cd apps/api
pnpm start:dev
```

移动端：

```bash
cd apps/mobile
flutter run
```

Prisma Studio：

```bash
cd apps/api
pnpm prisma:studio
```

### 6. 首次开发建议检查项

1. `docker compose up -d` 后数据库正常启动
2. `http://localhost:3000/api/health` 可以访问
3. `pnpm prisma:seed` 已成功执行，Prisma Studio 中可以看到演示数据
4. `flutter devices` 能识别 Android 模拟器
5. App 启动后姿势库页面能正常拉取数据
