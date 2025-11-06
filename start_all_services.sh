#!/bin/bash

# 启动所有服务脚本
# 用途：启动Spring Boot后端服务和Vue前端服务

echo "===================================="
echo "开始启动Vue3+Spring Boot项目服务"
echo "===================================="

# 检查目录
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$script_dir"

# 创建日志目录
mkdir -p logs

# 启动后端服务
echo "正在启动Spring Boot后端服务..."
echo "后端服务日志将输出到: logs/backend.log"
mvn spring-boot:run > logs/backend.log 2>&1 &
BACKEND_PID=$!
echo "后端服务已启动，PID: $BACKEND_PID"

# 等待后端服务启动
echo "等待后端服务初始化..."
sleep 5

# 检查后端服务是否启动成功
if ps -p $BACKEND_PID > /dev/null; then
    echo "后端服务启动成功！"
else
    echo "后端服务启动失败，请查看日志: logs/backend.log"
    exit 1
fi

# 启动前端服务
echo "正在启动Vue前端服务..."
echo "前端服务日志将输出到: logs/frontend.log"
cd frontend
npm run serve > ../logs/frontend.log 2>&1 &
FRONTEND_PID=$!
echo "前端服务已启动，PID: $FRONTEND_PID"
cd "$script_dir"

# 等待前端服务启动
echo "等待前端服务初始化..."
sleep 3

# 检查前端服务是否启动成功
if ps -p $FRONTEND_PID > /dev/null; then
    echo "前端服务启动成功！"
else
    echo "前端服务启动失败，请查看日志: logs/frontend.log"
fi

echo "===================================="
echo "服务启动信息汇总："
echo "- 后端服务运行中 (PID: $BACKEND_PID)"
echo "- 前端服务运行中 (PID: $FRONTEND_PID)"
echo "- 后端API地址: http://localhost:8081/api"
echo "- 前端访问地址: http://localhost:8080"
echo "- 用户列表API: http://localhost:8081/api/users"
echo "===================================="
echo "所有服务启动完成！您可以按 Ctrl+C 退出此提示，但服务将继续在后台运行。"
echo "要停止所有服务，请运行: ./stop_all_services.sh"