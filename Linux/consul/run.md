# Consul

服务发现和配置管理工具

当前 `docker-compose.yml` 默认：Consul 数据使用 **Docker 命名卷 `consul_data`**（数据在 Docker 虚拟机磁盘内，可减少 Mac 外置盘绑定目录写 `raft.db` 时的 **I/O error**）；**桥接网络 + 端口映射**。Web UI：`http://127.0.0.1:8500`。若要在 Linux 上使用 NAS 或宿主机目录，把 `consul_data:/consul/data` 改回 `./consul_data` 或 `/mnt/...`（见下文）。

## SMB 挂载配置指南

1. 备份和配置步骤

```shell
# 备份 fstab 文件
sudo cp /etc/fstab /etc/fstab.backup

# 编辑 fstab 文件，添加新的挂载配置
sudo bash -c 'cat >> /etc/fstab << EOF

# Consul data mount
//192.168.1.200/mk_data /mnt/mk_data cifs _netdev,credentials=/home/allen/.smbcredentials,uid=999,gid=999,file_mode=0700,dir_mode=0700,soft,nounix,serverino,mapposix,noperm,cache=strict,rsize=4194304,wsize=4194304,bsize=1048576,retrans=1,echo_interval=60,actimeo=1,closetimeo=1 0 0
EOF'
```

2. 应用配置

```shell
# 卸载现有挂载
sudo umount /mnt/mk_data

# 重新挂载
sudo mount -a

# 验证挂载状态
mount | grep mk_data

# 检查目录权限
ls -la /mnt/mk_data/database/consul_data
```

3. 预期输出

```shell
//192.168.1.200/mk_data on /mnt/mk_data type cifs (rw,relatime,vers=3.1.1,cache=strict,username=admin,uid=999,forceuid,gid=999,forcegid,addr=192.168.1.200,file_mode=0700,dir_mode=0700,soft,nounix,serverino,mapposix,noperm,rsize=4194304,wsize=4194304,bsize=1048576,retrans=1,echo_interval=60,actimeo=1,closetimeo=1)
```

4. 检查挂载权限

```shell
ls -la /mnt/mk_data/database/consul_data

drwx------ 2 999 docker 0 Mar 5 01:25 .
drwx------ 2 999 docker 0 Mar 5 01:51 ..
```

## 运行说明

### 1. 数据目录（二选一）

**默认（本机 / Docker Desktop）：** 使用 compose 顶层 **`volumes: consul_data`**，无需手动建 `./consul_data`。

**Linux + SMB（NAS）：** 先挂载 `/mnt/mk_data` 后，将 compose 中 `volumes` 改回 `/mnt/mk_data/database/consul_data:/consul/data`，再执行：

```bash
sudo mkdir -p /mnt/mk_data/database/consul_data
sudo chown -R 999:999 /mnt/mk_data/database/consul_data
sudo chmod -R 700 /mnt/mk_data/database/consul_data
```

### 2. 启动服务

```bash
# 启动 Consul
docker compose up -d

# 查看日志
docker logs -f consul
```

### 3. 访问管理界面

Web UI：`http://127.0.0.1:8500`（compose 已映射宿主机 `8500` → 容器）

### 4. 常用操作

```bash
# 查看集群成员
docker exec consul consul members

# 查看集群状态
docker exec consul consul info

# 停止服务
docker compose down
```

## 配置说明

- 端口说明：
  - 8500: HTTP API & Web UI
  - 8600: DNS 服务

- 数据目录：
  - 容器内：`/consul/data`
  - 主机（默认）：Docker 卷 **`consul_data`**（`docker volume inspect consul_consul_data` 查看挂载点）；若使用 SMB，见上文改为 `/mnt/mk_data/database/consul_data`

- 环境变量：
  - `TZ`：时区
  - 使用 `network_mode: host` 且需绑定时，可在 `environment` 中设置 `CONSUL_BIND_INTERFACE` 等（接口名须与宿主机一致）

## 注意事项

1. 确保数据目录权限正确
2. 首次启动可能需要几秒钟初始化
3. 使用 DNS 功能需要配置本地 DNS 解析
