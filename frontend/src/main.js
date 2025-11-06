import { createApp } from 'vue'
import App from './App.vue'
import router from './router'
import store from './store'
import axios from 'axios'

// 配置axios默认地址
axios.defaults.baseURL = 'http://localhost:8081/api'

const app = createApp(App)

app.use(router)
app.use(store)

// 将axios挂载到全局属性
app.config.globalProperties.$axios = axios

app.mount('#app')