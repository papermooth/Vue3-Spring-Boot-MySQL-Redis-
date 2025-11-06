<template>
  <div class="add-user">
    <div class="container">
      <h1>添加用户</h1>
      
      <div class="form-container">
        <form @submit.prevent="handleSubmit">
          <div class="form-group">
            <label for="username">用户名</label>
            <input 
              type="text" 
              id="username" 
              v-model="formData.username" 
              required 
              placeholder="请输入用户名"
            >
          </div>
          
          <div class="form-group">
            <label for="password">密码</label>
            <input 
              type="password" 
              id="password" 
              v-model="formData.password" 
              required 
              placeholder="请输入密码"
            >
          </div>
          
          <div class="form-group">
            <label for="email">邮箱</label>
            <input 
              type="email" 
              id="email" 
              v-model="formData.email" 
              required 
              placeholder="请输入邮箱"
            >
          </div>
          
          <div class="form-actions">
            <button type="submit" class="btn btn-primary" :disabled="loading">
              {{ loading ? '提交中...' : '提交' }}
            </button>
            <router-link to="/users" class="btn btn-secondary">
              取消
            </router-link>
          </div>
        </form>
      </div>
    </div>
  </div>
</template>

<script>
import { mapState, mapActions } from 'vuex'

export default {
  name: 'AddUser',
  data() {
    return {
      formData: {
        username: '',
        password: '',
        email: ''
      }
    }
  },
  computed: {
    ...mapState(['loading'])
  },
  methods: {
    ...mapActions(['addNewUser']),
    
    async handleSubmit() {
      try {
        await this.addNewUser(this.formData)
        alert('用户添加成功')
        this.$router.push('/users')
      } catch (error) {
        if (error.response && error.response.status === 409) {
          alert('用户名已存在')
        } else {
          alert('添加失败，请重试')
        }
      }
    }
  }
}
</script>

<style scoped>
.add-user {
  padding: 20px 0;
}

.container {
  max-width: 600px;
}

h1 {
  color: #333;
  margin-bottom: 30px;
}

.form-container {
  background: white;
  padding: 30px;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.form-group {
  margin-bottom: 20px;
}

.form-group label {
  display: block;
  margin-bottom: 8px;
  font-weight: 500;
  color: #333;
}

.form-group input {
  width: 100%;
  padding: 10px 12px;
  border: 1px solid #ddd;
  border-radius: 4px;
  font-size: 14px;
}

.form-group input:focus {
  outline: none;
  border-color: #42b983;
}

.form-actions {
  display: flex;
  gap: 15px;
  margin-top: 30px;
}

.form-actions button:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}
</style>