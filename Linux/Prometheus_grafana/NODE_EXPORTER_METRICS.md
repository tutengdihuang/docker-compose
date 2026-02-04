# Node Exporter 采集的指标说明

## 配置说明

当前配置的 Node Exporter 会采集以下系统指标：

### 配置参数

```yaml
command:
  - '--path.procfs=/host/proc'      # 指定 /proc 文件系统路径
  - '--path.sysfs=/host/sys'        # 指定 /sys 文件系统路径
  - '--collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($$|/)'  # 排除系统目录
volumes:
  - /proc:/host/proc:ro             # 挂载主机的 /proc
  - /sys:/host/sys:ro               # 挂载主机的 /sys
  - /:/rootfs:ro                    # 挂载根文件系统（只读）
```

## 主要采集的指标类别

### 1. CPU 指标 (`node_cpu_*`)

- **node_cpu_seconds_total**: CPU 使用时间（按模式和 CPU 核心）
  - 模式：`user`, `system`, `nice`, `idle`, `iowait`, `irq`, `softirq`, `steal`, `guest`
  - 示例：`node_cpu_seconds_total{cpu="0",mode="idle"}`

- **node_cpu_guest_seconds_total**: 虚拟 CPU 时间
- **node_cpu_info**: CPU 信息（型号、频率、核心数等）

**常用查询：**
```promql
# CPU 使用率
100 - (avg by(instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# 各 CPU 核心使用率
irate(node_cpu_seconds_total[5m]) * 100
```

### 2. 内存指标 (`node_memory_*`)

- **node_memory_MemTotal_bytes**: 总内存
- **node_memory_MemAvailable_bytes**: 可用内存
- **node_memory_MemFree_bytes**: 空闲内存
- **node_memory_Buffers_bytes**: 缓冲区内存
- **node_memory_Cached_bytes**: 缓存内存
- **node_memory_SwapTotal_bytes**: 交换区总大小
- **node_memory_SwapFree_bytes**: 交换区空闲大小
- **node_memory_SwapCached_bytes**: 交换区缓存

**常用查询：**
```promql
# 内存使用率
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100

# 内存使用量
node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes
```

### 3. 磁盘指标 (`node_disk_*`, `node_filesystem_*`)

- **node_disk_read_bytes_total**: 磁盘读取字节数
- **node_disk_write_bytes_total**: 磁盘写入字节数
- **node_disk_reads_completed_total**: 完成的读取操作数
- **node_disk_writes_completed_total**: 完成的写入操作数
- **node_disk_io_time_seconds_total**: 磁盘 I/O 时间
- **node_filesystem_size_bytes**: 文件系统总大小
- **node_filesystem_avail_bytes**: 文件系统可用空间
- **node_filesystem_free_bytes**: 文件系统空闲空间
- **node_filesystem_files**: 文件系统中的文件数
- **node_filesystem_files_free**: 文件系统中空闲的文件数

**常用查询：**
```promql
# 磁盘使用率
(1 - (node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"})) * 100

# 磁盘读取速率
rate(node_disk_read_bytes_total[5m])

# 磁盘写入速率
rate(node_disk_write_bytes_total[5m])
```

### 4. 网络指标 (`node_network_*`)

- **node_network_receive_bytes_total**: 接收字节数
- **node_network_transmit_bytes_total**: 发送字节数
- **node_network_receive_packets_total**: 接收数据包数
- **node_network_transmit_packets_total**: 发送数据包数
- **node_network_receive_errs_total**: 接收错误数
- **node_network_transmit_errs_total**: 发送错误数
- **node_network_receive_drop_total**: 接收丢包数
- **node_network_transmit_drop_total**: 发送丢包数
- **node_network_up**: 网络接口状态（1=up, 0=down）

**常用查询：**
```promql
# 网络接收速率
rate(node_network_receive_bytes_total[5m])

# 网络发送速率
rate(node_network_transmit_bytes_total[5m])
```

### 5. 系统负载指标 (`node_load*`)

- **node_load1**: 1 分钟平均负载
- **node_load5**: 5 分钟平均负载
- **node_load15**: 15 分钟平均负载

**常用查询：**
```promql
# 系统负载
node_load1
node_load5
node_load15
```

### 6. 进程指标 (`node_procs_*`)

- **node_procs_running**: 运行中的进程数
- **node_procs_blocked**: 阻塞的进程数
- **node_procs_total**: 总进程数

### 7. 系统信息指标

- **node_boot_time_seconds**: 系统启动时间（Unix 时间戳）
- **node_time_seconds**: 当前系统时间
- **node_timezone_offset_seconds**: 时区偏移
- **node_uname_info**: 系统信息（操作系统、内核版本等）

### 8. 上下文切换指标

- **node_context_switches_total**: 上下文切换总数
- **node_forks_total**: 进程 fork 总数

### 9. 文件描述符指标 (`node_filefd_*`)

- **node_filefd_allocated**: 已分配的文件描述符数
- **node_filefd_maximum**: 最大文件描述符数

**常用查询：**
```promql
# 文件描述符使用率
(node_filefd_allocated / node_filefd_maximum) * 100
```

### 10. 网络连接指标 (`node_netstat_*`, `node_sockstat_*`)

- **node_netstat_Tcp_CurrEstab**: 当前 TCP 连接数
- **node_netstat_Tcp_InSegs**: TCP 接收段数
- **node_netstat_Tcp_OutSegs**: TCP 发送段数
- **node_sockstat_TCP_inuse**: 使用中的 TCP 套接字数
- **node_sockstat_TCP_tw**: TIME_WAIT 状态的 TCP 套接字数

### 11. 其他指标

- **node_arp_entries**: ARP 表条目数
- **node_bonding_***: 网络绑定接口指标
- **node_edac_***: 错误检测和纠正指标
- **node_hwmon_***: 硬件监控指标（温度、电压等）
- **node_ipvs_***: IPVS 负载均衡指标
- **node_textfile_scrape_error**: 文本文件采集错误

## 排除的文件系统

根据配置 `--collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($$|/)`，以下挂载点会被排除：

- `/sys/*` - 系统文件系统
- `/proc/*` - 进程文件系统
- `/dev/*` - 设备文件系统
- `/host/*` - 主机文件系统
- `/etc/*` - 配置文件系统

这样可以避免采集系统虚拟文件系统的指标，只关注实际的数据存储文件系统。

## 查看所有指标

访问 http://localhost:9100/metrics 可以查看所有采集的指标。

## 在 Grafana 中使用

1. 导入 Node Exporter Dashboard（推荐 ID: 1860）
2. 或创建自定义 Dashboard 使用上述 PromQL 查询
3. 常用 Dashboard ID：
   - **1860**: Node Exporter Full
   - **8919**: Node Exporter for Prometheus

## 注意事项

1. **权限要求**: Node Exporter 需要读取 `/proc` 和 `/sys` 文件系统
2. **性能影响**: 采集频率过高可能影响系统性能，建议使用 Prometheus 的 `scrape_interval` 控制
3. **数据保留**: 根据 Prometheus 配置的数据保留时间，历史数据会自动清理

