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

M3 拍摄主链路基本完成，准备进入 M4（ML Kit 姿态识别接入）。

### 已完成

- `apps/api`：NestJS + PostgreSQL + Prisma 全部核心接口均为真实数据库查询（categories / poses / users / favorites / reference-templates）；keypoints 数据结构已在 seed 中定义
- `apps/mobile`：Camera 页面已完整实现拍摄与本地保存；Album 页面展示真实拍摄结果；Pose Library 接入真实 API；选姿势 → 对齐 → 拍摄 → 查看相册主链路已闭环

### 当前建议

1. 接入 ML Kit Pose Detection，在 Camera overlay 层输出人体关键点
2. 基于已有 keypoints JSON 格式实现姿势相似度计算与反馈 UI
3. AlbumStore 持久化（解决重启后照片列表丢失）
4. 完善 Profile / 收藏前端集成（`users/me`、`favorites` 接口已就绪）
