#!/bin/bash

# Eureka Server 启动和验证脚本

set -e

echo "=== 启动 Eureka Server ==="
cd "$(dirname "$0")"
docker-compose up -d

echo ""
echo "等待 Eureka Server 启动（约 30-40 秒）..."
sleep 40

echo ""
echo "=== 检查容器状态 ==="
docker-compose ps

echo ""
echo "=== 查看容器健康状态 ==="
docker inspect eureka-server --format='{{.State.Status}} - {{.State.Health.Status}}' 2>/dev/null || docker inspect eureka-server --format='{{.State.Status}}'

echo ""
echo "=== 查看 Eureka Server 日志（最后30行）==="
docker-compose logs --tail=30 eureka-server

echo ""
echo "=== 验证 Eureka Server 访问 ==="
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8761 2>/dev/null || echo "000")

if [ "$HTTP_CODE" = "200" ]; then
    echo "✅ Eureka Server 运行正常 (HTTP $HTTP_CODE)"
    echo ""
    echo "=== Eureka Dashboard ==="
    echo "访问地址: http://localhost:8761"
    echo ""
    echo "=== 测试 REST API ==="
    echo "获取所有应用:"
    curl -s http://localhost:8761/eureka/apps 2>/dev/null | head -10 || echo "REST API 响应中..."
else
    echo "⚠️  Eureka Server 尚未完全就绪 (HTTP $HTTP_CODE)"
    echo "请稍候片刻，然后访问: http://localhost:8761"
    echo ""
    echo "查看实时日志: docker-compose logs -f eureka-server"
fi

echo ""
echo "=== 验证完成 ==="

