import { createRouter, createWebHistory } from 'vue-router'

const routes = [
  {
    path: '/',
    name: 'Home',
    component: () => import('../views/Home.vue')
  },
  {
    path: '/users',
    name: 'UserList',
    component: () => import('../views/UserList.vue')
  },
  {
    path: '/users/add',
    name: 'AddUser',
    component: () => import('../views/AddUser.vue')
  },
  {
    path: '/users/edit/:id',
    name: 'EditUser',
    component: () => import('../views/EditUser.vue'),
    props: true
  }
]

const router = createRouter({
  history: createWebHistory(process.env.BASE_URL),
  routes
})

export default router