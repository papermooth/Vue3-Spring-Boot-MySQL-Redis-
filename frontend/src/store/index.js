import { createStore } from 'vuex'
import axios from 'axios'

export default createStore({
  state: {
    users: [],
    loading: false,
    error: null
  },
  getters: {
    allUsers: state => state.users,
    isLoading: state => state.loading,
    hasError: state => state.error !== null,
    errorMessage: state => state.error
  },
  mutations: {
    setUsers(state, users) {
      state.users = users
    },
    addUser(state, user) {
      state.users.push(user)
    },
    updateUser(state, updatedUser) {
      const index = state.users.findIndex(user => user.id === updatedUser.id)
      if (index !== -1) {
        state.users.splice(index, 1, updatedUser)
      }
    },
    deleteUser(state, userId) {
      state.users = state.users.filter(user => user.id !== userId)
    },
    setLoading(state, loading) {
      state.loading = loading
    },
    setError(state, error) {
      state.error = error
    }
  },
  actions: {
    async fetchUsers({ commit }) {
      commit('setLoading', true)
      commit('setError', null)
      try {
        const response = await axios.get('/users')
        commit('setUsers', response.data)
      } catch (error) {
        commit('setError', '获取用户列表失败')
        console.error('Error fetching users:', error)
      } finally {
        commit('setLoading', false)
      }
    },
    async addNewUser({ commit }, userData) {
      commit('setLoading', true)
      commit('setError', null)
      try {
        const response = await axios.post('/users', userData)
        commit('addUser', response.data)
        return response.data
      } catch (error) {
        commit('setError', '添加用户失败')
        console.error('Error adding user:', error)
        throw error
      } finally {
        commit('setLoading', false)
      }
    },
    async updateExistingUser({ commit }, { id, userData }) {
      commit('setLoading', true)
      commit('setError', null)
      try {
        const response = await axios.put(`/users/${id}`, userData)
        commit('updateUser', response.data)
        return response.data
      } catch (error) {
        commit('setError', '更新用户失败')
        console.error('Error updating user:', error)
        throw error
      } finally {
        commit('setLoading', false)
      }
    },
    async deleteExistingUser({ commit }, userId) {
      commit('setLoading', true)
      commit('setError', null)
      try {
        await axios.delete(`/users/${userId}`)
        commit('deleteUser', userId)
      } catch (error) {
        commit('setError', '删除用户失败')
        console.error('Error deleting user:', error)
        throw error
      } finally {
        commit('setLoading', false)
      }
    }
  },
  modules: {
  }
})