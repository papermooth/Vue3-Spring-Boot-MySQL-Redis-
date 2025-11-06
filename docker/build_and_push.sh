#!/bin/bash

# Harbor仓库配置
HARBOR_URL="core.harbor.domain:31819"  # 替换为实际的Harbor仓库地址
HARBOR_PROJECT="myproject"      # 替换为实际的Harbor项目名
IMAGE_VERSION="1.0.0"

# 镜像名称
BACKEND_IMAGE="${HARBOR_URL}/${HARBOR_PROJECT}/vue3-springboot-backend:${IMAGE_VERSION}"
FRONTEND_IMAGE="${HARBOR_URL}/${HARBOR_PROJECT}/vue3-springboot-frontend:${IMAGE_VERSION}"

# 构建后端镜像
echo "开始构建后端镜像..."
docker build -t ${BACKEND_IMAGE} -f ../docker/Dockerfile-backend ..
if [ $? -ne 0 ]; then
    echo "后端镜像构建失败！"
    exit 1
fi

# 构建前端镜像
echo "开始构建前端镜像..."
docker build -t ${FRONTEND_IMAGE} -f ../docker/Dockerfile-frontend ..
if [ $? -ne 0 ]; then
    echo "前端镜像构建失败！"
    exit 1
fi

# 登录Harbor仓库
echo "正在登录Harbor仓库..."
docker login ${HARBOR_URL}
if [ $? -ne 0 ]; then
    echo "Harbor登录失败，请检查凭据！"
    exit 1
fi

# 推送后端镜像
echo "正在推送后端镜像到Harbor..."
docker push ${BACKEND_IMAGE}
if [ $? -ne 0 ]; then
    echo "后端镜像推送失败！"
    exit 1
fi

# 推送前端镜像
echo "正在推送前端镜像到Harbor..."
docker push ${FRONTEND_IMAGE}
if [ $? -ne 0 ]; then
    echo "前端镜像推送失败！"
    exit 1
fi

echo "===================================="
echo "🎉 镜像构建和推送完成！"
echo "后端镜像: ${BACKEND_IMAGE}"
echo "前端镜像: ${FRONTEND_IMAGE}"
echo "===================================="

echo "📋 使用说明："
echo "1. 修改docker-compose-harbor.yml中的镜像地址"
echo "2. 运行: docker-compose -f docker-compose-harbor.yml up -d"