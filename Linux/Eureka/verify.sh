#!/bin/bash

# Eureka Server 验证脚本

echo "=== 检查 Eureka Server 状态 ==="
docker-compose ps

echo ""
echo "=== 查看 Eureka Server 日志（最后30行）==="
docker-compose logs --tail=30 eureka-server

echo ""
echo "=== 检查 Eureka Server 健康状态 ==="
curl -s http://localhost:8761 > /dev/null
if [ $? -eq 0 ]; then
    echo "✅ Eureka Server 运行正常"
    echo ""
    echo "=== 访问 Eureka Dashboard ==="
    echo "http://localhost:8761"
    echo ""
    echo "=== 测试 REST API ==="
    echo "获取所有应用:"
    curl -s http://localhost:8761/eureka/apps | head -20
else
    echo "❌ Eureka Server 无法访问，请检查日志"
fi

