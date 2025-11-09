#!/usr/bin/env bash
set -euo pipefail

# Redis container adlarını ve portlarını tanımla
NODES=(
  redis-node-1:7001
  redis-node-2:7002
  redis-node-3:7003
  redis-node-4:7004
  redis-node-5:7005
  redis-node-6:7006
)

echo "⏳ Redis node'ların hazır olmasını bekliyorum..."
sleep 8

echo "🚀 AUTH ile Redis Cluster oluşturuluyor..."
yes yes | redis-cli --cluster create "${NODES[@]}" --cluster-replicas 1 -a "S3cureRedis!2025" || true

echo "✅ Cluster oluşturma işlemi tamamlandı."
