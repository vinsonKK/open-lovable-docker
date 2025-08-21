# Docker 部署指南

本文档提供了 Open Lovable 项目的 Docker 部署说明。

## 📋 前提条件

- Docker Engine 20.10+ 
- Docker Compose v2.0+
- 至少 2GB 可用内存
- 至少 4GB 可用磁盘空间

## 🚀 快速开始

### 1. 克隆项目

```bash
git clone https://github.com/mendableai/open-lovable.git
cd open-lovable
```

### 2. 配置环境变量

```bash
# 复制环境变量模板
cp env.template .env.local

# 编辑环境变量文件，填入你的API密钥
nano .env.local  # 或使用你喜欢的编辑器
```

### 3. 构建并启动

```bash
# 使用 Docker Compose 构建并启动
docker-compose up -d

# 或者分步执行
docker-compose build
docker-compose up -d
```

### 4. 访问应用

打开浏览器访问：http://localhost:3000

## 🔧 配置说明

### 必需的环境变量

| 变量名 | 说明 | 获取地址 |
|--------|------|----------|
| `E2B_API_KEY` | E2B沙箱环境API密钥 | https://e2b.dev |
| `FIRECRAWL_API_KEY` | 网页抓取服务API密钥 | https://firecrawl.dev |

### AI提供商配置（至少选择一个）

| 变量名 | 说明 | 获取地址 |
|--------|------|----------|
| `ANTHROPIC_API_KEY` | Claude模型API密钥 | https://console.anthropic.com |
| `OPENAI_API_KEY` | GPT模型API密钥 | https://platform.openai.com |
| `GEMINI_API_KEY` | Gemini模型API密钥 | https://aistudio.google.com/app/apikey |
| `GROQ_API_KEY` | Groq快速推理API密钥 | https://console.groq.com |

## 🐳 Docker 命令参考

### 基本操作

```bash
# 启动服务
docker-compose up -d

# 停止服务
docker-compose down

# 重启服务
docker-compose restart

# 查看日志
docker-compose logs -f

# 查看服务状态
docker-compose ps
```

### 构建相关

```bash
# 重新构建镜像
docker-compose build --no-cache

# 拉取最新镜像（如果使用预构建镜像）
docker-compose pull

# 清理构建缓存
docker system prune -f
```

### 调试命令

```bash
# 进入容器
docker-compose exec app sh

# 查看容器资源使用
docker stats open-lovable

# 查看详细日志
docker-compose logs --tail=100 app
```

## 🔍 故障排除

### 常见问题

1. **端口冲突**
   ```bash
   # 修改 docker-compose.yml 中的端口映射
   ports:
     - "3001:3000"  # 改为其他端口
   ```

2. **内存不足**
   ```bash
   # 添加内存限制到 docker-compose.yml
   deploy:
     resources:
       limits:
         memory: 2G
   ```

3. **构建失败**
   ```bash
   # 清理Docker缓存后重试
   docker system prune -a -f
   docker-compose build --no-cache
   ```

4. **pnpm lockfile 不匹配错误**
   ```
   错误信息: Cannot install with "frozen-lockfile" because pnpm-lock.yaml is not up to date
   ```
   
   解决方案：
   ```bash
   # 方案1: 在本地更新lockfile
   pnpm install
   git add pnpm-lock.yaml
   git commit -m "Update pnpm lockfile"
   
   # 方案2: 已在Dockerfile中配置为使用--no-frozen-lockfile
   docker-compose build --no-cache
   ```

### 健康检查

应用包含内置健康检查端点：

```bash
# 检查应用健康状态
curl http://localhost:3000/api/health

# 预期响应
{
  "status": "OK",
  "timestamp": "2024-01-01T00:00:00.000Z",
  "uptime": 123.45,
  "version": "0.1.0"
}
```

## 🔒 安全建议

1. **环境变量安全**
   - 不要将 `.env.local` 文件提交到版本控制
   - 使用强密码和安全的API密钥
   - 定期轮换API密钥

2. **网络安全**
   - 在生产环境中使用反向代理（如Nginx）
   - 配置防火墙规则
   - 使用HTTPS

3. **容器安全**
   - 定期更新基础镜像
   - 扫描镜像漏洞
   - 使用非root用户运行（已配置）

## 📊 监控和日志

### 日志管理

```bash
# 查看实时日志
docker-compose logs -f app

# 限制日志行数
docker-compose logs --tail=50 app

# 按时间过滤日志
docker-compose logs --since=1h app
```

### 性能监控

```bash
# 监控容器资源使用
docker stats open-lovable

# 查看容器详细信息
docker inspect open-lovable
```

## 🚢 生产部署

### 推荐的生产配置

1. **使用环境特定的compose文件**
   ```bash
   # 创建 docker-compose.prod.yml
   docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
   ```

2. **配置反向代理**
   ```nginx
   # Nginx 配置示例
   server {
       listen 80;
       server_name your-domain.com;
       location / {
           proxy_pass http://localhost:3000;
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
       }
   }
   ```

3. **设置自动重启**
   ```bash
   # 系统服务配置
   sudo systemctl enable docker
   ```

## 📞 支持

如果遇到问题：

1. 查看日志：`docker-compose logs app`
2. 检查健康状态：`curl http://localhost:3000/api/health`
3. 参考项目README：https://github.com/mendableai/open-lovable
4. 提交Issue：https://github.com/mendableai/open-lovable/issues

## 📝 更新说明

要更新到最新版本：

```bash
# 拉取最新代码
git pull origin main

# 重新构建并启动
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```
