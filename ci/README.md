# CI/CD 流水线配置目录

## 目录说明

本目录包含了 Vue3 + Spring Boot 项目的 CI/CD 流水线配置文件和相关文档。

## 文件结构

- **README.md**: 当前文件，提供目录概述
- **CI_PIPELINE_GUIDE.md**: CI/CD 流水线使用指南
- **DETAILED_CI_PIPELINE_DOCUMENTATION.md**: 详细的CI流水线配置文档
- **sonar-project.properties**: SonarQube 代码质量扫描配置

## 主要文件说明

### .gitlab-ci.yml

位于项目根目录的 GitLab CI/CD 配置文件，定义了完整的流水线流程，包括：
- 代码构建（前后端）
- 单元测试（Jest, JUnit）
- 代码质量扫描（SonarQube）
- Docker 镜像构建
- 镜像推送至 Harbor 仓库

### sonar-project.properties

SonarQube 扫描配置文件，定义了：
- 项目标识和名称
- 源代码位置
- 测试文件位置
- 排除规则
- 覆盖率报告路径

## 使用指南

### 环境准备

1. 配置 GitLab CI/CD 环境变量（详见 CI_PIPELINE_GUIDE.md）
2. 确保 GitLab Runner 正确配置
3. 配置 SonarQube 服务器
4. 确保可以访问 Harbor 镜像仓库

### 流水线触发

- 提交代码到 main/master 分支自动触发完整流水线
- 创建合并请求自动触发部分流水线

### 文档阅读顺序

1. 首先阅读 **CI_PIPELINE_GUIDE.md** 获取基本使用说明
2. 然后参考 **DETAILED_CI_PIPELINE_DOCUMENTATION.md** 了解详细配置
3. 根据需要修改 **sonar-project.properties** 调整代码质量扫描规则

## 相关链接

- [GitLab CI/CD 官方文档](https://docs.gitlab.com/ee/ci/)
- [SonarQube 官方文档](https://docs.sonarqube.org/)
- [Docker 官方文档](https://docs.docker.com/)
- [Harbor 官方文档](https://goharbor.io/docs/)