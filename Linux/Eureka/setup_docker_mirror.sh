#!/bin/bash

# Docker 镜像加速器配置脚本
# 适用于 macOS Docker Desktop

echo "=== 配置 Docker 镜像加速器 ==="

# Docker Desktop 配置文件路径
DOCKER_CONFIG_FILE="$HOME/Library/Group Containers/group.com.docker/settings.json"

if [ ! -f "$DOCKER_CONFIG_FILE" ]; then
    echo "❌ 未找到 Docker Desktop 配置文件"
    echo "请先启动 Docker Desktop，然后重新运行此脚本"
    exit 1
fi

echo "📝 当前配置文件: $DOCKER_CONFIG_FILE"
echo ""
echo "请按照以下步骤手动配置："
echo ""
echo "1. 打开 Docker Desktop"
echo "2. 点击右上角设置图标 (Settings/Preferences)"
echo "3. 选择 'Docker Engine'"
echo "4. 在 JSON 配置中添加以下内容："
echo ""
cat << 'EOF'
{
  "registry-mirrors": [
    "https://docker.mirrors.ustc.edu.cn",
    "https://hub-mirror.c.163.com",
    "https://mirror.baidubce.com",
    "https://ccr.ccs.tencentyun.com"
  ]
}
EOF
echo ""
echo "5. 点击 'Apply & Restart'"
echo ""
echo "配置完成后，运行以下命令启动 Eureka Server："
echo "  cd Linux/Eureka"
echo "  docker-compose up -d"

