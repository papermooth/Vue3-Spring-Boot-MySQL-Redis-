<template>
  <div class="user-list">
    <div class="container">
      <div class="header">
        <h1>用户列表</h1>
        <router-link to="/users/add" class="btn btn-primary">
          添加用户
        </router-link>
      </div>
      
      <div v-if="loading" class="loading">
        <p>加载中...</p>
      </div>
      
      <div v-else-if="error" class="error">
        <p>{{ error }}</p>
        <button class="btn btn-secondary" @click="fetchUsers">重试</button>
      </div>
      
      <div v-else-if="users.length === 0" class="empty">
        <p>暂无用户数据</p>
      </div>
      
      <div v-else class="table-container">
        <table class="user-table">
          <thead>
            <tr>
              <th>ID</th>
              <th>用户名</th>
              <th>邮箱</th>
              <th>创建时间</th>
              <th>操作</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="user in users" :key="user.id">
              <td>{{ user.id }}</td>
              <td>{{ user.username }}</td>
              <td>{{ user.email }}</td>
              <td>{{ formatDate(user.createTime) }}</td>
              <td class="actions">
                <router-link :to="`/users/edit/${user.id}`" class="btn btn-secondary btn-sm">
                  编辑
                </router-link>
                <button class="btn btn-danger btn-sm" @click="handleDelete(user.id)">
                  删除
                </button>
              </td>
            </tr>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</template>

<script>
import { mapState, mapGetters, mapActions } from 'vuex'

export default {
  name: 'UserList',
  computed: {
    ...mapState(['users', 'loading', 'error']),
    ...mapGetters(['isLoading', 'hasError', 'errorMessage'])
  },
  created() {
    this.fetchUsers()
  },
  methods: {
    ...mapActions(['fetchUsers', 'deleteExistingUser']),
    
    formatDate(dateString) {
      if (!dateString) return ''
      const date = new Date(dateString)
      return date.toLocaleString('zh-CN', {
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit'
      })
    },
    
    async handleDelete(userId) {
      if (confirm('确定要删除这个用户吗？')) {
        try {
          await this.deleteExistingUser(userId)
          alert('删除成功')
        } catch (error) {
          alert('删除失败，请重试')
        }
      }
    }
  }
}
</script>

<style scoped>
.user-list {
  padding: 20px 0;
}

.container {
  max-width: 1000px;
}

.header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 30px;
}

h1 {
  color: #333;
}

.loading, .error, .empty {
  text-align: center;
  padding: 50px 0;
  color: #666;
}

.error {
  color: #ff6b6b;
}

.table-container {
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
  overflow: hidden;
}

.user-table {
  width: 100%;
  border-collapse: collapse;
}

.user-table th, .user-table td {
  padding: 12px 15px;
  text-align: left;
  border-bottom: 1px solid #f0f0f0;
}

.user-table th {
  background-color: #f5f5f5;
  font-weight: 600;
  color: #333;
}

.user-table tr:hover {
  background-color: #fafafa;
}

.actions {
  display: flex;
  gap: 10px;
}

.btn-sm {
  padding: 6px 12px;
  font-size: 12px;
}
</style>