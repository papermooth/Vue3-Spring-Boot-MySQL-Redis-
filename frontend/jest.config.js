// Jest 配置文件
// 用于前端单元测试和覆盖率报告生成

module.exports = {
  preset: '@vue/cli-plugin-unit-jest',
  transform: {
    '^.+\.vue$': 'vue-jest',
    '^.+\.jsx?$': 'babel-jest'
  },
  collectCoverage: true,
  collectCoverageFrom: [
    'src/**/*.{js,vue}',
    '!src/main.js',
    '!**/node_modules/**',
    '!**/dist/**'
  ],
  coverageDirectory: 'coverage',
  coverageReporters: ['lcov', 'text-summary'],
  moduleNameMapper: {
    '^@/(.*)$': '<rootDir>/src/$1'
  },
  testMatch: [
    '**/__tests__/**/*.(js|jsx|ts|tsx)|**/*.test.(js|jsx|ts|tsx)'  
  ],
  testEnvironment: 'jsdom'
}