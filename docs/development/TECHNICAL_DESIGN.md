# Pose鸭技术设计文档

## 1. 文档目标

本文档用于明确 Pose鸭 项目的 MVP 技术选型、系统架构、模块划分和开发落地顺序，作为前后端正式启动开发时的基础依据。

## 2. 技术选型结论

### 2.1 客户端

- 框架：Flutter
- 路由：go_router
- 状态管理：Riverpod
- 网络层：Dio
- 本地存储：Hive 或 Isar
- 相机能力：原生相机引擎（iOS AVFoundation / Android CameraX）+ Flutter PlatformView
- 震动反馈：haptic feedback 相关插件

选择 Flutter 的原因：

- 同时支持 iOS 和 Android，适合快速完成 MVP
- 相机叠层、手势缩放拖拽、动画反馈能力较强
- 相比 Web 技术栈，更适合高频实时图像交互场景
- 系统相机级画质、变焦和镜头控制下沉到原生层，Flutter 只负责业务 UI 和 pose 叠层

### 2.2 姿态识别与视觉能力

- MVP 首选：ML Kit Pose Detection
- 二期增强候选：MediaPipe Pose

当前推荐 ML Kit 的原因：

- 接入成本更低，适合先跑通拍摄主链路
- 在移动端落地更直接，工程风险较小
- 满足单人姿势引导、相似度计算、自动抓拍等核心需求

MediaPipe 更适合的后续方向：

- 视频姿态跟踪
- 连续动作引导
- 更复杂的骨架与姿态匹配效果

### 2.3 服务端

- 运行时：Node.js
- 框架：NestJS
- ORM：Prisma
- 数据库：PostgreSQL
- 缓存：Redis（可选）
- 文件存储：MinIO / OSS / S3
- 鉴权：JWT

选择 NestJS 的原因：

- 适合构建规范的中后台接口
- 模块化清晰，便于后续扩展姿势库、收藏、模板管理等能力
- 与 PostgreSQL 和 Prisma 的组合成熟稳定

### 2.4 管理后台

- 框架：Next.js
- 组件库：Ant Design

后台主要用于管理：

- 姿势模板
- 分类标签
- 示例图
- 推荐位与内容上下线

### 2.5 部署与运维

- 容器化：Docker
- 错误监控：Sentry
- 基础监控：Prometheus + Grafana（后期接入）

## 3. 系统架构

```mermaid
flowchart LR
  U["用户"] --> A["Flutter App"]

  subgraph Client["移动端客户端"]
    A --> C["Native Camera View 原生预览层"]
    A --> O["Pose Overlay 引导层"]
    A --> G["Gesture Controller 手势控制"]
    A --> P["Pose Engine 姿态识别"]
    A --> S["Similarity Service 相似度计算"]
    A --> L["Local Cache 本地缓存"]
  end

  subgraph Server["业务服务端"]
    B["NestJS API"]
    D["PostgreSQL"]
    R["Redis 可选"]
    F["Object Storage 图片素材"]
  end

  A -->|HTTPS| B
  B --> D
  B --> R
  B --> F
```

### 3.1 客户端职责

- 原生相机预览与高质量拍摄
- 姿势轮廓叠层渲染
- 拖拽、缩放、镜像与锁定
- 基础相机能力控制，包括前后摄切换、闪光灯、实况、倒计时、网格
- 低分辨率旁路分析帧上的实时姿态识别与相似度计算
- 自动倒计时抓拍
- 原始成片保存

### 3.1.1 相机体验硬性原则

- App 相机体验不得明显低于系统相机，包括画质、变焦、翻转、闪光灯、倒计时、网格和快门响应。
- 最终照片必须来自原生高质量拍照输出，不能使用预览帧或 pose 分析帧。
- 变焦控制必须由原生相机层维护连续状态，Flutter 侧不能高频驱动硬件 zoom。
- pose 检测只能作为旁路能力，不能影响主预览和主拍照质量。

### 3.2 服务端职责

- 姿势库内容管理
- 分类与推荐配置
- 收藏与用户配置
- 素材存储与分发

### 3.3 架构原则

- 姿态识别尽量在端侧完成，满足隐私要求
- 服务端以内容管理和业务数据管理为主
- MVP 阶段避免微服务拆分，优先单体模块化架构

## 4. 数据模型设计

### 4.1 users

- `id`
- `phone` / `openid` / `device_id`
- `nickname`
- `avatar_url`
- `created_at`
- `updated_at`

### 4.2 pose_categories

- `id`
- `name`
- `type`
- `sort_order`
- `created_at`

说明：`type` 用于区分 `scene`、`people_count`、`style`。

### 4.3 poses

- `id`
- `title`
- `cover_url`
- `sample_image_url`
- `description`
- `tips`
- `people_count`
- `difficulty`
- `is_featured`
- `status`
- `created_at`
- `updated_at`

说明：`status` 建议使用 `draft`、`published`、`archived`。

### 4.4 pose_category_relations

- `id`
- `pose_id`
- `category_id`

### 4.5 pose_keypoints

- `id`
- `pose_id`
- `version`
- `keypoints_json`
- `outline_json`
- `created_at`

说明：

- `keypoints_json` 用于存储标准姿势关键点模板
- `outline_json` 用于存储轮廓线或骨架绘制信息

### 4.6 favorites

- `id`
- `user_id`
- `pose_id`
- `created_at`

### 4.7 可选扩展表：reference_templates

- `id`
- `title`
- `image_url`
- `outline_json`
- `keypoints_json`
- `source_type`
- `status`
- `created_at`

适用于“复刻鸭”模块，将官方模板与用户上传参考图统一管理。

## 5. Flutter 客户端目录建议

```text
lib/
  app/
    app.dart
    router.dart
    bootstrap.dart

  core/
    constants/
    theme/
    network/
    storage/
    permissions/
    utils/
    widgets/

  features/
    camera/
      native_camera/
        native_camera_controller.dart
        native_camera_view.dart
      presentation/
        pages/
        widgets/
        controllers/
      domain/
        models/
        services/
      data/
        repositories/
        datasources/

    pose_library/
      presentation/
      domain/
      data/

    pose_detail/
      presentation/
      domain/
      data/

    favorites/
      presentation/
      domain/
      data/

    recreate_pose/
      presentation/
      domain/
      data/

  shared/
    models/
    repositories/
    providers/

  l10n/
```

## 6. 核心模块设计建议

### 6.1 NativeCameraController

负责通过 `MethodChannel` 封装原生相机初始化、生命周期管理、拍摄调用、变焦、闪光灯和前后摄切换。

建议统一纳管以下基础拍摄状态：

- 当前摄像头方向
- 闪光灯模式
- 实况拍摄开关
- 倒计时配置
- 网格显示状态
- 相册入口与最近照片缩略图状态

原生实现职责：

- iOS 使用 `AVCaptureSession`、`AVCapturePhotoOutput`、`AVCaptureVideoDataOutput`
- Android 使用 CameraX `Preview`、`ImageCapture`、`ImageAnalysis`
- 高质量拍照输出与低分辨率 pose 分析流分离

### 6.2 OverlayTransformController

负责姿势轮廓的拖拽、缩放、镜像、透明度和锁定逻辑。

### 6.3 PoseDetectionService

负责从预览帧中提取人体关键点，并向上层输出标准化结果。

### 6.4 PoseMatcherService

负责将当前人体关键点与姿势模板进行归一化匹配，产出相似度分值。

### 6.5 AutoCaptureService

负责根据相似度阈值触发倒计时和自动拍摄流程。

### 6.6 PhotoSaveService

负责保存原始相机成片，并确保引导层不会进入最终输出。

## 7. MVP 开发顺序

### 阶段一：拍摄主链路打通

- Flutter 工程初始化
- 原生相机预览能力接入
- 前后摄切换、闪光灯、实况、倒计时、网格等基础能力接入
- 姿势叠层渲染
- 拖拽、缩放、镜像、透明度、锁定
- 手动拍摄与保存

### 阶段二：姿态识别闭环

- 接入 ML Kit Pose Detection
- 输出人体关键点
- 建立姿势模板结构
- 实现相似度计算
- 完成对齐颜色反馈和自动抓拍

### 阶段三：内容与后台

- NestJS 服务初始化
- PostgreSQL 与 Prisma 建模
- 姿势库接口
- 收藏能力
- 管理后台搭建

### 阶段四：特色功能扩展

- 复刻鸭参考图导入
- 模板管理增强
- 视频动作引导预研
- UGC 姿势模板能力预留

## 8. 当前决策结论

- 客户端首选 Flutter
- 姿态识别 MVP 首选 ML Kit
- 服务端首选 NestJS + PostgreSQL + Prisma
- MVP 不引入微服务
- 相机模块必须以系统相机体验为硬性基线，核心拍摄链路采用原生相机引擎
- 识别逻辑以端侧实时处理为核心原则

该选型优先保证 MVP 的交付速度、实时体验与隐私约束，同时为后续视频模式和内容运营留出扩展空间。
