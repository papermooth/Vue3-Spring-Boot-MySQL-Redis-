# Vue3 Spring Boot 项目 CI/CD 流水线详细文档

## 1. 项目概述

本文档详细介绍了 Vue3 + Spring Boot + MySQL + Redis 项目的 CI/CD 流水线配置，该流水线实现了从代码提交到自动构建、测试、质量检查、镜像构建和推送的完整自动化流程。

## 2. CI/CD 流水线架构

### 2.1 流水线阶段

流水线由以下5个主要阶段组成：

| 阶段 | 主要任务 | 相关作业 |
|------|----------|----------|
| **build** | 代码构建与依赖安装 | backend_build, frontend_build |
| **test** | 单元测试执行 | backend_test, frontend_test |
| **quality** | 代码质量扫描 | sonarqube_scan |
| **package** | Docker镜像构建 | docker_build_backend, docker_build_frontend |
| **deploy** | 镜像推送 | push_images |

### 2.2 工具栈

- **CI/CD平台**: GitLab CI/CD
- **构建工具**: Maven (Java)、npm (Node.js)
- **测试框架**: JUnit (Java)、Jest (Vue)
- **代码质量**: SonarQube
- **容器化**: Docker
- **镜像仓库**: Harbor

## 3. GitLab CI/CD 配置详解

### 3.1 `.gitlab-ci.yml` 文件结构

```yaml
# 定义流水线阶段
stages:
  - build
  - test
  - quality
  - package
  - deploy

# 全局变量配置
variables:
  # 变量定义...

# 缓存配置
cache:
  # 缓存路径配置...

# 作业定义
job_name:
  stage: 阶段名
  image: 容器镜像
  script:
    # 执行脚本...
  artifacts:
    # 产物配置...
```

### 3.2 全局变量说明

| 变量名 | 说明 | 默认值 | 用途 |
|--------|------|--------|------|
| `MAVEN_OPTS` | Maven 运行参数 | `-Dmaven.repo.local=.m2/repository` | 配置 Maven 本地仓库路径 |
| `DOCKER_DRIVER` | Docker 驱动 | `overlay2` | 优化 Docker 性能 |
| `DOCKER_TLS_CERTDIR` | Docker TLS 证书目录 | `/certs` | 安全通信配置 |
| `HARBOR_REGISTRY` | Harbor 仓库地址 | `core.harbor.domain:31819` | 镜像仓库地址 |
| `HARBOR_PROJECT` | Harbor 项目名 | `myproject` | 镜像仓库项目 |
| `IMAGE_VERSION` | 镜像版本 | `1.0.0` | 构建镜像的版本号 |

### 3.3 缓存配置

```yaml
cache:
  paths:
    - .m2/repository/      # Maven 依赖缓存
    - frontend/node_modules/  # npm 依赖缓存
```

缓存配置可以显著提高构建速度，避免重复下载依赖。

## 4. 流水线作业详细说明

### 4.1 构建阶段 (Build)

#### 4.1.1 后端构建 (backend_build)

```yaml
backend_build:
  stage: build
  image: maven:3.8.6-openjdk-11
  script:
    - mvn clean package -DskipTests
  artifacts:
    paths:
      - target/*.jar
    expire_in: 1 week
```

**参数说明**：
- `image`: 使用 Maven 3.8.6 和 OpenJDK 11 作为构建环境
- `script`: 执行 Maven 构建命令，跳过测试
- `artifacts`: 保存构建产物 JAR 文件，过期时间为 1 周

#### 4.1.2 前端构建 (frontend_build)

```yaml
frontend_build:
  stage: build
  image: node:16-alpine
  script:
    - cd frontend
    - npm ci
    - npm run build
  artifacts:
    paths:
      - frontend/dist/
    expire_in: 1 week
```

**参数说明**：
- `image`: 使用 Node.js 16 Alpine 版本作为构建环境
- `script`: 安装依赖并构建前端项目
- `artifacts`: 保存构建后的静态资源，过期时间为 1 周

### 4.2 测试阶段 (Test)

#### 4.2.1 后端单元测试 (backend_test)

```yaml
backend_test:
  stage: test
  image: maven:3.8.6-openjdk-11
  needs:
    - backend_build
  script:
    - mvn test
  artifacts:
    reports:
      junit: target/surefire-reports/TEST-*.xml
    paths:
      - target/site/jacoco/
    expire_in: 1 week
```

**参数说明**：
- `needs`: 依赖 backend_build 作业完成
- `script`: 执行 JUnit 测试
- `artifacts`: 保存测试报告和 JaCoCo 覆盖率报告

#### 4.2.2 前端单元测试 (frontend_test)

```yaml
frontend_test:
  stage: test
  image: node:16-alpine
  needs:
    - frontend_build
  script:
    - cd frontend
    - npm run test:coverage
  artifacts:
    reports:
      junit: frontend/test-results/jest/*.xml
    paths:
      - frontend/coverage/
    expire_in: 1 week
```

**参数说明**：
- `needs`: 依赖 frontend_build 作业完成
- `script`: 执行 Jest 测试并生成覆盖率报告
- `artifacts`: 保存测试报告和覆盖率报告

### 4.3 质量检查阶段 (Quality)

#### 4.3.1 SonarQube 扫描 (sonarqube_scan)

```yaml
sonarqube_scan:
  stage: quality
  image: maven:3.8.6-openjdk-11
  needs:
    - backend_test
    - frontend_test
  script:
    - mvn sonar:sonar \
        -Dsonar.projectKey=vue3-springboot \
        -Dsonar.projectName='Vue3 Spring Boot Project' \
        -Dsonar.host.url=${SONAR_HOST_URL} \
        -Dsonar.login=${SONAR_TOKEN} \
        -Dsonar.java.binaries=target/classes \
        -Dsonar.sources=src \
        -Dsonar.tests=src/test \
        -Dsonar.javascript.lcov.reportPaths=frontend/coverage/lcov.info
  rules:
    - if: $CI_COMMIT_BRANCH == 'main' || $CI_COMMIT_BRANCH == 'master' || $CI_PIPELINE_SOURCE == 'merge_request_event'
```

**参数说明**：
- `needs`: 依赖后端和前端测试完成
- `script`: 执行 SonarQube 扫描，配置项目信息和覆盖率报告路径
- `rules`: 只在 main/master 分支或合并请求时执行

### 4.4 打包阶段 (Package)

#### 4.4.1 后端镜像构建 (docker_build_backend)

```yaml
docker_build_backend:
  stage: package
  image: docker:20.10.16
  services:
    - docker:20.10.16-dind
  needs:
    - backend_build
    - sonarqube_scan
  script:
    - docker build -t ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-backend:${IMAGE_VERSION} -f docker/Dockerfile-backend .
    - docker tag ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-backend:${IMAGE_VERSION} ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-backend:latest
```

**参数说明**：
- `image` 和 `services`: 使用 Docker-in-Docker 环境进行镜像构建
- `needs`: 依赖构建和质量检查阶段完成
- `script`: 构建后端镜像并添加版本标签和 latest 标签

#### 4.4.2 前端镜像构建 (docker_build_frontend)

```yaml
docker_build_frontend:
  stage: package
  image: docker:20.10.16
  services:
    - docker:20.10.16-dind
  needs:
    - frontend_build
    - sonarqube_scan
  script:
    - docker build -t ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-frontend:${IMAGE_VERSION} -f docker/Dockerfile-frontend frontend/
    - docker tag ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-frontend:${IMAGE_VERSION} ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-frontend:latest
```

**参数说明**：
- 类似后端镜像构建，针对前端项目

### 4.5 部署阶段 (Deploy)

#### 4.5.1 镜像推送 (push_images)

```yaml
push_images:
  stage: deploy
  image: docker:20.10.16
  services:
    - docker:20.10.16-dind
  needs:
    - docker_build_backend
    - docker_build_frontend
  script:
    - echo ${HARBOR_PASSWORD} | docker login ${HARBOR_REGISTRY} -u ${HARBOR_USERNAME} --password-stdin
    - docker push ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-backend:${IMAGE_VERSION}
    - docker push ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-backend:latest
    - docker push ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-frontend:${IMAGE_VERSION}
    - docker push ${HARBOR_REGISTRY}/${HARBOR_PROJECT}/vue3-springboot-frontend:latest
  rules:
    - if: $CI_COMMIT_BRANCH == 'main' || $CI_COMMIT_BRANCH == 'master'
```

**参数说明**：
- `script`: 登录 Harbor 并推送所有构建好的镜像
- `rules`: 只在 main/master 分支上执行，保证只有稳定版本才会被推送

## 5. SonarQube 配置说明

### 5.1 sonar-project.properties 配置

```properties
# 项目标识和名称
sonar.projectKey=vue3-springboot
sonar.projectName=Vue3 Spring Boot Project
sonar.projectVersion=1.0.0

# 源代码配置
sonar.sourceEncoding=UTF-8
sonar.sources=src/main/java
sonar.tests=src/test
sonar.java.binaries=target/classes

# 前端配置
sonar.javascript.lcov.reportPaths=frontend/coverage/lcov.info

# 排除配置
sonar.exclusions=**/node_modules/**,**/target/**,**/*.min.js
```

### 5.2 SonarQube 与 GitLab 集成

在 GitLab CI/CD 设置中配置以下环境变量：

| 环境变量 | 说明 |
|----------|------|
| `SONAR_HOST_URL` | SonarQube 服务器地址 |
| `SONAR_TOKEN` | SonarQube 访问令牌 |

### 5.3 质量门禁配置建议

推荐的 SonarQube 质量门禁条件：
- 代码覆盖率 > 70%
- 技术债务比率 < 5%
- 阻断和严重问题数量为 0
- 代码重复率 < 3%

## 6. 测试框架配置

### 6.1 前端 Jest 配置

```javascript
module.exports = {
  preset: '@vue/cli-plugin-unit-jest',
  collectCoverage: true,
  collectCoverageFrom: [
    'src/**/*.{js,vue}',
    '!src/main.js'
  ],
  coverageDirectory: 'coverage',
  coverageReporters: ['lcov', 'text-summary']
}
```

### 6.2 前端 package.json 测试脚本

```json
{
  "scripts": {
    "test": "jest",
    "test:coverage": "jest --coverage"
  }
}
```

### 6.3 后端 Maven 测试配置

Spring Boot 项目使用内置的 JUnit 5 进行测试，测试类位于 `src/test/java` 目录。

## 7. 环境变量配置指南

### 7.1 必要环境变量

在 GitLab 项目的 CI/CD 设置中配置以下变量：

| 变量名 | 类型 | 说明 |
|--------|------|------|
| `SONAR_HOST_URL` | 变量 | SonarQube 服务器地址 |
| `SONAR_TOKEN` | 变量 | SonarQube 访问令牌 |
| `HARBOR_USERNAME` | 变量 | Harbor 仓库用户名 |
| `HARBOR_PASSWORD` | 保护变量 | Harbor 仓库密码（建议勾选"保护变量"） |

### 7.2 可选环境变量

| 变量名 | 类型 | 说明 |
|--------|------|------|
| `SONAR_JDBC_URL` | 变量 | SonarQube 数据库地址 |
| `SONAR_JDBC_USERNAME` | 变量 | SonarQube 数据库用户名 |
| `SONAR_JDBC_PASSWORD` | 保护变量 | SonarQube 数据库密码 |
| `DEPLOY_SONARQUBE` | 变量 | 是否部署 SonarQube（默认：false） |

## 8. GitLab Runner 配置

### 8.1 推荐的 Runner 配置

```toml
[[runners]]
  name = "Docker Runner"
  url = "https://gitlab.example.com/"
  token = "runner-token"
  executor = "docker"
  [runners.docker]
    tls_verify = false
    image = "docker:20.10.16"
    privileged = true
    disable_entrypoint_overwrite = false
    oom_kill_disable = false
    disable_cache = false
    volumes = ["/var/run/docker.sock:/var/run/docker.sock", "/cache"]
    shm_size = 0
  [runners.cache]
    [runners.cache.s3]
    [runners.cache.gcs]
```

### 8.2 Runner 标签建议

建议为 Runner 添加以下标签：
- `docker`
- `java`
- `nodejs`
- `maven`

## 9. 流水线触发规则

流水线根据以下规则触发：

1. 提交代码到 `main` 或 `master` 分支时触发完整流水线
2. 创建合并请求时触发部分流水线（不包括镜像推送）
3. SonarQube 部署作业默认不执行，需要手动触发

## 10. 性能优化建议

1. **使用缓存**：当前已配置 Maven 和 npm 缓存
2. **使用 `needs` 加速**：使用 `needs` 关键字优化作业执行顺序
3. **选择轻量级镜像**：如使用 `-alpine` 版本的镜像
4. **并行执行**：前后端的构建和测试可以并行执行
5. **优化构建参数**：如 Maven 使用 `-T` 参数启用并行构建

## 11. 安全最佳实践

1. **敏感信息管理**：
   - 使用 GitLab CI/CD 变量存储敏感信息
   - 对密码等敏感信息使用"保护变量"选项
   - 避免在代码中硬编码凭据

2. **镜像安全**：
   - 使用固定版本的基础镜像，避免使用 `latest`
   - 定期更新依赖，修复安全漏洞
   - 考虑集成镜像扫描工具

3. **权限控制**：
   - 最小权限原则配置 Harbor 用户
   - 保护 main/master 分支，要求代码审查

## 12. 故障排查指南

### 12.1 常见错误及解决方案

| 错误类型 | 可能原因 | 解决方案 |
|----------|----------|----------|
| Maven 构建失败 | 依赖下载失败 | 检查网络连接或使用私有 Maven 仓库 |
| npm 安装失败 | 依赖冲突 | 删除 node_modules 缓存后重新安装 |
| 测试失败 | 测试用例不通过 | 检查测试用例逻辑和测试环境 |
| SonarQube 扫描失败 | 无法连接 SonarQube | 检查 SONAR_HOST_URL 和 SONAR_TOKEN 配置 |
| Docker 构建失败 | Dockerfile 错误 | 检查 Dockerfile 语法和构建上下文 |
| 镜像推送失败 | Harbor 凭据错误 | 检查 HARBOR_USERNAME 和 HARBOR_PASSWORD |

### 12.2 日志分析

1. **查看作业日志**：在 GitLab CI/CD 界面查看每个作业的详细日志
2. **检查测试报告**：查看生成的 JUnit 测试报告
3. **SonarQube 分析**：在 SonarQube 界面查看详细的代码质量报告

## 13. 后续扩展建议

1. **添加集成测试**：扩展测试阶段，增加集成测试
2. **实现自动部署**：添加部署到测试/生产环境的阶段
3. **添加安全扫描**：集成 OWASP Dependency-Check 等安全扫描工具
4. **添加性能测试**：集成 JMeter 或 Gatling 进行性能测试
5. **实现蓝绿部署**：优化部署策略，减少停机时间
6. **集成 ChatOps**：添加 Slack/企业微信 通知

## 14. 总结

本 CI/CD 流水线实现了 Vue3 Spring Boot 项目的完整自动化构建、测试、质量检查和镜像推送流程。通过合理的阶段划分、缓存配置和并行执行，确保了流水线的高效运行。同时，集成 SonarQube 进行代码质量管控，保证了代码质量。

使用本流水线，开发者只需关注代码开发，提交代码后，流水线会自动执行各项任务，大大提高了开发效率和代码质量。