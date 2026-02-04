#!/bin/bash

# Redis 集群槽位自动分配脚本
# 用于单机版 Redis 集群模式，自动分配所有 16384 个槽位

REDIS_CLI="redis-cli"
REDIS_PASSWORD="${REDIS_PASSWORD:-123456}"
REDIS_HOST="${REDIS_HOST:-localhost}"
REDIS_PORT="${REDIS_PORT:-6379}"

# 等待 Redis 启动
echo "等待 Redis 启动..."
for i in {1..30}; do
    if $REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD ping > /dev/null 2>&1; then
        echo "Redis 已启动"
        break
    fi
    if [ $i -eq 30 ]; then
        echo "Redis 启动超时"
        exit 1
    fi
    sleep 1
done

# 检查集群状态
CLUSTER_STATE=$($REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD CLUSTER INFO 2>/dev/null | grep "cluster_state" | cut -d: -f2 | tr -d '\r\n ')

if [ "$CLUSTER_STATE" = "ok" ]; then
    # 检查已分配的槽位数量
    SLOTS_ASSIGNED=$($REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD CLUSTER INFO 2>/dev/null | grep "cluster_slots_assigned" | cut -d: -f2 | tr -d '\r\n ')
    
    if [ "$SLOTS_ASSIGNED" = "16384" ]; then
        echo "所有槽位已分配完成 (16384/16384)"
        exit 0
    fi
fi

echo "开始分配集群槽位..."

# 获取节点 ID
NODE_ID=$($REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD CLUSTER MYID 2>/dev/null)

if [ -z "$NODE_ID" ]; then
    echo "无法获取节点 ID，尝试从 CLUSTER NODES 获取..."
    NODE_ID=$($REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD CLUSTER NODES 2>/dev/null | grep "myself" | cut -d' ' -f1)
fi

if [ -z "$NODE_ID" ]; then
    echo "错误: 无法获取节点 ID"
    exit 1
fi

echo "节点 ID: $NODE_ID"

# 分配所有槽位 (0-16383)
ASSIGNED_COUNT=0
FAILED_COUNT=0

for slot in $(seq 0 16383); do
    result=$($REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD CLUSTER ADDSLOTS $slot 2>&1)
    if echo "$result" | grep -q "OK"; then
        ASSIGNED_COUNT=$((ASSIGNED_COUNT + 1))
    elif echo "$result" | grep -q "ERR Slot.*is already busy"; then
        # 槽位已分配，忽略
        ASSIGNED_COUNT=$((ASSIGNED_COUNT + 1))
    else
        FAILED_COUNT=$((FAILED_COUNT + 1))
    fi
    
    # 每分配 1000 个槽位显示一次进度
    if [ $((slot % 1000)) -eq 0 ] && [ $slot -gt 0 ]; then
        echo "已分配槽位: $ASSIGNED_COUNT/16384"
    fi
done

echo "槽位分配完成: 成功 $ASSIGNED_COUNT, 失败 $FAILED_COUNT"

# 验证分配结果
sleep 2
CLUSTER_STATE=$($REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD CLUSTER INFO 2>/dev/null | grep "cluster_state" | cut -d: -f2 | tr -d '\r\n ')
SLOTS_ASSIGNED=$($REDIS_CLI -h $REDIS_HOST -p $REDIS_PORT -a $REDIS_PASSWORD CLUSTER INFO 2>/dev/null | grep "cluster_slots_assigned" | cut -d: -f2 | tr -d '\r\n ')

if [ "$CLUSTER_STATE" = "ok" ] && [ "$SLOTS_ASSIGNED" = "16384" ]; then
    echo "✓ 集群初始化成功: 状态=$CLUSTER_STATE, 槽位=$SLOTS_ASSIGNED/16384"
    exit 0
else
    echo "✗ 集群初始化失败: 状态=$CLUSTER_STATE, 槽位=$SLOTS_ASSIGNED/16384"
    exit 1
fi



