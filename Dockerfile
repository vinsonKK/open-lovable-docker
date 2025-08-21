# 使用官方Node.js镜像作为基础镜像
FROM node:20-alpine AS base

# 设置工作目录
WORKDIR /app

# 复制package文件
COPY package*.json pnpm-lock.yaml* ./

# 安装pnpm
RUN npm install -g pnpm

# ============================================
# 依赖安装阶段
FROM base AS deps
RUN apk add --no-cache libc6-compat

# 安装依赖（生产环境和开发环境）
RUN pnpm install --no-frozen-lockfile

# ============================================
# 构建阶段
FROM base AS builder
WORKDIR /app

# 从deps阶段复制node_modules
COPY --from=deps /app/node_modules ./node_modules

# 复制项目文件（除了node_modules和.next等已忽略的目录）
COPY . .

# 设置环境变量以禁用遥测
ENV NEXT_TELEMETRY_DISABLED 1

# 构建应用
RUN pnpm build

# ============================================
# 生产运行时阶段
FROM base AS runner
WORKDIR /app

# 设置生产环境
ENV NODE_ENV production
ENV NEXT_TELEMETRY_DISABLED 1

# 创建非root用户
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# 复制构建产物
COPY --from=builder /app/public ./public

# 复制Next.js构建输出（根据实际输出调整）
COPY --from=builder --chown=nextjs:nodejs /app/.next ./.next

# 复制package.json和node_modules用于运行时
COPY --from=builder /app/package.json ./package.json
COPY --from=builder --chown=nextjs:nodejs /app/node_modules ./node_modules

# 切换到非root用户
USER nextjs

# 暴露端口
EXPOSE 3000

# 设置环境变量
ENV PORT 3000
ENV HOSTNAME "0.0.0.0"

# 启动应用
CMD ["npm", "start"]
