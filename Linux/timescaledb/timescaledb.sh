#!/bin/bash

# TimescaleDB 管理脚本
# 用法: ./timescaledb.sh [start|stop|restart|status|logs|psql]

set -e

CONTAINER="timescaledb"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 兼容 docker compose v2 与 docker-compose v1
if docker compose version > /dev/null 2>&1; then
    DC="docker compose"
else
    DC="docker-compose"
fi

check_docker() {
    if ! docker info > /dev/null 2>&1; then
        echo "[错误] Docker daemon 未运行，请先启动 Docker"
        exit 1
    fi
}

wait_healthy() {
    for _ in $(seq 1 60); do
        local state
        state=$(docker inspect --format '{{.State.Health.Status}}' "$CONTAINER" 2>/dev/null || echo "unknown")
        if [ "$state" = "healthy" ]; then
            return 0
        fi
        sleep 2
    done
    echo "[警告] 等待健康检查超时，请执行 $0 logs 查看日志"
    return 1
}

case "$1" in
    start)
        check_docker
        echo "启动 TimescaleDB..."
        $DC up -d
        wait_healthy
        echo "启动完成"
        echo "连接: psql -h 127.0.0.1 -p 5439 -U postgres  (密码: 123456)"
        echo "容器内 psql: $0 psql"
        ;;
    stop)
        check_docker
        echo "停止 TimescaleDB（数据保留在 ./data）..."
        $DC down
        echo "已停止"
        ;;
    restart)
        check_docker
        echo "重启 TimescaleDB..."
        $DC restart
        wait_healthy
        echo "重启完成"
        ;;
    status)
        check_docker
        $DC ps
        echo "---"
        docker exec "$CONTAINER" psql -U postgres -tAc \
            "SELECT 'PostgreSQL ' || current_setting('server_version') || ' | timescaledb ' || extversion FROM pg_extension WHERE extname='timescaledb';"
        ;;
    logs)
        $DC logs -f --tail 100 timescaledb
        ;;
    psql)
        docker exec -it "$CONTAINER" psql -U postgres
        ;;
    *)
        echo "用法: $0 {start|stop|restart|status|logs|psql}"
        echo ""
        echo "  start   启动服务（等待健康检查通过）"
        echo "  stop    停止并删除容器，数据保留在 ./data"
        echo "  restart 重启服务"
        echo "  status  查看容器状态与版本"
        echo "  logs    跟踪查看日志"
        echo "  psql    进入容器内 psql 命令行"
        exit 1
        ;;
esac
