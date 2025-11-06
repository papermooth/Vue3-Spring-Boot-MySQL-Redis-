# Vue3 + Spring Boot 项目运行详细说明文档

## 项目概述

这是一个基于 Vue3 和 Spring Boot 的全栈项目，实现了用户管理功能。本文档详细记录了项目的运行步骤、遇到的问题和解决办法。

## 技术栈

- **前端**: Vue3 + Vue Router + Vuex + Axios
- **后端**: Spring Boot 2.7 + Spring Data JPA
- **数据库**: MySQL
- **缓存**: Redis

## 环境要求

- JDK 1.8 或更高版本
- Maven 3.6+ 
- Node.js 14+ 和 npm 6+
- MySQL 8.0+

## 详细运行步骤

### 1. 数据库配置

**问题**: 项目默认使用示例数据库配置，需要更新为实际可用的数据库信息。

**解决方案**:

修改 `src/main/resources/application.yml` 文件：

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/vue3_spring_boot_db?useUnicode=true&characterEncoding=utf-8&useSSL=false&serverTimezone=UTC
    username: vue3_user
    password: 123456
    driver-class-name: com.mysql.cj.jdbc.Driver
```

确保数据库 `vue3_spring_boot_db` 已创建，并且用户 `vue3_user` 拥有足够权限。

### 2. 后端服务配置与启动

#### 2.1 修复 Maven 依赖问题

**问题**: `pom.xml` 中 MySQL 连接器依赖缺少版本号，导致 Maven 构建失败。

**解决方案**:

在 `pom.xml` 中添加 MySQL 连接器版本号：

```xml
<dependency>
    <groupId>mysql</groupId>
    <artifactId>mysql-connector-java</artifactId>
    <version>8.0.33</version>
    <scope>runtime</scope>
</dependency>
```

#### 2.2 端口冲突问题

**问题**: 后端默认端口 8080 与前端开发服务器冲突。

**解决方案**:

修改 `application.yml` 中的服务器端口：

```yaml
server:
  port: 8081
```

#### 2.3 Swagger 兼容性问题

**问题**: Swagger 配置与 Spring Boot 版本存在兼容性问题，导致服务启动失败。

**解决方案**:

1. 临时注释 Swagger 依赖：

```xml
<!-- Swagger3 - 临时注释以解决启动问题 -->
<!--
<dependency>
    <groupId>io.springfox</groupId>
    <artifactId>springfox-boot-starter</artifactId>
    <version>3.0.0</version>
</dependency>
-->
```

2. 移除 Swagger 相关代码：

- 注释 `AppConfig.java` 中的 Swagger 配置方法
- 移除 Swagger 相关的导入语句
- 注释 `UserController.java` 中的 Swagger 注解 (`@Api`, `@ApiOperation`)

#### 2.4 启动后端服务

```bash
cd /root/Vue3-Spring-Boot
mvn spring-boot:run
```

### 3. 前端服务配置与启动

#### 3.1 安装前端依赖

```bash
cd /root/Vue3-Spring-Boot/frontend
npm install
```

#### 3.2 修复 Babel 配置问题

**问题**: 前端启动时出现 "No Babel config file detected" 错误。

**解决方案**:

创建 `babel.config.js` 文件：

```javascript
module.exports = {
  presets: ['@vue/cli-plugin-babel/preset']
}
```

#### 3.3 修复 ESLint 配置问题

**问题**: 前端编译出现 ESLint 错误。

**解决方案**:

创建 `.eslintrc.js` 文件：

```javascript
module.exports = {
  root: true,
  env: {
    node: true
  },
  'extends': [
    'plugin:vue/vue3-essential',
    'eslint:recommended'
  ],
  parserOptions: {
    parser: '@babel/eslint-parser',
    requireConfigFile: false
  },
  rules: {
    'no-console': process.env.NODE_ENV === 'production' ? 'warn' : 'off',
    'no-debugger': process.env.NODE_ENV === 'production' ? 'warn' : 'off',
    'vue/multi-word-component-names': 'off'
  }
}
```

#### 3.4 更新 API 基础 URL

**问题**: 前端默认 API URL 指向 8080 端口，需要更新为后端新端口。

**解决方案**:

修改 `src/main.js` 中的 API 基础 URL：

```javascript
// 配置axios默认地址
axios.defaults.baseURL = 'http://localhost:8081/api'
```

#### 3.5 启动前端服务

```bash
cd /root/Vue3-Spring-Boot/frontend
npm run serve
```

### 4. CORS 跨域配置

**问题**: 前端通过网络 IP 访问时出现跨域错误。

**解决方案**:

修改 `UserController.java` 中的 CORS 配置：

```java
@CrossOrigin(origins = {"http://localhost:8080", "http://192.168.53.140:8080"})
```

### 5. 验证服务运行状态

#### 5.1 验证后端 API

```bash
curl http://localhost:8081/api/users
```

预期输出：包含用户数据的 JSON 数组。

#### 5.2 验证前端服务

```bash
curl -I http://localhost:8080/
```

预期输出：HTTP 200 状态码。

## 常见问题与解决方案

### 1. Maven 构建失败

**问题**:
- MySQL 连接器版本缺失
- 依赖下载超时

**解决方案**:
- 添加正确的依赖版本号
- 配置 Maven 镜像加速下载

### 2. Swagger 初始化错误

**问题**:
- Swagger 与 Spring Boot 2.7 版本不兼容
- 出现 `DocumentationPluginsBootstrapper` 相关错误

**解决方案**:
- 暂时移除 Swagger 依赖和相关代码
- 或升级 Swagger 版本至兼容版本

### 3. 端口冲突

**问题**:
- 后端和前端都默认使用 8080 端口

**解决方案**:
- 修改后端端口为 8081
- 更新前端 API 基础 URL 配置

### 4. 跨域问题

**问题**:
- 前端从不同域名或 IP 访问后端 API 时被浏览器阻止

**解决方案**:
- 在 Controller 上使用 `@CrossOrigin` 注解配置允许的源
- 确保包含所有可能的前端访问地址

### 5. 前端构建错误

**问题**:
- Babel 配置缺失
- ESLint 检查失败

**解决方案**:
- 创建必要的配置文件
- 根据项目需求调整 ESLint 规则

## 服务访问地址

- **前端应用**: http://localhost:8080/
- **后端 API**: http://localhost:8081/api/
- **用户列表 API**: http://localhost:8081/api/users

## 注意事项

1. 确保数据库已正确创建并配置
2. 启动服务时注意端口占用情况
3. 开发环境下的 CORS 配置仅适用于开发测试
4. 生产环境建议配置全局 CORS 策略或使用反向代理
5. Swagger 功能可在解决兼容性问题后重新启用

## 项目功能

- 用户管理（增删改查）
- RESTful API 设计
- 数据持久化存储
- 前后端分离架构