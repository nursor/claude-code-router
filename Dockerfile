# 多阶段构建：构建阶段
FROM node:20-alpine AS builder

WORKDIR /app

# 安装 pnpm
RUN npm install -g pnpm

# 复制 package 文件
COPY package.json pnpm-lock.yaml* ./

# 安装所有依赖（包括 devDependencies，用于构建）
RUN pnpm install --frozen-lockfile

# 复制源代码
COPY . .

# 构建项目
RUN npm run build

# 运行阶段
FROM node:20-alpine

WORKDIR /app

# 复制 package 文件
COPY package.json pnpm-lock.yaml* ./

# 只安装生产依赖
RUN npm install -g pnpm && pnpm install --frozen-lockfile --prod

# 从构建阶段复制构建产物
COPY --from=builder /app/dist ./dist

# 创建全局命令链接，使 ccr 命令可用
RUN npm link

# 暴露端口
EXPOSE 3456

# 启动命令
CMD ["ccr", "start"]
