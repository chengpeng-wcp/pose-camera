# Pose鸭服务端

当前目录为 Pose鸭 的 NestJS + Prisma 服务端工程骨架。

## 模块范围

- `users`
- `categories`
- `poses`
- `favorites`
- `uploads`

## 快速启动

```bash
# 1) 启动本地数据库（项目根目录执行）
docker compose up -d

# 2) 初始化服务端
# 注意：如果你本机也装了 PostgreSQL，请把 .env 的端口改成 55432（compose 默认映射）
npm install
npm run prisma:generate
npm run prisma:migrate

# 3) 启动开发服务
npm run start:dev
```
