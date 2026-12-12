# MinIO 单机部署

使用阿里云个人镜像仓库中的 `zsycloud/minio` 镜像，单机独立部署 MinIO 对象存储服务。

## 环境准备

```shell
# 安装 docker 与 docker-compose
# 拉取镜像
docker pull crpi-o82eqxfbfsuuxkkd.cn-qingdao.personal.cr.aliyuncs.com/zsycloud/minio:RELEASE.2024-12-18T13-15-44Z
```

## 启动服务

```shell
cd Linux/minio
docker-compose up -d
```

## 访问地址

- S3 API 接口：`http://<服务器IP>:19000`
- Web 控制台：`http://<服务器IP>:9001`

## 默认账号

| 项目   | 值          |
| ------ | ----------- |
| 用户名 | `minioadmin` |
| 密码   | `minioadmin` |

> 生产环境请务必在 `docker-compose.yml` 中修改 `MINIO_ROOT_USER` 与 `MINIO_ROOT_PASSWORD`。

## 常用命令

```shell
# 查看运行状态
docker-compose ps

# 查看日志
docker-compose logs -f minio

# 停止服务
docker-compose down
```

## 说明

- 数据默认持久化到本目录 `./data` 目录。
- 单机（standalone）模式，通过 `command: server /data --console-address ":9001"` 启动。
