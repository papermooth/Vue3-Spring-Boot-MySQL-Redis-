#!/bin/bash

# 停止所有服务脚本
# 用途：查找并终止与Vue3+Spring Boot项目相关的所有进程

echo "===================================="
echo "开始停止Vue3+Spring Boot项目服务"
echo "===================================="

# 查找并终止Java进程（Spring Boot后端服务）
echo "正在查找Java进程..."
JAVA_PIDS=$(ps aux | grep java | grep -E "spring-boot|Vue3SpringBootApplication" | grep -v grep | awk '{print $2}')

if [ ! -z "$JAVA_PIDS" ]; then
    echo "找到以下Java进程："
    ps aux | grep java | grep -E "spring-boot|Vue3SpringBootApplication" | grep -v grep
    echo ""
    echo "正在终止Java进程..."
    for pid in $JAVA_PIDS; do
        echo "终止Java进程: $pid"
        kill -9 $pid 2>/dev/null || echo "进程 $pid 已不存在或无法终止"
    done
    echo "Java进程已全部终止！"
else
    echo "未找到运行中的Java进程。"
fi

# 查找并终止npm进程（Vue前端服务）
echo ""
echo "正在查找npm进程..."
NPM_PIDS=$(ps aux | grep npm | grep -E "npm run serve|node_modules" | grep -v grep | awk '{print $2}')

if [ ! -z "$NPM_PIDS" ]; then
    echo "找到以下npm进程："
    ps aux | grep npm | grep -E "npm run serve|node_modules" | grep -v grep
    echo ""
    echo "正在终止npm进程..."
    for pid in $NPM_PIDS; do
        echo "终止npm进程: $pid"
        kill -9 $pid 2>/dev/null || echo "进程 $pid 已不存在或无法终止"
    done
    echo "npm进程已全部终止！"
else
    echo "未找到运行中的npm进程。"
fi

# 检查是否还有相关进程运行
echo ""
echo "正在验证所有进程是否已停止..."
remaining_java=$(ps aux | grep java | grep -E "spring-boot|Vue3SpringBootApplication" | grep -v grep | awk '{print $2}')
remaining_npm=$(ps aux | grep npm | grep -E "npm run serve|node_modules" | grep -v grep | awk '{print $2}')

if [ -z "$remaining_java" ] && [ -z "$remaining_npm" ]; then
    echo "===================================="
    echo "✅ 所有服务进程已成功终止！"
    echo "===================================="
else
    echo "===================================="
    echo "❌ 仍有进程在运行："
    if [ ! -z "$remaining_java" ]; then
        echo "Java进程: $remaining_java"
    fi
    if [ ! -z "$remaining_npm" ]; then
        echo "npm进程: $remaining_npm"
    fi
    echo "===================================="
    echo "请手动检查并终止剩余进程。"
fi