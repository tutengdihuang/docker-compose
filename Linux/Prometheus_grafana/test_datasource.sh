#!/bin/bash

# 测试 Grafana 数据源连接脚本

echo "=== 测试 Grafana 数据源连接 ==="
echo ""

echo "1. 检查 Grafana 服务状态"
cd "$(dirname "$0")"
docker-compose ps grafana

echo ""
echo "2. 检查数据源配置"
curl -s -u admin:admin 'http://localhost:3000/api/datasources' 2>&1 | python3 -m json.tool 2>/dev/null || curl -s -u admin:admin 'http://localhost:3000/api/datasources' 2>&1

echo ""
echo "3. 测试从 Grafana 访问 Prometheus"
docker-compose exec grafana curl -s 'http://prometheus:9090/api/v1/query?query=up' 2>&1 | head -5

echo ""
echo "4. 检查 Prometheus 服务状态"
docker-compose ps prometheus

echo ""
echo "=== 测试完成 ==="
echo ""
echo "如果数据源连接有问题，请："
echo "1. 访问 http://localhost:3000"
echo "2. 登录 (admin/admin)"
echo "3. 进入 Configuration -> Data Sources"
echo "4. 点击 Prometheus 数据源"
echo "5. 点击 'Save & Test' 按钮测试连接"

















