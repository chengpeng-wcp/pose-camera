# Pose鸭

Pose鸭是一款帮助用户完成姿势对齐、构图参考和智能抓拍的拍照辅助工具。

## 文档结构

```text
docs/
  development/
    CAMERA_PARITY_BASELINE.md
    CAMERA_DEVICE_QA_CHECKLIST.md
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
- 相机体验基线：[CAMERA_PARITY_BASELINE](D:/Github/pose-camera/docs/development/CAMERA_PARITY_BASELINE.md)
- 相机真机验收清单：[CAMERA_DEVICE_QA_CHECKLIST](D:/Github/pose-camera/docs/development/CAMERA_DEVICE_QA_CHECKLIST.md)
- UI 实施计划：[UI_IMPLEMENTATION_PLAN](D:/Github/pose-camera/docs/development/UI_IMPLEMENTATION_PLAN.md)
- 项目结构说明：[PROJECT_STRUCTURE](D:/Github/pose-camera/docs/development/PROJECT_STRUCTURE.md)
- 项目进度跟踪：[PROGRESS_TRACKER](D:/Github/pose-camera/docs/progress/PROGRESS_TRACKER.md)

## 当前阶段

M3 + M4 核心链路完成，M5 系统相机级体验改造已进入真机验收阶段。

### 已完成

- `apps/api`：NestJS + PostgreSQL + Prisma 全部核心接口均为真实数据库查询（categories / poses / users / favorites / reference-templates）；keypoints 数据结构已在 seed 中定义
- `apps/mobile`：Camera 主链路已切换为原生相机引擎（iOS AVFoundation / Android CameraX），Flutter 负责业务 UI 与 pose 叠层；高质量拍照输出与低分辨率 pose 分析旁路解耦；Album 展示真实拍摄结果

### 当前建议

1. 按 `CAMERA_DEVICE_QA_CHECKLIST.md` 做系统相机 A/B 真机验收
2. 根据实测调优 iOS / Android 原生相机参数
3. 接回 pose 检测结果与自动抓拍闭环
4. AlbumStore 持久化（解决重启后照片列表丢失）
5. 完善 Profile / 收藏前端集成（`users/me`、`favorites` 接口已就绪）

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

### 5. Android 真机 USB 调试

当使用 USB 连接 Android 真机时，`10.0.2.2` 不再可用，它只适用于 Android 模拟器。

建议按以下步骤操作：

1. 先启动后端服务，并确认健康检查可访问：

```text
http://localhost:3000/api/health
```

2. 查看真机设备 ID：

```bash
adb devices
```

3. 对指定真机建立 USB 反向代理（将手机的 `3000` 端口映射到电脑的 `3000` 端口）：

```bash
adb -s <deviceId> reverse tcp:3000 tcp:3000
```

例如：

```bash
adb -s 8e35b4ba reverse tcp:3000 tcp:3000
```

4. 可通过以下命令确认映射成功：

```bash
adb -s <deviceId> reverse --list
```

5. 真机调试时，将 `apps/mobile/lib/core/network/api_client.dart` 中 Android 的 API 地址改为：

```text
http://127.0.0.1:3000
```

即：

```dart
case TargetPlatform.android:
  return 'http://127.0.0.1:3000';
```

6. 重新执行：

```bash
cd apps/mobile
flutter run -d <deviceId>
```

注意：

- `10.0.2.2:3000` 仅适用于 Android 模拟器
- `127.0.0.1:3000` + `adb reverse` 适用于 USB 真机调试
- 如果需要切回模拟器调试，请把 Android API 地址恢复为 `http://10.0.2.2:3000`

### 6. 常用开发命令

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

### 7. 首次开发建议检查项

1. `docker compose up -d` 后数据库正常启动
2. `http://localhost:3000/api/health` 可以访问
3. `pnpm prisma:seed` 已成功执行，Prisma Studio 中可以看到演示数据
4. `flutter devices` 能识别 Android 模拟器
5. App 启动后姿势库页面能正常拉取数据
