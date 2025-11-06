// 示例前端单元测试
import { mount } from '@vue/test-utils'
import App from '@/App.vue'

describe('App.vue', () => {
  it('renders correctly', () => {
    const wrapper = mount(App)
    expect(wrapper.exists()).toBe(true)
  })
  
  it('should contain proper structure', () => {
    const wrapper = mount(App)
    expect(wrapper.find('router-view').exists()).toBe(true)
  })
})