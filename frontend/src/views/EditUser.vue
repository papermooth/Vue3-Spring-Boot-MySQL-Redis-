<template>
  <div class="edit-user">
    <div class="container">
      <h1>编辑用户</h1>
      
      <div v-if="loading" class="loading">
        <p>加载中...</p>
      </div>
      
      <div v-else-if="error" class="error">
        <p>{{ error }}</p>
        <router-link to="/users" class="btn btn-secondary">返回用户列表</router-link>
      </div>
      
      <div v-else class="form-container">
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
            <button type="submit" class="btn btn-primary" :disabled="submitting">
              {{ submitting ? '提交中...' : '保存' }}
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
import axios from 'axios'
import { mapState, mapActions } from 'vuex'

export default {
  name: 'EditUser',
  props: {
    id: {
      type: String,
      required: true
    }
  },
  data() {
    return {
      formData: {
        username: '',
        password: '',
        email: ''
      },
      loading: true,
      error: null,
      submitting: false
    }
  },
  computed: {
    ...mapState(['users'])
  },
  created() {
    this.fetchUserDetails()
  },
  methods: {
    ...mapActions(['updateExistingUser']),
    
    async fetchUserDetails() {
      try {
        // 先从store中查找用户，如果没有则从API获取
        const userFromStore = this.users.find(u => u.id === parseInt(this.id))
        if (userFromStore) {
          this.formData = {
            username: userFromStore.username,
            password: userFromStore.password, // 实际应用中应该不返回密码
            email: userFromStore.email
          }
        } else {
          const response = await axios.get(`/users/${this.id}`)
          const user = response.data
          this.formData = {
            username: user.username,
            password: user.password,
            email: user.email
          }
        }
        this.loading = false
      } catch (error) {
        this.error = '加载用户信息失败'
        this.loading = false
        console.error('Error fetching user details:', error)
      }
    },
    
    async handleSubmit() {
      this.submitting = true
      try {
        await this.updateExistingUser({ id: this.id, userData: this.formData })
        alert('用户更新成功')
        this.$router.push('/users')
      } catch (error) {
        alert('更新失败，请重试')
      } finally {
        this.submitting = false
      }
    }
  }
}
</script>

<style scoped>
.edit-user {
  padding: 20px 0;
}

.container {
  max-width: 600px;
}

h1 {
  color: #333;
  margin-bottom: 30px;
}

.loading, .error {
  text-align: center;
  padding: 50px 0;
  color: #666;
}

.error {
  color: #ff6b6b;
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