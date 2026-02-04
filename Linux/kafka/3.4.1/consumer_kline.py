#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Kafka Consumer Script for kline topic
使用 admin/admin-secret 账号密码消费 kline topic 的消息
"""

from kafka import KafkaConsumer
from kafka.errors import KafkaError
import json
import sys
import signal

# Kafka 配置
KAFKA_BOOTSTRAP_SERVERS = '127.0.0.1:9092'
KAFKA_TOPIC = 'kline'
KAFKA_USERNAME = 'admin'
KAFKA_PASSWORD = 'admin-secret'

# 全局变量，用于优雅退出
consumer = None
running = True


def signal_handler(sig, frame):
    """处理 Ctrl+C 信号，优雅退出"""
    global running, consumer
    print('\n\n收到退出信号，正在关闭消费者...')
    running = False
    if consumer:
        consumer.close()
    sys.exit(0)


def main():
    """主函数"""
    global consumer, running
    
    # 注册信号处理器
    signal.signal(signal.SIGINT, signal_handler)
    signal.signal(signal.SIGTERM, signal_handler)
    
    try:
        print(f"正在连接到 Kafka: {KAFKA_BOOTSTRAP_SERVERS}")
        print(f"Topic: {KAFKA_TOPIC}")
        print(f"用户名: {KAFKA_USERNAME}")
        print("-" * 60)
        
        # 创建 Kafka Consumer
        consumer = KafkaConsumer(
            KAFKA_TOPIC,
            bootstrap_servers=[KAFKA_BOOTSTRAP_SERVERS],
            security_protocol='SASL_PLAINTEXT',
            sasl_mechanism='PLAIN',
            sasl_plain_username=KAFKA_USERNAME,
            sasl_plain_password=KAFKA_PASSWORD,
            # 从最早的消息开始消费
            auto_offset_reset='earliest',
            # 自动提交 offset
            enable_auto_commit=True,
            # 消费者组 ID
            group_id='kline-consumer-group',
            # 值反序列化器（根据实际消息格式调整）
            value_deserializer=lambda m: m.decode('utf-8') if m else None,
            # 消费者超时时间（毫秒）
            consumer_timeout_ms=10000,
        )
        
        print("✓ 成功连接到 Kafka")
        print("开始消费消息... (按 Ctrl+C 退出)")
        print("=" * 60)
        
        message_count = 0
        
        # 消费消息
        for message in consumer:
            if not running:
                break
                
            message_count += 1
            print(f"\n[消息 #{message_count}]")
            print(f"Topic: {message.topic}")
            print(f"Partition: {message.partition}")
            print(f"Offset: {message.offset}")
            print(f"Timestamp: {message.timestamp}")
            print(f"Key: {message.key.decode('utf-8') if message.key else None}")
            print(f"Value: {message.value}")
            print("-" * 60)
            
            # 如果消息是 JSON 格式，尝试解析
            if message.value:
                try:
                    data = json.loads(message.value)
                    print(f"JSON 内容: {json.dumps(data, indent=2, ensure_ascii=False)}")
                except json.JSONDecodeError:
                    pass  # 不是 JSON 格式，忽略
        
        if message_count == 0:
            print("\n没有收到任何消息（可能是 topic 为空或已消费完）")
        else:
            print(f"\n总共消费了 {message_count} 条消息")
            
    except KafkaError as e:
        print(f"✗ Kafka 错误: {e}", file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f"✗ 发生错误: {e}", file=sys.stderr)
        import traceback
        traceback.print_exc()
        sys.exit(1)
    finally:
        if consumer:
            consumer.close()
        print("\n消费者已关闭")


if __name__ == '__main__':
    main()

