# Vue3 Spring Boot 项目 CI/CD 流水线指南

## 目录
- [项目概述](#项目概述)
- [CI/CD 流水线架构](#cicd-流水线架构)
- [环境准备](#环境准备)
- [GitLab CI/CD 配置](#gitlab-cicd-配置)
- [SonarQube 配置](#sonarqube-配置)
- [Harbor 镜像仓库配置](#harbor-镜像仓库配置)
- [流水线执行流程](#流水线执行流程)
- [常见问题排查](#常见问题排查)
- [最佳实践](#最佳实践)

## 项目概述

本项目是一个基于 Vue3 + Spring Boot + MySQL + Redis 的全栈应用，CI/CD 流水线实现了从代码提交到自动构建、测试、质量检查、镜像构建和推送的完整流程。

## CI/CD 流水线架构

流水线包含以下阶段：

1. **build** - 构建阶段
   - 后端 Java 应用构建
   - 前端 Vue 应用构建

2. **test** - 测试阶段
   - 后端单元测试执行

3. **quality** - 质量检查阶段
   - SonarQube 代码质量扫描

4. **package** - 打包阶段
   - 后端 Docker 镜像构建
   - 前端 Docker 镜像构建

5. **deploy** - 部署阶段
   - 推送镜像到 Harbor 仓库

## 环境准备

### 必要组件

1. **GitLab Runner**
   - 需要安装支持 Docker 的 GitLab Runner
   - 配置 Runner 使用 Docker 执行器

2. **SonarQube 服务器**
   - 可使用 Docker 快速部署
   - 版本推荐：最新的 LTS 版本

3. **Harbor 镜像仓库**
   - 已配置的 Harbor 仓库：core.harbor.domain:31819
   - 项目名称：myproject

## GitLab CI/CD 配置

### 环境变量配置

在 GitLab 项目的 CI/CD 设置中添加以下变量：

| 变量名 | 说明 | 示例值 |
|--------|------|--------|
| `SONAR_HOST_URL` | SonarQube 服务器地址 | `http://sonarqube.example.com:9000` |
| `SONAR_TOKEN` | SonarQube 访问令牌 | `sqa_1234567890abcdef` |
| `HARBOR_USERNAME` | Harbor 仓库用户名 | `admin` |
| `HARBOR_PASSWORD` | Harbor 仓库密码 | `Harbor12345` |
| `SONAR_JDBC_URL` | SonarQube 数据库地址（可选） | `jdbc:postgresql://postgres:5432/sonar` |
| `SONAR_JDBC_USERNAME` | SonarQube 数据库用户名（可选） | `sonar` |
| `SONAR_JDBC_PASSWORD` | SonarQube 数据库密码（可选） | `sonar` |
| `DEPLOY_SONARQUBE` | 是否部署 SonarQube（可选） | `false` |

### GitLab Runner 配置

1. 安装 GitLab Runner：
```bash
docker run -d --name gitlab-runner --restart always \
  -v /srv/gitlab-runner/config:/etc/gitlab-runner \
  -v /var/run/docker.sock:/var/run/docker.sock \
  gitlab/gitlab-runner:latest
```

2. 注册 Runner：
```bash
docker exec -it gitlab-runner gitlab-runner register
```

3. 配置参数：
   - GitLab 实例 URL
   - Runner 注册令牌
   - Runner 描述
   - Runner 标签：`docker,java,nodejs`
   - 执行器：`docker`
   - 默认 Docker 镜像：`docker:20.10.16`

## SonarQube 配置

### SonarQube 部署

使用 Docker 部署 SonarQube（推荐在单独的服务器上）：

```bash
docker run -d --name sonarqube \
  -p 9000:9000 \
  -e SONAR_JDBC_URL=jdbc:postgresql://postgres:5432/sonar \
  -e SONAR_JDBC_USERNAME=sonar \
  -e SONAR_JDBC_PASSWORD=sonar \
  sonarqube:lts-community
```

### SonarQube 与 GitLab 集成

1. **在 SonarQube 中安装 GitLab 插件**：
   - 登录 SonarQube 管理员账户
   - 前往 Marketplace 安装 GitLab 插件
   - 重启 SonarQube

2. **配置 GitLab 认证**：
   - 前往 Administration > Configuration > General Settings > ALM Integrations
   - 启用 GitLab 集成
   - 配置 GitLab 实例 URL 和 Personal Access Token

3. **创建质量门禁**：
   - 前往 Quality Gates
   - 创建新的质量门禁，设置以下条件：
     - 代码覆盖率 > 70%
     - 新增代码技术债务比率 < 5%
     - 阻断和严重问题数量为 0

4. **在 GitLab 中配置 SonarQube**：
   - 前往项目设置 > Integrations
   - 添加 SonarQube
   - 配置 SonarQube URL 和项目密钥

## Harbor 镜像仓库配置

### 准备工作

1. 确保可以访问 Harbor 仓库：`core.harbor.domain:31819`
2. 在 Harbor 中创建项目：`myproject`
3. 确保用户有推送镜像的权限

### 镜像命名规范

镜像命名格式：
- 后端：`core.harbor.domain:31819/myproject/vue3-springboot-backend:版本号`
- 前端：`core.harbor.domain:31819/myproject/vue3-springboot-frontend:版本号`

## 流水线执行流程

### 触发条件

- 提交代码到 `main` 或 `master` 分支
- 创建合并请求（MR）

### 执行步骤

1. **代码拉取**：GitLab Runner 从代码仓库拉取最新代码

2. **依赖安装与构建**：
   - 后端：使用 Maven 安装依赖并构建项目
   - 前端：使用 npm 安装依赖并构建项目

3. **单元测试**：
   - 执行后端单元测试，生成测试报告

4. **代码质量扫描**：
   - 执行 SonarQube 扫描
   - 根据质量门禁进行评估
   - 扫描结果会显示在 GitLab MR 界面

5. **镜像构建**：
   - 构建后端和前端 Docker 镜像
   - 为镜像添加版本标签和 latest 标签

6. **镜像推送**：
   - 登录 Harbor 仓库
   - 推送镜像到 Harbor

## 常见问题排查

### 构建失败

1. **Maven 构建失败**
   - 检查依赖是否可用
   - 检查 Java 版本兼容性
   - 查看详细构建日志

2. **前端构建失败**
   - 检查 npm 依赖是否正确
   - 检查 Node.js 版本（推荐 16.x）

### SonarQube 扫描问题

1. **无法连接 SonarQube**
   - 确认 `SONAR_HOST_URL` 环境变量配置正确
   - 检查网络连接

2. **扫描报告不完整**
   - 确保测试覆盖率报告生成正确
   - 检查 `sonar-project.properties` 配置

### 镜像推送失败

1. **Harbor 登录失败**
   - 检查 `HARBOR_USERNAME` 和 `HARBOR_PASSWORD` 是否正确
   - 确认 Harbor 仓库地址可访问

2. **权限不足**
   - 确保用户有推送镜像到指定项目的权限

## 最佳实践

1. **分支策略**：
   - 使用 `main` 或 `master` 作为主分支
   - 功能开发在 feature 分支
   - 使用 MR 进行代码审查

2. **代码质量**：
   - 遵循 SonarQube 质量门禁
   - 编写单元测试，提高代码覆盖率

3. **性能优化**：
   - 使用缓存减少构建时间
   - 合理配置并行作业

4. **安全措施**：
   - 不要在代码中硬编码敏感信息
   - 使用 GitLab CI/CD 变量存储敏感信息
   - 定期更新依赖版本

5. **监控与日志**：
   - 配置日志收集
   - 监控流水线执行状态

## 注意事项

- SonarQube 在生产环境中应单独部署，而不是在 CI 流水线中部署
- 定期清理旧的构建缓存和镜像
- 确保 GitLab Runner 有足够的资源（CPU、内存、磁盘空间）
- 对于大型项目，考虑使用分布式构建