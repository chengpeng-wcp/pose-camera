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
