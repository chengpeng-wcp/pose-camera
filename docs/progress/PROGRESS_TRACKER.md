# Pose鸭项目进度跟踪

## 1. 文档目标

本文档用于记录 Pose鸭 项目的阶段目标、当前状态、已完成事项、下一步计划和关键风险，作为项目推进过程中的统一跟踪入口。

## 2. 项目状态总览

- 项目名称：Pose鸭
- 当前日期：2026-04-24
- 当前阶段：M3 基本完成，准备进入 M4（ML Kit 姿态识别）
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

## 4. 当前待完成

### 4.1 已知局限（非阻塞，可按需推进）

- `AlbumStore` 为纯内存存储，应用重启后照片列表丢失（文件仍在磁盘，但不自动恢复）
- Album 页面"保存到手机相册"按钮仅弹 Toast，无真实系统相册写入（需 `gal` 或 `image_gallery_saver` 插件）
- `GET /api/reference-templates` 后端已完成，但 Camera 页面尚未调用（当前参考图直接使用 Pose 的 `sampleImageUrl`）

### 4.2 前端集成缺口

- Profile 页面未调用 `GET /api/users/me`（当前为纯静态 UI）
- 无收藏页面，`GET /api/favorites` 后端已就绪但前端完全未接入
- 登录页面（`LoginPage`）三种登录方式均为空函数，无 OAuth 集成
- 会员页面（`MembershipPage`）"开通"按钮无回调，无支付集成

### 4.3 姿态识别准备（M4 前置）

- 姿势关键点数据格式已在 Prisma schema 和 seed 中定义（`PoseKeypoint` 表，JSON 格式）
- 需明确关键点坐标系与 ML Kit 输出的对齐方式
- 需定义姿势相似度计算规则（关键点距离 / 角度）
- 需定义自动抓拍阈值、稳定帧数与倒计时策略
- 需在 Camera overlay 层规划关键点绘制与反馈 UI

### 4.4 后端补齐

- `POST /api/uploads/sign` 需接入真实云存储（S3 / OSS），或确认 MVP 阶段仅用本地存储
- 用户认证机制缺失（`/api/users/me` 直接返回第一个用户，无 token/session 校验）
- 收藏的增删接口（POST/DELETE `/api/favorites`）尚未实现

## 5. 下一步建议

建议按以下顺序推进：

1. **接入 ML Kit**（M4 核心）：在 Camera 页面引入 `google_mlkit_pose_detection`，输出人体关键点并在 overlay 绘制
2. **定义姿势匹配规则**：根据 seed 中已有的 keypoints JSON 格式实现相似度计算
3. **AlbumStore 持久化**：用 `shared_preferences` 或 SQLite 存储照片路径，解决重启丢失问题
4. **"保存到手机相册"真实实现**：接入 `gal` 插件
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

- 接入 ML Kit Pose Detection
- 输出人体关键点并在 overlay 绘制
- 实现姿势相似度计算
- 实现相似度反馈 UI
- 实现自动抓拍（阈值 + 倒计时）

状态：**未开始**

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

Pose鸭 已完成 M3 拍摄主链路核心部分：Camera 页面可正常拍摄并将照片保存到应用目录，Album 页面可展示真实拍摄结果，选姿势→对齐→拍摄→查看相册的完整闭环已经跑通。后端所有核心查询接口（categories、poses、users、favorites、reference-templates）均已接入真实数据库，keypoints 数据结构也已在 seed 中定义。下一步应直接进入 M4，在 Camera overlay 层接入 ML Kit Pose Detection，输出关键点并实现姿势匹配反馈。
