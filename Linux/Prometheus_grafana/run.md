# Prometheus + Grafana 快速启动

## 启动服务

```bash
cd Linux/Prometheus_grafana
docker-compose up -d
```

## 访问地址

- **Grafana**: http://localhost:3000
  - 用户名: `admin`
  - 密码: `admin`

- **Prometheus**: http://localhost:9090

- **Node Exporter**: http://localhost:9100/metrics

## 查看日志

```bash
# 查看所有服务日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f prometheus
docker-compose logs -f grafana
```

## 停止服务

```bash
docker-compose down
```

## 配置 Grafana 数据源

Grafana 已自动配置 Prometheus 数据源，无需手动添加。

如需修改，编辑 `grafana/provisioning/datasources/prometheus.yml`

## 导入 Dashboard

1. 访问 Grafana: http://localhost:3000
2. 点击 **Dashboards** → **Import**
3. 输入 Dashboard ID: `1860` (Node Exporter Full)
4. 选择 **Prometheus** 数据源
5. 点击 **Import**

## 更多信息

查看 [README.md](README.md) 获取完整文档。

