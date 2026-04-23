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

当前仓库已进入 MVP 联调阶段，前后端基础骨架、数据库初始数据和第一条移动端姿势库联调链路已经打通。

### 已完成

- `apps/api` 已完成 NestJS + PostgreSQL + Prisma 基础搭建
- PostgreSQL 容器、Prisma migration、应用启动和健康检查已验证通过
- 已补充默认 seed 数据，可用于本地联调
- `categories / poses / users / favorites` 已接入真实 Prisma 查询
- `apps/mobile` 已完成姿势库页面对真实 API 的接入
- 移动端已支持从 Pose Library 选择姿势并回传到 Camera 页面展示

### 当前建议

1. 继续打通 Camera 主链路，把“选姿势 -> 对齐拍摄 -> 保存到相册”串起来
2. 补充 `referenceTemplates` 与 `uploads` 的真实接口
3. 开始接入 `users/me`、`favorites` 到移动端个人页和收藏链路
4. 为后续 ML Kit 姿态识别预留 overlay、关键点和匹配结果的数据结构
