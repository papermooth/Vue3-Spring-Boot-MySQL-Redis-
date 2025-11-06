# Vue3 Spring Boot 项目 CI 流水线启动指南

## 目录
- [1. 环境准备](#1-环境准备)
  - [1.1 配置 GitLab Runner](#11-配置-gitlab-runner)
  - [1.2 准备 SonarQube 服务](#12-准备-sonarqube-服务)
  - [1.3 准备 Harbor 镜像仓库](#13-准备-harbor-镜像仓库)
- [2. GitLab CI/CD 配置](#2-gitlab-cicd-配置)
  - [2.1 配置环境变量](#21-配置环境变量)
  - [2.2 环境变量说明](#22-环境变量说明)
- [3. 流水线触发方式](#3-流水线触发方式)
  - [3.1 自动触发](#31-自动触发)
  - [3.2 手动触发特定作业](#32-手动触发特定作业)
- [4. 流水线阶段说明](#4-流水线阶段说明)
  - [4.1 构建阶段 (build)](#41-构建阶段-build)
  - [4.2 测试阶段 (test)](#42-测试阶段-test)
  - [4.3 质量检查阶段 (quality)](#43-质量检查阶段-quality)
  - [4.4 打包阶段 (package)](#44-打包阶段-package)
  - [4.5 部署阶段 (deploy)](#45-部署阶段-deploy)
- [5. 流水线监控与日志](#5-流水线监控与日志)
- [6. 常见问题排查](#6-常见问题排查)
  - [6.1 构建失败](#61-构建失败)
  - [6.2 测试失败](#62-测试失败)
  - [6.3 SonarQube 扫描问题](#63-sonarqube-扫描问题)
  - [6.4 镜像构建与推送问题](#64-镜像构建与推送问题)
- [7. 注意事项](#7-注意事项)

## 1. 环境准备

### 1.1 配置 GitLab Runner

GitLab Runner 是执行 CI/CD 流水线作业的关键组件，需要正确安装和配置。

```bash
# 1. 安装 GitLab Runner（Docker 方式）
docker run -d --name gitlab-runner --restart always \
  -v /srv/gitlab-runner/config:/etc/gitlab-runner \
  -v /var/run/docker.sock:/var/run/docker.sock \
  gitlab/gitlab-runner:latest

# 2. 注册 Runner
docker exec -it gitlab-runner gitlab-runner register
```

注册 Runner 时需要提供以下信息：

- **GitLab 实例 URL**：您的 GitLab 服务器地址
- **Runner 注册令牌**：从 GitLab 项目设置 > CI/CD > Runners 中获取
- **Runner 描述**：例如 "Docker Runner for Vue3 Spring Boot Project"
- **Runner 标签**：推荐使用 `docker,java,nodejs`
- **执行器**：选择 `docker`
- **默认 Docker 镜像**：`docker:20.10.16`

### 1.2 准备 SonarQube 服务

确保有可用的 SonarQube 服务用于代码质量扫描。您可以：

1. **使用已有的 SonarQube 服务**（推荐用于生产环境）
2. **通过流水线中的可选作业部署**（仅用于测试环境）

```bash
# 手动部署 SonarQube（可选，用于测试）
docker run -d --name sonarqube \
  -p 9000:9000 \
  sonarqube:lts-community
```

首次访问 SonarQube 时，使用默认凭据登录：
- 用户名：`admin`
- 密码：`admin`

### 1.3 准备 Harbor 镜像仓库

确保可以访问 Harbor 仓库 `core.harbor.domain:31819`，并已创建项目 `test`。

## 2. GitLab CI/CD 配置

### 2.1 配置环境变量

在 GitLab 项目的 CI/CD 设置中配置以下环境变量：

1. 登录 GitLab 项目
2. 导航至 **设置 > CI/CD > 变量**
3. 点击 **添加变量**
4. 按照下表配置所有必要的环境变量

### 2.2 环境变量说明

| 变量名 | 类型 | 说明 | 示例值 |
|--------|------|------|--------|
| `SONAR_HOST_URL` | 普通变量 | SonarQube 服务器地址 | `http://sonarqube.example.com:9000` |
| `SONAR_TOKEN` | 普通变量 | SonarQube 访问令牌 | `sqa_1234567890abcdef` |
| `HARBOR_USERNAME` | 普通变量 | Harbor 仓库用户名 | `admin` |
| `HARBOR_PASSWORD` | 保护变量 | Harbor 仓库密码（建议勾选"保护变量"） | `Harbor12345` |
| `SONAR_JDBC_URL` | 普通变量 | SonarQube 数据库地址（可选） | `jdbc:postgresql://postgres:5432/sonar` |
| `SONAR_JDBC_USERNAME` | 普通变量 | SonarQube 数据库用户名（可选） | `sonar` |
| `SONAR_JDBC_PASSWORD` | 保护变量 | SonarQube 数据库密码（可选） | `sonar` |
| `DEPLOY_SONARQUBE` | 普通变量 | 是否部署 SonarQube（可选） | `false` |

**注意**：对于敏感信息（如密码），请务必勾选"保护变量"选项。

## 3. 流水线触发方式

### 3.1 自动触发

流水线会在以下情况下自动触发：

1. **提交代码到主分支**：当代码推送到 `main` 或 `master` 分支时，触发完整流水线，包括：
   - 构建阶段：后端和前端应用构建
   - 测试阶段：后端和前端单元测试
   - 质量检查阶段：SonarQube 代码质量扫描
   - 打包阶段：Docker 镜像构建
   - 部署阶段：镜像推送到 Harbor 仓库

2. **创建合并请求**：当创建合并请求时，触发部分流水线，包括：
   - 构建阶段
   - 测试阶段
   - 质量检查阶段
   - 打包阶段（仅构建镜像，不推送）

### 3.2 手动触发特定作业

对于可选的 SonarQube 部署作业，可以手动触发：

1. 在 GitLab 项目的 **CI/CD > 管道** 页面
2. 点击 **运行管道** 按钮
3. 设置变量 `DEPLOY_SONARQUBE=true`
4. 点击 **运行管道** 确认

## 4. 流水线阶段说明

根据 `.gitlab-ci.yml` 配置，流水线包含以下5个阶段：

### 4.1 构建阶段 (build)

- **backend_build**：使用 Maven 构建后端 Java 应用
  - 镜像：`maven:3.8.6-openjdk-11`
  - 输出：`target/*.jar`

- **frontend_build**：使用 npm 构建前端 Vue 应用
  - 镜像：`node:16-alpine`
  - 输出：`frontend/dist/`

### 4.2 测试阶段 (test)

- **backend_test**：执行后端单元测试
  - 生成 JUnit 测试报告：`target/surefire-reports/TEST-*.xml`
  - 生成 JaCoCo 覆盖率报告：`target/site/jacoco/`

- **frontend_test**：执行前端单元测试
  - 生成 JUnit 测试报告：`frontend/test-results/jest/*.xml`
  - 生成覆盖率报告：`frontend/coverage/`

### 4.3 质量检查阶段 (quality)

- **sonarqube_scan**：执行 SonarQube 代码质量扫描
  - 分析后端和前端代码质量
  - 检查代码覆盖率
  - 识别代码异味和潜在问题

### 4.4 打包阶段 (package)

- **docker_build_backend**：构建后端 Docker 镜像
  - 镜像标签：`core.harbor.domain:31819/test/vue3-springboot-backend:1.0`

- **docker_build_frontend**：构建前端 Docker 镜像
  - 镜像标签：`core.harbor.domain:31819/test/vue3-springboot-frontend:1.0`

### 4.5 部署阶段 (deploy)

- **push_images**：推送到 Harbor 镜像仓库
  - 仅在 `main` 或 `master` 分支上执行
  - 推送后端和前端镜像

## 5. 流水线监控与日志

1. 登录 GitLab 项目页面
2. 导航至 **CI/CD > 管道**
3. 查看当前和历史流水线状态
4. 点击特定流水线可查看各阶段作业的详细日志
5. 点击特定作业可查看完整的执行日志
6. SonarQube 扫描结果可在：
   - GitLab 合并请求页面的"代码质量"标签页
   - SonarQube 界面的项目详情页

## 6. 常见问题排查

### 6.1 构建失败

- **Maven 构建失败**
  - 检查依赖是否可用
  - 查看详细构建日志中的错误信息
  - 确认 Java 版本兼容性

- **前端构建失败**
  - 检查 npm 依赖是否正确
  - 确认 Node.js 版本（推荐 16.x）
  - 查看前端构建日志中的具体错误

### 6.2 测试失败

- **单元测试不通过**
  - 查看测试报告中的失败用例
  - 检查测试环境配置
  - 确认测试数据是否正确

### 6.3 SonarQube 扫描问题

- **无法连接 SonarQube**
  - 检查 `SONAR_HOST_URL` 环境变量配置
  - 验证 SonarQube 服务是否运行
  - 检查网络连接是否正常

- **扫描报告不完整**
  - 确认测试覆盖率报告生成正确
  - 检查 `sonar-project.properties` 配置

### 6.4 镜像构建与推送问题

- **Docker 构建失败**
  - 检查 Dockerfile 语法
  - 确认构建上下文正确
  - 查看 Docker 构建日志

- **Harbor 登录失败**
  - 检查 `HARBOR_USERNAME` 和 `HARBOR_PASSWORD` 环境变量
  - 确认 Harbor 仓库地址可访问

- **镜像推送失败**
  - 确认用户有推送镜像的权限
  - 检查网络连接

## 7. 注意事项

- **Harbor 配置更新**：根据最新的 `.gitlab-ci.yml` 配置，镜像标签已从 `latest` 改为具体版本号 `1.0`
- **Harbor 项目**：已从 `myproject` 更新为 `test`
- **镜像版本**：已从 `1.0.0` 更新为 `1.0`
- **Runner 权限**：确保 GitLab Runner 有足够的权限，推荐使用 privileged 模式
- **缓存配置**：流水线已配置 Maven 和 npm 依赖缓存，可提高构建速度
- **安全实践**：敏感信息（如密码）必须使用 GitLab CI/CD 环境变量存储，不得硬编码在代码中

---

**完成以上配置后，提交代码到主分支或创建合并请求即可自动启动 CI 流水线。**