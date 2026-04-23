# Pose鸭 UI 实施计划

## 1. 文档目标

本文档基于当前已提供的 UI 截图，拆解 MVP 阶段的页面范围、组件范围、优先级和开发顺序，作为移动端页面开发的直接执行清单。

## 2. UI 资产清单

当前已确认的截图资源位于 `docs/ui-screenshots/`：

- `camera-page.png`
- `camera-actions.png`
- `pose-library.png`
- `album-page.png`
- `profile-page.png`

## 3. 页面范围

### 3.1 Camera Page

页面目标：

- 作为 App 首页与核心拍摄入口
- 同时承载手机相机基础能力与姿势引导能力

当前页面元素：

- 顶部品牌区与菜单入口
- 预览区域
- 姿势叠层引导
- 网格辅助线
- 右侧操作栏
- 焦段切换区
- 底部主操作区

必须支持的基础相机能力：

- 前后摄切换
- 闪光灯模式切换
- 实况开关
- 倒计时切换，至少包含 `3s / 5s / 10s`
- 网格开关
- 快门拍摄
- 相册入口

必须支持的姿势引导能力：

- 姿势轮廓显示
- 轮廓拖拽
- 轮廓缩放
- 轮廓镜像
- 透明度调节
- 相似度反馈
- 自动抓拍预留

### 3.2 Pose Library Page

页面目标：

- 提供姿势模板浏览、分类筛选和模板选择入口

当前页面元素：

- 顶部返回
- 页面标题
- 顶部 tab 维度切换
- 左侧分类导航
- 右侧姿势卡片列表
- 模板标签，如基础、高级

必须支持的交互：

- 顶部维度切换
- 左侧分类切换
- 姿势卡片点击
- 姿势卡片状态展示

### 3.3 Album Page

页面目标：

- 提供已拍摄图片浏览、选择、删除和保存能力

当前页面元素：

- 顶部返回
- 页面标题
- 选择/取消按钮
- 图片宫格列表
- 选中态
- 底部操作栏

必须支持的交互：

- 多选切换
- 选中图片高亮
- 删除
- 保存到手机相册

### 3.4 Profile Page

页面目标：

- 提供登录、会员入口和设置项聚合页面

当前页面元素：

- 顶部返回
- 登录卡片
- 会员横幅
- 设置列表
- 版本信息

必须支持的交互：

- 登录入口点击
- 会员入口点击
- 设置项跳转

## 4. 组件拆解

### 4.1 相机页组件

- `CameraPreviewShell`
- `CameraTopBar`
- `CameraActionRail`
- `CameraOverlayCanvas`
- `CameraGridOverlay`
- `CameraZoomSelector`
- `CameraBottomBar`
- `ShutterButton`
- `AlbumShortcutButton`
- `PoseLibraryShortcutButton`

### 4.2 姿势库组件

- `PoseLibraryTopTabs`
- `PoseLibrarySideMenu`
- `PoseCardGrid`
- `PoseCard`
- `PoseBadge`

### 4.3 相册组件

- `AlbumGrid`
- `AlbumTile`
- `AlbumSelectionToolbar`

### 4.4 我的页面组件

- `ProfileHeaderCard`
- `MembershipBanner`
- `SettingsList`
- `SettingsListItem`

## 5. 开发优先级

### P0

- Camera Page 结构搭建
- Pose Library Page 结构搭建
- 全局主题与颜色变量
- 页面路由打通

### P1

- Camera Page 基础交互态
- Pose Library 分类切换交互
- Album Page 选择态
- Profile Page 列表结构

### P2

- 相机页姿势叠层交互
- 相机页拍摄态与反馈态
- 相册页底部操作联动
- 页面空状态与加载态

## 6. 推荐开发顺序

1. 完成全局主题与基础路由
2. 完成 Camera Page 静态页面
3. 完成 Pose Library Page 静态页面
4. 完成 Album Page 静态页面
5. 完成 Profile Page 静态页面
6. 为 Camera Page 接入基础交互状态
7. 为 Pose Library 接入本地假数据
8. 接入真实相机能力
9. 接入姿势叠层与识别能力

## 7. 文档同步规则

在 UI 开发过程中，需同步维护以下文档：

- 页面范围变化：更新 `docs/requirements/PRD.md`
- 技术实现变化：更新 `docs/development/TECHNICAL_DESIGN.md`
- 实施拆解变化：更新 `docs/development/UI_IMPLEMENTATION_PLAN.md`
- 阶段进度变化：更新 `docs/progress/PROGRESS_TRACKER.md`

## 8. 当前结论

基于现有截图，Pose鸭 已具备开展移动端 MVP 页面开发的输入条件。

首批页面应围绕 `Camera / Pose Library / Album / Profile` 四个页面启动，其中 `Camera Page` 为最高优先级。
