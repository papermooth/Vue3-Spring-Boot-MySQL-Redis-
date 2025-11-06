# Vue3-Spring-Boot项目Docker镜像构建与Harbor部署指南

## 1. 项目概述

本文档详细介绍Vue3+Spring Boot+MySQL+Redis全栈项目的Docker镜像构建流程以及如何将构建好的镜像推送到Harbor私有仓库，并使用Harbor镜像进行服务部署。

## 2. 项目结构

项目采用典型的前后端分离架构，主要包含以下组件：

```
/root/Vue3-Spring-Boot-MySQL-Redis-
├── docker/                    # Docker相关配置文件
│   ├── Dockerfile-backend     # 后端服务Dockerfile
│   ├── Dockerfile-frontend    # 前端服务Dockerfile
│   ├── build_and_push.sh      # 构建并推送镜像脚本
│   ├── docker-compose.yml     # 本地开发环境docker-compose配置
│   ├── docker-compose-harbor.yml # Harbor部署环境docker-compose配置
│   └── nginx.conf             # Nginx配置文件
├── frontend/                  # Vue3前端项目
├── src/                       # Spring Boot后端源代码
├── pom.xml                    # Maven项目配置
└── target/                    # 编译输出目录
```

## 3. Docker镜像构建

### 3.1 后端镜像构建说明

后端镜像使用多阶段构建，位于 <mcfile name="Dockerfile-backend" path="/root/Vue3-Spring-Boot-MySQL-Redis-/docker/Dockerfile-backend"></mcfile>：

```dockerfile
# 第一阶段：构建Spring Boot应用
FROM maven:3.8.6-openjdk-11 AS builder
WORKDIR /app

# 复制Maven配置文件
COPY pom.xml .

# 下载依赖（这一步可以利用Docker缓存，只有pom.xml改变时才会重新下载）
RUN mvn dependency:go-offline -B

# 复制源代码
COPY src/ ./src/

# 构建应用
RUN mvn clean package -DskipTests

# 第二阶段：运行应用
FROM adoptopenjdk:11-jre-hotspot
WORKDIR /app

# 从构建阶段复制JAR文件
COPY --from=builder /app/target/*.jar app.jar

# 设置环境变量
ENV JAVA_OPTS="-Xms256m -Xmx512m"

# 暴露应用端口
EXPOSE 8081

# 启动应用
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]
```

**构建特点：**
- **多阶段构建**：分离构建环境和运行环境，减小最终镜像体积
- **依赖缓存优化**：先复制pom.xml下载依赖，利用Docker缓存提高构建速度
- **运行时优化**：使用JRE而非JDK，设置合理的JVM参数
- **版本锁定**：使用特定版本的Maven和JDK，确保构建一致性

### 3.2 前端镜像构建说明

前端镜像同样采用多阶段构建，位于 <mcfile name="Dockerfile-frontend" path="/root/Vue3-Spring-Boot-MySQL-Redis-/docker/Dockerfile-frontend"></mcfile>：

```dockerfile
# 第一阶段：构建Vue应用
FROM node:16-alpine AS builder
WORKDIR /app

# 复制package.json和package-lock.json
COPY frontend/package*.json ./

# 安装依赖
RUN npm install

# 复制源代码
COPY frontend/ ./

# 构建应用
RUN npm run build

# 第二阶段：使用Nginx提供静态资源
FROM nginx:alpine

# 复制构建产物到Nginx静态目录
COPY --from=builder /app/dist /usr/share/nginx/html

# 复制自定义Nginx配置（如果需要）
COPY ./docker/nginx.conf /etc/nginx/conf.d/default.conf

# 暴露端口
EXPOSE 80

# 启动Nginx
CMD ["nginx", "-g", "daemon off;"]
```

**构建特点：**
- **轻量级基础镜像**：使用Alpine版本镜像减小体积
- **依赖缓存优化**：先复制package文件安装依赖，利用Docker缓存
- **生产级Web服务器**：使用Nginx提供静态资源，性能优异
- **自定义配置**：复制自定义Nginx配置文件，支持特定需求

## 4. Harbor镜像仓库配置与推送

### 4.1 Harbor配置说明

构建和推送脚本位于 <mcfile name="build_and_push.sh" path="/root/Vue3-Spring-Boot-MySQL-Redis-/docker/build_and_push.sh"></mcfile>，主要配置项如下：

```bash
# Harbor仓库配置
HARBOR_URL="core.harbor.domain:31819"  # 替换为实际的Harbor仓库地址
HARBOR_PROJECT="myproject"      # 替换为实际的Harbor项目名
IMAGE_VERSION="1.0.0"

# 镜像名称
BACKEND_IMAGE="${HARBOR_URL}/${HARBOR_PROJECT}/vue3-springboot-backend:${IMAGE_VERSION}"
FRONTEND_IMAGE="${HARBOR_URL}/${HARBOR_PROJECT}/vue3-springboot-frontend:${IMAGE_VERSION}"
```

### 4.2 镜像构建与推送流程

**脚本执行步骤：**

1. **构建后端镜像**：使用Dockerfile-backend构建Spring Boot应用镜像
2. **构建前端镜像**：使用Dockerfile-frontend构建Vue应用镜像
3. **登录Harbor**：交互式登录Harbor仓库
4. **推送后端镜像**：将构建好的后端镜像推送到Harbor
5. **推送前端镜像**：将构建好的前端镜像推送到Harbor

**完整流程代码：**
```bash
#!/bin/bash

# Harbor仓库配置
HARBOR_URL="core.harbor.domain:31819"  # 替换为实际的Harbor仓库地址
HARBOR_PROJECT="myproject"      # 替换为实际的Harbor项目名
IMAGE_VERSION="1.0.0"

# 镜像名称
BACKEND_IMAGE="${HARBOR_URL}/${HARBOR_PROJECT}/vue3-springboot-backend:${IMAGE_VERSION}"
FRONTEND_IMAGE="${HARBOR_URL}/${HARBOR_PROJECT}/vue3-springboot-frontend:${IMAGE_VERSION}"

# 构建后端镜像
echo "开始构建后端镜像..."
docker build -t ${BACKEND_IMAGE} -f ../docker/Dockerfile-backend ..
if [ $? -ne 0 ]; then
    echo "后端镜像构建失败！"
    exit 1
fi

# 构建前端镜像
echo "开始构建前端镜像..."
docker build -t ${FRONTEND_IMAGE} -f ../docker/Dockerfile-frontend ..
if [ $? -ne 0 ]; then
    echo "前端镜像构建失败！"
    exit 1
fi

# 登录Harbor仓库
echo "正在登录Harbor仓库..."
docker login ${HARBOR_URL}
if [ $? -ne 0 ]; then
    echo "Harbor登录失败，请检查凭据！"
    exit 1
fi

# 推送后端镜像
echo "正在推送后端镜像到Harbor..."
docker push ${BACKEND_IMAGE}
if [ $? -ne 0 ]; then
    echo "后端镜像推送失败！"
    exit 1
fi

# 推送前端镜像
echo "正在推送前端镜像到Harbor..."
docker push ${FRONTEND_IMAGE}
if [ $? -ne 0 ]; then
    echo "前端镜像推送失败！"
    exit 1
fi

echo "===================================="
echo "🎉 镜像构建和推送完成！"
echo "后端镜像: ${BACKEND_IMAGE}"
echo "前端镜像: ${FRONTEND_IMAGE}"
echo "===================================="

echo "📋 使用说明："
echo "1. 修改docker-compose-harbor.yml中的镜像地址"
echo "2. 运行: docker-compose -f docker-compose-harbor.yml up -d"
```

## 5. 使用Harbor镜像部署服务

### 5.1 部署配置说明

使用Harbor镜像部署服务的配置文件位于 <mcfile name="docker-compose-harbor.yml" path="/root/Vue3-Spring-Boot-MySQL-Redis-/docker/docker-compose-harbor.yml"></mcfile>，主要包含以下服务：

- **MySQL 8.0**：数据库服务
- **Redis 6.2**：缓存服务
- **后端服务**：从Harbor拉取的Spring Boot应用
- **前端服务**：从Harbor拉取的Vue应用

### 5.2 关键配置项

**后端服务配置：**
```yaml
# Spring Boot后端服务（从Harbor拉取）
backend:
  # 替换为实际的Harbor镜像地址
  image: core.harbor.domain:31819/myproject/vue3-springboot-backend:1.0.0
  container_name: springboot_backend
  restart: always
  environment:
    SPRING_DATASOURCE_URL: jdbc:mysql://mysql:3306/vue3_spring_boot_db?useUnicode=true&characterEncoding=utf-8&useSSL=false&serverTimezone=UTC
    SPRING_DATASOURCE_USERNAME: vue3_user
    SPRING_DATASOURCE_PASSWORD: 123456
    SPRING_REDIS_HOST: redis
    SPRING_REDIS_PORT: 6379
  ports:
    - "8081:8081"
  depends_on:
    - mysql
    - redis
  networks:
    - app-network
```

**前端服务配置：**
```yaml
# Vue前端服务（从Harbor拉取）
frontend:
  # 替换为实际的Harbor镜像地址
  image: core.harbor.domain:31819/myproject/vue3-springboot-frontend:1.0.0
  container_name: vue_frontend
  restart: always
  ports:
    - "8080:80"
  depends_on:
    - backend
  networks:
    - app-network
```

## 6. 操作步骤

### 6.1 镜像构建与推送

1. **修改Harbor配置**

   编辑 <mcfile name="build_and_push.sh" path="/root/Vue3-Spring-Boot-MySQL-Redis-/docker/build_and_push.sh"></mcfile>，根据实际环境修改以下参数：
   
   ```bash
   HARBOR_URL="core.harbor.domain:31819"  # 替换为实际的Harbor仓库地址
   HARBOR_PROJECT="myproject"      # 替换为实际的Harbor项目名
   IMAGE_VERSION="1.0.0"          # 设置合适的版本号
   ```

2. **执行构建与推送脚本**

   ```bash
   cd /root/Vue3-Spring-Boot-MySQL-Redis-/docker
   chmod +x build_and_push.sh
   ./build_and_push.sh
   ```

3. **输入Harbor凭据**

   脚本执行过程中，会提示输入Harbor用户名和密码进行登录。

4. **验证推送结果**

   推送成功后，脚本会输出成功信息，显示已推送的镜像名称。

### 6.2 使用Harbor镜像部署服务

1. **修改部署配置文件**

   确保 <mcfile name="docker-compose-harbor.yml" path="/root/Vue3-Spring-Boot-MySQL-Redis-/docker/docker-compose-harbor.yml"></mcfile> 中的镜像地址与推送的镜像地址一致：
   
   ```yaml
   image: core.harbor.domain:31819/myproject/vue3-springboot-backend:1.0.0
   ```
   
   和
   
   ```yaml
   image: core.harbor.domain:31819/myproject/vue3-springboot-frontend:1.0.0
   ```

2. **登录Harbor**（如果需要）

   部署前确保目标服务器已登录Harbor：
   
   ```bash
   docker login core.harbor.domain:31819
   ```

3. **启动服务**

   ```bash
   cd /root/Vue3-Spring-Boot-MySQL-Redis-/docker
   docker compose -f docker-compose-harbor.yml up -d
   ```

4. **验证服务状态**

   ```bash
   docker compose -f docker-compose-harbor.yml ps
   ```

## 7. 常见问题与解决方案

### 7.1 镜像构建问题

**问题：** Maven依赖下载缓慢
**解决方案：** 可以在Dockerfile-backend中添加国内Maven镜像源：
```dockerfile
# 在FROM语句后添加
RUN mkdir -p /root/.m2 && \
    echo '<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0"
          xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
          xsi:schemaLocation="http://maven.apache.org/SETTINGS/1.0.0
                          https://maven.apache.org/xsd/settings-1.0.0.xsd">
  <mirrors>
    <mirror>
      <id>aliyunmaven</id>
      <mirrorOf>*</mirrorOf>
      <name>阿里云公共仓库</name>
      <url>https://maven.aliyun.com/repository/public</url>
    </mirror>
  </mirrors>
</settings>' > /root/.m2/settings.xml
```

### 7.2 Harbor推送问题

**问题：** Harbor登录失败
**解决方案：**
1. 检查Harbor URL是否正确
2. 确认用户名和密码是否正确
3. 检查网络连接是否正常
4. 如果使用自签名证书，需要配置Docker信任该证书

**问题：** 镜像推送超时
**解决方案：**
1. 检查网络连接和带宽
2. 对于大型镜像，可以增加Docker的超时设置
3. 考虑分阶段推送或优化镜像大小

### 7.3 服务部署问题

**问题：** 容器无法拉取Harbor镜像
**解决方案：**
1. 确保已正确登录Harbor
2. 检查镜像名称和标签是否正确
3. 验证Harbor仓库中镜像是否存在

**问题：** 服务启动后无法连接数据库
**解决方案：**
1. 检查docker-compose-harbor.yml中的环境变量配置
2. 确保数据库服务正常运行
3. 验证数据库连接字符串是否正确，特别是主机名（应使用docker-compose中的服务名）

## 8. 最佳实践

### 8.1 镜像管理最佳实践

1. **版本控制**：使用语义化版本号（如1.0.0、1.1.0-beta等）
2. **标签策略**：除版本标签外，可使用latest标签指向最新版本
3. **镜像清理**：定期清理过时或未使用的镜像，避免占用存储空间
4. **镜像扫描**：使用Harbor的镜像扫描功能检查安全漏洞

### 8.2 CI/CD集成建议

1. **自动化构建**：将build_and_push.sh集成到CI/CD流程中
2. **环境变量**：敏感信息（如Harbor凭据）应通过环境变量或密钥管理系统提供
3. **部署自动化**：结合docker-compose-harbor.yml实现自动化部署
4. **回滚机制**：保留历史版本镜像，便于快速回滚

## 9. 服务访问地址

成功部署后，各服务访问地址如下：

- **前端应用**：http://localhost:8080
- **后端API**：http://localhost:8081/api
- **MySQL数据库**：localhost:3306
- **Redis缓存**：localhost:6379

## 10. 总结

本文档详细介绍了Vue3+Spring Boot项目的Docker镜像构建、Harbor仓库推送以及基于Harbor镜像的服务部署流程。通过使用Docker和Harbor，可以实现应用的标准化打包、安全存储和高效部署，为开发和运维工作提供便利。

---

**文档版本**：1.0.0  
**更新日期**：2024年  
**维护团队**：开发运维团队