# Grafana 数据源验证和故障排查

## 当前状态

✅ **数据源已自动配置**
- 数据源名称: Prometheus
- URL: http://prometheus:9090
- 状态: 已插入到 Grafana (UID: PBFA97CFB590B2093)

✅ **网络连接正常**
- Grafana 可以 ping 通 Prometheus
- Grafana 可以访问 Prometheus API

## 验证步骤

### 1. 在 Grafana UI 中验证数据源

1. 访问 http://localhost:3000
2. 登录 (用户名: `admin`, 密码: `admin`)
3. 进入 **Configuration** → **Data Sources**
4. 点击 **Prometheus** 数据源
5. 点击 **Save & Test** 按钮
6. 应该看到绿色的 "Data source is working" 提示

### 2. 测试查询数据

1. 进入 **Explore** 页面
2. 选择 **Prometheus** 数据源（左上角）
3. 输入查询语句：`up`
4. 点击 **Run query**
5. 应该能看到查询结果

### 3. 创建测试 Dashboard

1. 进入 **Dashboards** → **New** → **New Dashboard**
2. 点击 **Add visualization**
3. 选择 **Prometheus** 数据源
4. 输入查询：`up`
5. 点击 **Run query**
6. 应该能看到图表

## 常见问题排查

### 问题 1: 数据源显示 "Connection refused"

**解决方案：**
- 检查 Prometheus 是否运行：`docker-compose ps prometheus`
- 检查网络连接：`docker-compose exec grafana ping prometheus`
- 重启服务：`docker-compose restart grafana prometheus`

### 问题 2: 查询返回 "No data"

**可能原因：**
- Prometheus 还没有收集到数据
- 查询语句不正确
- 时间范围设置不对

**解决方案：**
- 检查 Prometheus 是否有数据：访问 http://localhost:9090
- 在 Prometheus 中测试查询：`up`
- 调整 Grafana 的时间范围（右上角）

### 问题 3: 数据源配置丢失

**解决方案：**
- 检查配置文件：`cat grafana/provisioning/datasources/prometheus.yml`
- 重启 Grafana：`docker-compose restart grafana`
- 查看日志：`docker-compose logs grafana | grep datasource`

## 手动测试连接

```bash
# 从 Grafana 容器测试 Prometheus 连接
docker-compose exec grafana curl -s 'http://prometheus:9090/api/v1/query?query=up'

# 应该返回 JSON 格式的查询结果
```

## 如果仍然无法连接

1. **检查防火墙/网络设置**
2. **查看详细日志**：`docker-compose logs grafana prometheus`
3. **重新创建数据源**：在 Grafana UI 中手动添加数据源
   - URL: `http://prometheus:9090`
   - Access: `Server (default)`

















