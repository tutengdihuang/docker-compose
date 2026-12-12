### Redis（单机，非 Cluster）

`redis.conf` 中 `cluster-enabled no`，无需槽位初始化；宿主机连接 `127.0.0.1:6379`，密码 `123456`。

```shell
# 当前目录下所有文件赋予权限(读、写、执行)（按需）
chmod -R 777 ./redis
# 启动
docker compose -f docker-compose-redis.yml -p redis up -d
```

###### 连接 redis

```shell
# 容器内
docker exec -it redis redis-cli -a 123456

# 宿主机（需本机已安装 redis-cli）
redis-cli -h 127.0.0.1 -p 6379 -a 123456 ping
```

若曾以集群模式跑过，数据目录里可能有 `nodes-*.conf`；改单机后一般可忽略，异常时可清空 `./redis/data` 后重新 `up`。
