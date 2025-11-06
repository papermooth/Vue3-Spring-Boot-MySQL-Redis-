# Vue3 + Spring Boot + MySQL + Redis 示例项目

这是一个基于 Vue3、Spring Boot、MySQL 和 Redis 的全栈Web应用示例项目。

## 技术栈

### 前端
- Vue 3
- Vue Router 4
- Vuex 4
- Axios

### 后端
- Spring Boot 2.7.x
- Spring Data JPA
- Spring Data Redis
- MySQL
- Redis
- Swagger 3.0

## 功能特性

- 用户管理（增删改查）
- Redis缓存优化
- RESTful API设计
- API文档（Swagger）
- 前后端分离架构

## 项目结构

```
Vue3-Spring-Boot/
├── src/                      # Spring Boot后端源码
│   ├── main/java/com/example/vue3springboot/
│   │   ├── config/           # 配置类
│   │   ├── controller/       # 控制器
│   │   ├── entity/           # 实体类
│   │   ├── repository/       # 数据访问层
│   │   ├── service/          # 业务逻辑层
│   │   └── Vue3SpringBootApplication.java  # 应用主类
│   └── main/resources/       # 资源文件
│       └── application.yml   # 应用配置
├── frontend/                 # Vue3前端项目
│   ├── public/               # 静态资源
│   ├── src/
│   │   ├── assets/           # 资源文件
│   │   ├── components/       # 组件
│   │   ├── views/            # 页面视图
│   │   ├── router/           # 路由配置
│   │   ├── store/            # 状态管理
│   │   ├── App.vue           # 根组件
│   │   └── main.js           # 入口文件
│   └── package.json          # 前端项目配置
├── pom.xml                   # Maven配置
└── README.md                 # 项目说明
```

## 运行前准备

1. 确保已安装以下软件：
   - JDK 1.8+
   - Maven 3.6+
   - Node.js 14+
   - MySQL 8.0+
   - Redis 6.0+

2. 配置MySQL数据库：
   - 创建数据库：`CREATE DATABASE example_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   - 创建用户并授权：`GRANT ALL PRIVILEGES ON example_db.* TO 'root'@'localhost' IDENTIFIED BY 'root';
   - 刷新权限：`FLUSH PRIVILEGES;

3. 确保Redis服务正在运行

## 运行项目

### 后端服务

1. 编译并运行Spring Boot应用：
```bash
cd Vue3-Spring-Boot
mvn clean install
mvn spring-boot:run
```

2. 后端服务启动后，可以访问Swagger文档：
```
http://localhost:8080/swagger-ui/
```

### 前端服务

1. 安装依赖：
```bash
cd Vue3-Spring-Boot/frontend
npm install
```

2. 运行前端开发服务器：
```bash
npm run serve
```

3. 访问前端应用：
```
http://localhost:3000
```

## 项目功能说明

### 用户管理
- 首页：项目介绍和功能入口
- 用户列表：查看所有用户，支持删除用户
- 添加用户：创建新用户
- 编辑用户：修改用户信息

### API接口

| 方法 | 路径 | 描述 |
|------|------|------|
| GET | /api/users | 获取所有用户 |
| GET | /api/users/{id} | 根据ID获取用户 |
| POST | /api/users | 创建新用户 |
| PUT | /api/users/{id} | 更新用户信息 |
| DELETE | /api/users/{id} | 删除用户 |

## 注意事项

1. 本项目仅供学习参考，请勿直接用于生产环境
2. 实际生产环境中应加强安全性，如密码加密、添加权限控制等
3. 数据库连接配置在`application.yml`中，可根据实际情况修改
4. Redis缓存配置在`AppConfig.java`中，缓存过期时间为10分钟

## 许可证

本项目采用MIT许可证 - 详见LICENSE文件