# Prometheus + Grafana 监控方案

## 📋 概述

本项目提供了一个完整的 Prometheus + Grafana 监控解决方案，包含：

- **Prometheus**: 监控数据收集和存储
- **Node Exporter**: Linux 系统指标采集
- **Grafana**: 数据可视化和仪表板

## 🚀 快速开始

### 启动服务

```bash
cd Linux/Prometheus_grafana
docker-compose up -d
```

### 访问地址

- **Grafana**: http://localhost:3000
  - 默认用户名: `admin`
  - 默认密码: `admin`
  
- **Prometheus**: http://localhost:9090

- **Node Exporter**: http://localhost:9100/metrics

## 📁 项目结构

```
Linux/Prometheus_grafana/
├── docker-compose.yml              # Docker Compose 配置文件
├── prometheus/
│   ├── prometheus.yml              # Prometheus 主配置文件
│   └── alert.rules.yml             # 告警规则配置
├── grafana/
│   ├── provisioning/
│   │   ├── datasources/
│   │   │   └── prometheus.yml      # Grafana 数据源自动配置
│   │   └── dashboards/
│   │       └── default.yml         # Dashboard 自动配置
│   └── dashboards/                 # 自定义 Dashboard 目录
└── README.md                       # 本文档
```

## 🔧 配置说明

### Prometheus 配置

编辑 `prometheus/prometheus.yml` 来添加或修改监控目标：

```yaml
scrape_configs:
  # 添加新的监控目标
  - job_name: 'my-service'
    static_configs:
      - targets: ['service-host:port']
        labels:
          service: 'my-service'
```

### Grafana 数据源

Grafana 会自动配置 Prometheus 数据源，无需手动添加。

如果需要修改数据源配置，编辑 `grafana/provisioning/datasources/prometheus.yml`。

### 告警规则

编辑 `prometheus/alert.rules.yml` 来添加或修改告警规则。

## 📊 使用 Grafana

### 1. 登录 Grafana

访问 http://localhost:3000，使用默认账号密码登录：
- 用户名: `admin`
- 密码: `admin`

首次登录会提示修改密码。

### 2. 查看数据源

1. 点击左侧菜单 **Configuration** → **Data sources**
2. 应该能看到 **Prometheus** 数据源已自动配置
3. 点击 **Prometheus** 可以测试连接

### 3. 导入 Dashboard

#### 方法一：从 Grafana 官方导入

1. 点击左侧菜单 **Dashboards** → **Import**
2. 输入 Dashboard ID（例如：1860 是 Node Exporter 的 Dashboard）
3. 选择 **Prometheus** 数据源
4. 点击 **Import**

#### 推荐的 Dashboard ID：

- **Node Exporter Full**: `1860`
- **Node Exporter for Prometheus**: `8919`
- **Prometheus Stats**: `2`

#### 方法二：使用自定义 Dashboard

将 JSON 格式的 Dashboard 文件放到 `grafana/dashboards/` 目录，Grafana 会自动加载。

### 4. 创建自定义 Dashboard

1. 点击左侧菜单 **Dashboards** → **New** → **New Dashboard**
2. 点击 **Add visualization**
3. 选择 **Prometheus** 数据源
4. 输入 PromQL 查询语句，例如：
   - CPU 使用率: `100 - (avg by(instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)`
   - 内存使用率: `(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100`
   - 磁盘使用率: `(1 - (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"})) * 100`

## 📈 常用 PromQL 查询

### CPU 相关

```promql
# CPU 使用率
100 - (avg by(instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# CPU 核心数
count(node_cpu_seconds_total{mode="idle"}) by (instance)

# 各 CPU 模式使用率
irate(node_cpu_seconds_total[5m]) * 100
```

### 内存相关

```promql
# 内存总量
node_memory_MemTotal_bytes

# 可用内存
node_memory_MemAvailable_bytes

# 内存使用率
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100

# 内存使用量
node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes
```

### 磁盘相关

```promql
# 磁盘使用率
(1 - (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"})) * 100

# 磁盘可用空间
node_filesystem_avail_bytes{mountpoint="/"}

# 磁盘总空间
node_filesystem_size_bytes{mountpoint="/"}
```

### 网络相关

```promql
# 网络接收速率
rate(node_network_receive_bytes_total[5m])

# 网络发送速率
rate(node_network_transmit_bytes_total[5m])
```

### 系统负载

```promql
# 1分钟负载
node_load1

# 5分钟负载
node_load5

# 15分钟负载
node_load15
```

## 🔔 告警配置

### 查看告警规则

访问 Prometheus: http://localhost:9090/alerts

### 配置告警通知

如果需要配置告警通知（如邮件、钉钉、企业微信等），需要：

1. 安装 Alertmanager
2. 在 Prometheus 中配置 Alertmanager 地址
3. 在 Alertmanager 中配置通知渠道

## 🛠️ 管理命令

### 启动服务

```bash
docker-compose up -d
```

### 停止服务

```bash
docker-compose down
```

### 查看日志

```bash
# 查看所有服务日志
docker-compose logs -f

# 查看特定服务日志
docker-compose logs -f prometheus
docker-compose logs -f grafana
docker-compose logs -f node-exporter
```

### 重启服务

```bash
# 重启所有服务
docker-compose restart

# 重启特定服务
docker-compose restart prometheus
docker-compose restart grafana
```

### 查看服务状态

```bash
docker-compose ps
```

## 🔍 验证服务

### 检查 Prometheus

```bash
# 检查 Prometheus 是否就绪
curl http://localhost:9090/-/ready

# 检查 Prometheus 健康状态
curl http://localhost:9090/-/healthy

# 查询指标
curl 'http://localhost:9090/api/v1/query?query=up'
```

### 检查 Node Exporter

```bash
# 查看指标
curl http://localhost:9100/metrics | head -20
```

### 检查 Grafana

```bash
# 检查 Grafana 健康状态
curl http://localhost:3000/api/health
```

## 📝 添加新的监控目标

### 1. 修改 Prometheus 配置

编辑 `prometheus/prometheus.yml`，在 `scrape_configs` 中添加新的 job：

```yaml
scrape_configs:
  - job_name: 'my-application'
    static_configs:
      - targets: ['app-host:8080']
        labels:
          application: 'my-app'
          environment: 'production'
```

### 2. 重新加载配置

```bash
# 方法一：使用 Prometheus 的 reload API
curl -X POST http://localhost:9090/-/reload

# 方法二：重启 Prometheus 容器
docker-compose restart prometheus
```

### 3. 在 Grafana 中查看

1. 访问 Grafana: http://localhost:3000
2. 点击 **Explore**
3. 选择 **Prometheus** 数据源
4. 输入查询语句查看新添加的指标

## 🐛 故障排查

### Prometheus 无法启动

```bash
# 查看 Prometheus 日志
docker-compose logs prometheus

# 检查配置文件语法
docker-compose exec prometheus promtool check config /etc/prometheus/prometheus.yml
```

### Grafana 无法连接 Prometheus

1. 检查 Prometheus 是否正常运行
2. 检查网络连接：`docker-compose exec grafana ping prometheus`
3. 检查数据源配置：`grafana/provisioning/datasources/prometheus.yml`

### Node Exporter 无数据

```bash
# 检查 Node Exporter 是否运行
docker-compose ps node-exporter

# 查看 Node Exporter 日志
docker-compose logs node-exporter

# 手动访问指标端点
curl http://localhost:9100/metrics
```

## 📚 参考资源

- **Prometheus 官方文档**: https://prometheus.io/docs/
- **Grafana 官方文档**: https://grafana.com/docs/
- **PromQL 查询语言**: https://prometheus.io/docs/prometheus/latest/querying/basics/
- **Grafana Dashboard 市场**: https://grafana.com/grafana/dashboards/

## 🎯 下一步

1. **导入 Dashboard**: 从 Grafana 官方导入 Node Exporter Dashboard (ID: 1860)
2. **配置告警**: 根据需要修改 `prometheus/alert.rules.yml`
3. **添加应用监控**: 在 `prometheus/prometheus.yml` 中添加应用监控配置
4. **自定义 Dashboard**: 创建适合自己需求的 Dashboard

---

**📝 最后更新**: 2025-11-27
**🔧 维护者**: 系统管理团队

