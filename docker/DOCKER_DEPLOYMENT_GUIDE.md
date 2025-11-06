# Vue3 + Spring Boot 项目 Docker 容器化部署指南

## 文档概述

本文档详细介绍了 Vue3 + Spring Boot 项目的 Docker 容器化方案，包括多服务组件的容器配置、本地开发部署流程、Harbor 私有仓库镜像管理等内容。通过本文档提供的配置和脚本，可以快速实现项目的容器化部署和管理。

## 项目结构

容器化相关文件位于 `docker/` 目录下：

```
docker/
├── Dockerfile-backend      # Spring Boot 后端服务 Dockerfile
├── Dockerfile-frontend     # Vue 前端服务 Dockerfile
├── nginx.conf              # Nginx 配置文件
├── docker-compose.yml      # 本地开发环境 Docker Compose 配置
├── docker-compose-harbor.yml  # Harbor 镜像部署 Docker Compose 配置
└── build_and_push.sh       # 构建并推送镜像到 Harbor 的脚本
```

## 1. Docker 镜像构建说明

### 1.1 后端服务镜像 (Dockerfile-backend)

**基础架构**：采用多阶段构建 (Multi-stage Build) 模式

**构建流程**：
1. **构建阶段**：使用 Maven 构建镜像编译 Spring Boot 应用
   - 基础镜像：`maven:3.8.6-openjdk-11`
   - 工作目录：`/app`
   - 构建步骤：复制 pom.xml → 下载依赖 → 复制源代码 → 打包应用

2. **运行阶段**：使用轻量级 JRE 镜像运行应用
   - 基础镜像：`openjdk:11-jre-slim`
   - 工作目录：`/app`
   - 环境变量：`JAVA_OPTS="-Xms256m -Xmx512m"`（优化内存使用）
   - 暴露端口：`8081`

**关键特性**：
- 利用 Docker 缓存层优化构建速度
- 减小最终镜像体积（仅包含运行时环境）
- 优化 JVM 参数以适应容器环境

### 1.2 前端服务镜像 (Dockerfile-frontend)

**基础架构**：同样采用多阶段构建模式

**构建流程**：
1. **构建阶段**：使用 Node.js 构建 Vue 应用
   - 基础镜像：`node:16-alpine`（轻量级 Node.js 镜像）
   - 工作目录：`/app`
   - 构建步骤：复制 package.json → 安装依赖 → 复制源代码 → 构建应用

2. **运行阶段**：使用 Nginx 提供静态资源服务
   - 基础镜像：`nginx:alpine`
   - 静态文件目录：`/usr/share/nginx/html`
   - Nginx 配置：使用自定义 `nginx.conf`
   - 暴露端口：`80`

**关键特性**：
- 使用 Alpine 基础镜像减小体积
- 通过 Nginx 优化静态资源访问性能
- 配置 API 代理转发解决跨域问题

## 2. 本地开发环境部署

### 2.1 服务组件说明

`docker-compose.yml` 配置了四个核心服务组件：

| 服务名称 | 容器名称 | 镜像类型 | 端口映射 | 主要功能 |
|---------|---------|---------|---------|--------|
| mysql   | mysql_db | 外部镜像 | 3306:3306 | 关系型数据库 |
| redis   | redis_cache | 外部镜像 | 6379:6379 | 缓存服务 |
| backend | springboot_backend | 本地构建 | 8081:8081 | Spring Boot 后端服务 |
| frontend | vue_frontend | 本地构建 | 8080:80 | Vue 前端服务 |

### 2.2 数据持久化

配置了两个持久化数据卷：
- `mysql_data`：存储 MySQL 数据库数据
- `redis_data`：存储 Redis 缓存数据

### 2.3 网络配置

创建了自定义桥接网络 `app-network`，所有服务都连接到此网络，确保服务间可以通过服务名相互访问。

### 2.4 本地部署步骤

1. **进入 docker 目录**
   ```bash
   cd docker
   ```

2. **启动所有服务**
   ```bash
   docker-compose up -d
   ```
   此命令将：
   - 构建前后端镜像
   - 拉取 MySQL 和 Redis 镜像
   - 创建并启动所有容器
   - 配置网络和数据卷

3. **查看服务状态**
   ```bash
   docker-compose ps
   ```

4. **查看服务日志**
   ```bash
   # 查看所有服务日志
   docker-compose logs
   
   # 查看特定服务日志（如后端）
   docker-compose logs backend
   ```

5. **停止服务**
   ```bash
   docker-compose down
   ```
   
6. **停止服务并删除数据卷**
   ```bash
   docker-compose down -v
   ```

## 3. Harbor 私有仓库镜像管理

### 3.1 构建和推送脚本说明

`build_and_push.sh` 脚本实现了以下功能：

1. **配置定义**：设置 Harbor 仓库地址、项目名和镜像版本
2. **镜像构建**：分别构建前后端 Docker 镜像
3. **仓库登录**：使用 `docker login` 登录 Harbor 仓库
4. **镜像推送**：将构建好的镜像推送到 Harbor 仓库
5. **错误处理**：每个步骤都包含错误检查和提示

### 3.2 Harbor 配置与使用

#### 配置修改

在使用前，需要修改脚本中的以下参数：

```bash
# Harbor仓库配置
HARBOR_URL="core.harbor.domain:31819"  # 替换为实际的Harbor仓库地址
HARBOR_PROJECT="myproject"      # 替换为实际的Harbor项目名
IMAGE_VERSION="1.0.0"           # 可根据需要修改版本号
```

#### 使用步骤

1. **为脚本添加执行权限**
   ```bash
   chmod +x build_and_push.sh
   ```

2. **运行构建和推送脚本**
   ```bash
   ./build_and_push.sh
   ```

3. **输入 Harbor 凭据**
   脚本执行过程中会提示输入 Harbor 的用户名和密码

4. **验证镜像推送结果**
   脚本执行完成后会显示推送结果和镜像信息

### 3.3 从 Harbor 部署应用

`docker-compose-harbor.yml` 提供了从 Harbor 仓库拉取镜像并部署的配置：

#### 配置修改

使用前需要修改镜像地址：

```yaml
# Spring Boot后端服务（从Harbor拉取）
backend:
  # 替换为实际的Harbor镜像地址
  image: core.harbor.domain:31819/myproject/vue3-springboot-backend:1.0.0

# Vue前端服务（从Harbor拉取）
frontend:
  # 替换为实际的Harbor镜像地址
  image: core.harbor.domain:31819/myproject/vue3-springboot-frontend:1.0.0
```

#### 部署步骤

1. **登录 Harbor 仓库**
   ```bash
   docker login harbor.example.com
   ```

2. **从 Harbor 部署应用**
   ```bash
   docker-compose -f docker-compose-harbor.yml up -d
   ```

## 4. 环境变量配置

### 4.1 后端服务环境变量

| 环境变量 | 描述 | 默认值 | 容器内使用位置 |
|---------|------|-------|-------------|
| SPRING_DATASOURCE_URL | MySQL 数据库连接 URL | jdbc:mysql://mysql:3306/vue3_spring_boot_db | application.yml |
| SPRING_DATASOURCE_USERNAME | 数据库用户名 | vue3_user | application.yml |
| SPRING_DATASOURCE_PASSWORD | 数据库密码 | 123456 | application.yml |
| SPRING_REDIS_HOST | Redis 主机地址 | redis | application.yml |
| SPRING_REDIS_PORT | Redis 端口 | 6379 | application.yml |
| JAVA_OPTS | JVM 启动参数 | -Xms256m -Xmx512m | Dockerfile-backend |

### 4.2 MySQL 环境变量

| 环境变量 | 描述 | 默认值 |
|---------|------|-------|
| MYSQL_ROOT_PASSWORD | MySQL root 用户密码 | root_password |
| MYSQL_DATABASE | 自动创建的数据库名 | vue3_spring_boot_db |
| MYSQL_USER | 创建的普通用户 | vue3_user |
| MYSQL_PASSWORD | 普通用户密码 | 123456 |

## 5. 网络配置与访问

### 5.1 服务间通信

在 Docker 网络中，各服务可通过以下方式通信：

- **MySQL**：`mysql:3306`
- **Redis**：`redis:6379`
- **后端服务**：`backend:8081`
- **前端服务**：`frontend:80`

### 5.2 外部访问地址

服务启动后，可通过以下地址访问：

- **前端应用**：`http://localhost:8080`
- **后端 API**：`http://localhost:8081/api`
- **用户列表 API**：`http://localhost:8081/api/users`
- **MySQL 数据库**：`localhost:3306`
- **Redis 缓存**：`localhost:6379`

## 6. Nginx 配置说明

`nginx.conf` 配置了以下关键功能：

1. **静态资源服务**：提供 Vue 应用的静态文件
2. **前端路由处理**：通过 `try_files` 配置支持 Vue Router 的 history 模式
3. **API 代理转发**：将 `/api` 请求转发到后端服务
4. **请求头设置**：配置必要的代理请求头

核心配置片段：

```nginx
# 处理前端路由
location / {
    try_files $uri $uri/ /index.html;
}

# API代理配置
location /api {
    proxy_pass http://backend:8081/api;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

## 7. 常见问题与排查

### 7.1 构建问题

**问题**：Maven 构建速度慢
**解决**：配置 Maven 镜像源，可在 Dockerfile-backend 中添加：
```dockerfile
# 在复制pom.xml后添加
RUN mkdir -p /root/.m2 && \n    echo '<settings><mirrors><mirror><id>aliyun</id><name>aliyun</name><url>https://maven.aliyun.com/repository/public</url><mirrorOf>central</mirrorOf></mirror></mirrors></settings>' > /root/.m2/settings.xml
```

**问题**：Node.js 依赖安装慢
**解决**：配置 npm 镜像，可在 Dockerfile-frontend 中添加：
```dockerfile
# 在复制package.json后添加
RUN npm config set registry https://registry.npmmirror.com
```

### 7.2 连接问题

**问题**：后端无法连接 MySQL 或 Redis
**解决**：
- 检查服务名是否正确（docker-compose 中定义的服务名）
- 检查网络连接是否正常：`docker-compose exec backend ping mysql`
- 检查环境变量配置是否正确

**问题**：前端无法访问后端 API
**解决**：
- 检查 Nginx 代理配置是否正确
- 查看前端容器日志：`docker-compose logs frontend`
- 检查后端服务是否正常运行

### 7.3 权限问题

**问题**：脚本执行权限不足
**解决**：添加执行权限：`chmod +x *.sh`

**问题**：Harbor 登录失败
**解决**：
- 确认 Harbor 服务地址正确
- 验证用户名和密码
- 检查网络连接和 Harbor 服务状态

## 8. 性能优化建议

1. **镜像优化**
   - 使用多阶段构建减小镜像体积
   - 合理利用 Docker 缓存层
   - 考虑使用 distroless 镜像进一步减小体积

2. **容器资源限制**
   - 在生产环境中建议添加资源限制：
   ```yaml
   services:
     backend:
       deploy:
         resources:
           limits:
             cpus: '1'
             memory: 1G
           reservations:
             cpus: '0.5'
             memory: 512M
   ```

3. **日志管理**
   - 配置集中式日志管理系统
   - 定期清理容器日志

4. **监控与告警**
   - 集成 Prometheus 和 Grafana 监控容器性能
   - 设置适当的告警规则

## 9. 生产环境部署注意事项

1. **安全性**
   - 不要在 Dockerfile 或环境变量中硬编码敏感信息
   - 使用 Docker Secrets 或环境变量文件管理敏感配置
   - 定期更新基础镜像和依赖包

2. **高可用性**
   - 考虑使用 Docker Swarm 或 Kubernetes 进行编排
   - 实现数据库主从复制
   - 配置负载均衡和自动扩缩容

3. **备份策略**
   - 定期备份数据库数据卷
   - 实现配置文件版本控制
   - 建立灾难恢复计划

4. **CI/CD 集成**
   - 将镜像构建和推送集成到 CI/CD 流程
   - 实现自动化测试和部署
   - 使用镜像标签管理版本

---

本文档提供了 Vue3 + Spring Boot 项目容器化的完整解决方案，适用于开发、测试和生产环境。通过遵循文档中的配置和步骤，可以实现项目的快速容器化部署和管理。