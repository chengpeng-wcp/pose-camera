# Pose鸭项目进度跟踪

## 1. 文档目标

本文档用于记录 Pose鸭 项目的阶段目标、当前状态、已完成事项、下一步计划和关键风险，作为项目推进过程中的统一跟踪入口。

## 2. 项目状态总览

- 项目名称：Pose鸭
- 当前日期：2026-04-24
- 当前阶段：M4 进行中（ML Kit 姿态识别）
- 总体状态：进行中

## 3. 当前已完成

### 3.1 需求与方案

- 已完成产品 PRD 初稿整理
- 已明确核心业务流程：选场景、选姿势、对齐拍摄、智能反馈、成片保存
- 已明确 MVP 核心模块：相机拍摄、姿势库、相册、个人中心
- 已完成技术选型：Flutter + NestJS + PostgreSQL + Prisma
- 已明确姿态识别 MVP 优先使用 ML Kit Pose Detection

### 3.2 文档与设计资产

- 已建立 `docs/requirements/PRD.md`
- 已建立 `docs/development/TECHNICAL_DESIGN.md`
- 已建立 `docs/development/PROJECT_STRUCTURE.md`
- 已建立 `docs/development/UI_IMPLEMENTATION_PLAN.md`
- 已补充 `docs/ui-screenshots/` 作为页面实现参考
- 已更新 README 为项目入口与当前阶段说明

### 3.3 后端进展

- 已建立 `apps/api` NestJS 工程骨架
- 已完成 Prisma schema 与初始 migration
- 已完成 PostgreSQL Docker 配置，默认使用 `55432` 端口
- 已完成 `npm run build`、`npx prisma migrate deploy`、服务启动与健康检查验证
- 已完成默认 seed 数据脚本：
  - 1 个演示用户
  - 6 个姿势分类
  - 4 条姿势数据（含 keypoints / outline JSON）
  - 1 条收藏数据
  - 3 条参考模板数据
- 以下接口均为真实 Prisma 查询（非 mock）：
  - `GET /api/categories`
  - `GET /api/poses`（支持 `categoryId` 过滤，返回含 keypoints 数据）
  - `GET /api/users/me`
  - `GET /api/favorites`
  - `GET /api/reference-templates`（已完成，前端暂未调用）
- `POST /api/uploads/sign` 仍为占位实现（返回示例 URL）

### 3.4 移动端进展

- 已建立 `apps/mobile` Flutter 工程骨架
- 已完成 Camera、Pose Library、Album、Profile 及登录/会员/语言/FAQ/协议页基础页面结构
- 已完成主要路由骨架与页面跳转预览
- 已完成 `flutter analyze` 与 `flutter test`
- 已接入最小网络层（`ApiClient`，自动适配 Android 模拟器地址）
- 已将 Pose Library 页面接入真实 API（分类列表 + 姿势列表，含封面、难度、人数等）
- 已支持在 Pose Library 选择姿势后回到 Camera 页面展示参考图
- **Camera 页面已完整实现拍摄主链路**：
  - 使用 `camera` 包控制硬件相机，支持权限申请与预览
  - 调用 `controller.takePicture()` 拍摄，复制到应用文档目录（`pose_duck_[timestamp].jpg`）
  - 拍摄结果写入 `AlbumStore`，Album 页面即时可见
  - 支持参考图叠层（透明度/缩放可调）、网格线、姿势提示
- **Album 页面已完整实现本地相册**：
  - 读取 `AlbumStore` 中的照片，网格展示本地文件
  - 支持选择模式删除（文件系统与状态同步）
  - 每张照片绑定拍摄时的姿势标题

### 3.5 ML Kit 姿态识别接入（M4）

- 新增 `google_mlkit_pose_detection: ^0.12.0` 依赖
- 新增 `PoseDetectorService`（`camera/data/`）：
  - 封装 ML Kit PoseDetector（stream 模式）
  - 处理 Android NV21 / iOS BGRA8888 帧格式转换
  - 将关键点坐标从相机原始空间转换为归一化 [0,1]（含旋转变换）
  - 内置 `_busy` 标志防止帧处理并发
- 新增 `PoseSimilarity`（`camera/data/`）：
  - 基于归一化欧式距离计算检测骨架与模板骨架相似度（0–1）
- 新增 `SkeletonOverlay` widget（`camera/presentation/widgets/`）：
  - CustomPainter 绘制实时骨架线段与关键点（颜色随分数变化：红→黄→绿）
  - 顶部居中展示百分比分数徽章
  - 分数 ≥ 85% 时底部展示"Hold still!"自动抓拍进度条
- `PoseItem` 模型新增 `keypoints` 字段，解析 API 已返回的归一化关键点数组（单人姿势）
- Camera 页面集成完毕：
  - 相机初始化后启动 `startImageStream`，每 3 帧处理一次（≈10fps）
  - 实时计算与选中姿势的相似度，`SkeletonOverlay` 叠加在参考图与 UI 控件之间
  - 连续 15 帧（≈1s）匹配度 ≥ 85% 时自动拍摄
  - 拍摄前停流、完成后恢复

## 4. 当前待完成

### 4.1 ML Kit 调优（M4 后续）

- 首次启动需下载 ML Kit 模型（需联网），可考虑离线捆绑模型
- 相似度计算目前为简单归一化距离，可改进为尺度不变比较（按躯干高度归一化）
- 自动抓拍阈值（85%/15帧）需真机测试后校准
- 前置摄像头使用时坐标镜像问题待验证

### 4.2 已知局限（非阻塞）

- `AlbumStore` 为纯内存存储，应用重启后照片列表丢失（文件仍在磁盘，但不自动恢复）
- Album 页面"保存到手机相册"按钮仅弹 Toast，无真实系统相册写入
- `GET /api/reference-templates` 后端已完成，Camera 页面暂未调用（参考图直接使用 Pose 的 `sampleImageUrl`）

### 4.3 前端集成缺口

- Profile 页面未调用 `GET /api/users/me`（当前为纯静态 UI）
- 无收藏页面，`GET /api/favorites` 后端已就绪但前端完全未接入
- 登录页面三种登录方式均为空函数，无 OAuth 集成
- 会员页面"开通"按钮无回调，无支付集成

### 4.4 后端补齐

- `POST /api/uploads/sign` 仍为占位实现（返回示例 URL）
- 用户认证机制缺失（`/api/users/me` 直接返回第一个用户，无 token 校验）
- 收藏增删接口（POST/DELETE `/api/favorites`）尚未实现

## 5. 下一步建议

建议按以下顺序推进：

1. **真机验证 ML Kit**：在 Android/iOS 真机上跑通骨架检测，验证坐标对齐与前置摄像头镜像处理
2. **相似度算法改进**：引入尺度归一化（按躯干长度对齐），提升不同身高/距离用户的匹配精度
3. **AlbumStore 持久化**：用 `shared_preferences` 存储照片路径列表，解决重启丢失问题
4. **"保存到手机相册"**：接入 `gal` 插件写入系统相册
5. **Profile / 收藏前端集成**：调用 `users/me` 和 `favorites` 接口，补齐个人中心体验

## 6. 里程碑规划

### M1：文档与方案完成

- 完成 PRD
- 完成技术选型
- 完成项目结构说明

状态：**已完成**

### M2：前后端基础联调可运行

- 完成 Flutter 工程初始化
- 完成 NestJS + Prisma + PostgreSQL 基础搭建
- 完成数据库初始数据 seed
- 完成后端核心查询接口联调
- 完成移动端 Pose Library 对真实 API 的接入
- 完成姿势选择回传到 Camera 页面

状态：**已完成**

### M3：拍摄主链路可演示

- 完成 Camera 页面拍摄与本地保存（✅ 已完成）
- 完成 Album 页面展示真实拍摄结果（✅ 已完成，内存存储）
- 完成参考图叠层、网格线、姿势提示（✅ 已完成）
- 完成后端 reference-templates 真实查询（✅ 已完成，前端未接入）
- 待补：AlbumStore 持久化 / 保存到系统相册（非阻塞）

状态：**基本完成**（核心链路已通，持久化和系统相册保存为后续优化项）

### M4：姿态识别闭环

- 接入 ML Kit Pose Detection（✅ 已完成）
- 输出人体关键点并在 overlay 绘制（✅ 已完成）
- 实现姿势相似度计算（✅ 已完成，基础版）
- 实现相似度反馈 UI（✅ 已完成：分数徽章 + 进度条）
- 实现自动抓拍（✅ 已完成：85%/15帧阈值）
- 待补：真机验证 + 相似度算法改进（尺度归一化）

状态：**基本完成**（核心链路已通，算法精度待真机调优）

## 7. 风险与注意事项

### 7.1 技术风险

- 实时姿态识别在低端设备上的性能表现仍有不确定性
- 相机预览、overlay 绘制与关键点检测并行时需要控制帧率与资源占用
- 自动抓拍阈值需要通过真实测试不断校准
- Android 模拟器与真机访问本地 API 的地址已适配（`10.0.2.2:3000`），但真机需确保在同一局域网

### 7.2 产品风险

- 姿势模板质量会直接影响用户感知价值
- 如果姿势对齐精度不足，会影响 MVP 的核心体验
- 参考图与用户上传图片可能涉及版权与使用边界

### 7.3 工程风险

- `AlbumStore` 内存存储在测试阶段足够，正式演示前需持久化
- 无认证机制，当前所有 API 均为开放接口，上线前需补充
- 若接口字段频繁变动，移动端页面与模型会产生额外返工

## 8. 更新规则

每次进入新阶段时，建议同步更新以下内容：

- 当前阶段
- 已完成事项
- 下一步计划
- 里程碑状态
- 新增风险或关键决策

## 9. 当前结论

Pose鸭 已完成 M3 + M4 核心链路：Camera 页面支持实时骨架检测、姿势相似度评分（0–100%）、分数可视化反馈，以及分数 ≥ 85% 持续约 1 秒后自动拍摄。选姿势→对齐→骨架匹配→自动抓拍→查看相册的完整 MVP 流程已代码完备。下一步应以真机验证为优先，重点确认坐标对齐正确性，并根据实测反馈调优相似度阈值与算法。
