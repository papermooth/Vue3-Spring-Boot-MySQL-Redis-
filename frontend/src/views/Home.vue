<template>
  <div class="home">
    <div class="container">
      <h1>欢迎使用 Vue3 + Spring Boot 示例项目</h1>
      <p>这是一个基于 Vue3、Spring Boot、MySQL 和 Redis 的全栈项目示例</p>
      
      <div class="features">
        <div class="feature-card">
          <h3>技术栈</h3>
          <ul>
            <li>前端：Vue3 + Vue Router + Vuex + Axios</li>
            <li>后端：Spring Boot 2.7 + Spring Data JPA</li>
            <li>数据库：MySQL</li>
            <li>缓存：Redis</li>
          </ul>
        </div>
        
        <div class="feature-card">
          <h3>功能特性</h3>
          <ul>
            <li>用户管理（增删改查）</li>
            <li>数据缓存优化</li>
            <li>RESTful API设计</li>
            <li>API文档（Swagger）</li>
          </ul>
        </div>
      </div>
      
      <div class="action-buttons">
        <router-link to="/users" class="btn btn-primary">
          查看用户列表
        </router-link>
      </div>
    </div>
  </div>
</template>

<script>
export default {
  name: 'Home'
}
</script>

<style scoped>
.home {
  padding: 40px 0;
}

.container {
  text-align: center;
}

h1 {
  color: #333;
  margin-bottom: 20px;
  font-size: 2.5em;
}

p {
  color: #666;
  font-size: 1.2em;
  margin-bottom: 40px;
}

.features {
  display: flex;
  justify-content: center;
  gap: 30px;
  margin-bottom: 50px;
}

.feature-card {
  background: white;
  padding: 30px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  flex: 0 0 400px;
  text-align: left;
}

.feature-card h3 {
  color: #42b983;
  margin-bottom: 15px;
  font-size: 1.5em;
}

.feature-card ul {
  list-style: none;
  padding: 0;
}

.feature-card li {
  padding: 8px 0;
  border-bottom: 1px solid #f0f0f0;
}

.feature-card li:last-child {
  border-bottom: none;
}

.action-buttons {
  margin-top: 30px;
}

.btn {
  font-size: 1.1em;
  padding: 12px 24px;
}
</style>