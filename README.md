# 🚀 Redis Cluster (6 Nodes: 3 Masters + 3 Replicas) with Docker Compose

This project sets up a **Redis Cluster (hash-slot based, 6 nodes — 3 masters + 3 replicas)** using **Docker Compose** with **fully automated initialization**.  
It also includes a **RedisInsight** UI for visual monitoring of the cluster state.

---

## 🧩 Key Features

- 6 Redis nodes (3 masters, 3 replicas)
- Automatic cluster bootstrap (`cluster-init` service)
- Redis image (`redis:latest`)
- Password-protected access (`S3cureRedis!2025`)
- RedisInsight UI (port **5540**)
- Persistent volumes (`./data/nodeX`)
- One-command startup (`docker-compose up -d`)

---

## 📂 Project Structure

```
cluster-redis-with-docker/
├── conf/
│   └── redis.conf             # Shared Redis configuration file
├── scripts/
│   └── init-cluster.sh        # One-time cluster creation script
├── docker-compose.yml         # Service definitions
├── data/                      # Node data (auto-created)
└── .gitignore
```

---

## ⚙️ Requirements

- Docker ≥ 24.x  
- Docker Compose ≥ 2.x  
- 8 GB RAM recommended (macOS/Windows)  
- Web browser (for RedisInsight UI)

---

## 🏗️ Setup & Run

### 1️⃣ Start the Project
```bash
docker-compose up -d
```

This command performs the following steps:
1. Starts 6 Redis nodes (ports 7001–7006)  
2. Runs the `cluster-init` service, which automatically:
   - Connects all nodes together  
   - Creates a 3 master + 3 replica cluster using `--cluster-replicas 1`  
   - Bootstraps the password-protected cluster (`S3cureRedis!2025`)  
3. Launches the RedisInsight UI at `http://localhost:5540`.

---

### 2️⃣ View the Cluster in RedisInsight

Open in your browser:  
👉 **http://localhost:5540**

Add a new connection:
```
Host: host.docker.internal
Port: 7001
Password: S3cureRedis!2025
```

RedisInsight will automatically detect all master and replica nodes.

---

## 🔍 Check Cluster Status via CLI

### List Nodes
```bash
docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" cluster nodes
```

### Cluster Info
```bash
docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" cluster info
```

### Slot Distribution
```bash
docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" cluster slots
```

---

## 🧪 Test Scenarios

### 1️⃣ Set & Get a Key
```bash
docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" -c set user:1 "Burak"
docker exec -it redis-node-3 redis-cli -a "S3cureRedis!2025" -c get user:1
```

> The `-c` flag enables **cluster-aware mode** — redis-cli will automatically redirect to the correct node.

---

### 2️⃣ Failover Scenario

#### Stop a Master Node
```bash
docker stop redis-node-1
```

#### Check New Master
```bash
docker exec -it redis-node-2 redis-cli -a "S3cureRedis!2025" cluster nodes
```

A new master will be automatically elected.  
Restart the old one:
```bash
docker start redis-node-1
```
It will rejoin the cluster as a **replica**.

---

## 🧰 Useful Commands

| Purpose | Command |
|----------|----------|
| Cluster status | `docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" cluster info` |
| Node list | `docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" cluster nodes` |
| Slot info | `docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" cluster slots` |
| Key test | `docker exec -it redis-node-1 redis-cli -a "S3cureRedis!2025" -c set mykey test` |
| Stop all containers | `docker-compose down` |
| Clean volumes | `rm -rf data/` |

---

## ⚠️ Notes

- The **cluster initializes automatically** — you do *not* need to manually run `redis-cli --cluster create`.  
- All nodes communicate via `host.docker.internal` (macOS/Windows).  
  - For Linux users, replace with `127.0.0.1` if needed.  
- To reset the cluster completely:
  ```bash
  docker-compose down -v
  rm -rf data/
  docker-compose up -d
  ```
- `init-cluster.sh` runs **only once** (restart: "no").

---

## 🧠 Technical Details

- Redis Cluster divides **16384 hash slots** among the 3 master nodes.  
- Each master manages approximately **5461 slots**.  
- Replica mapping:

| Master | Replica |
|---------|----------|
| redis-node-1 | redis-node-4 |
| redis-node-2 | redis-node-5 |
| redis-node-3 | redis-node-6 |

---

## 🌐 Web Interfaces

| Service | URL | Description |
|----------|-----|-------------|
| RedisInsight | [http://localhost:5540](http://localhost:5540) | Visual dashboard |
| Redis Cluster | `redis-node-1` – `redis-node-6` (ports 7001–7006) | CLI or app connections |

---

## 🧾 License & Credits

This project is provided for educational, development, and testing purposes.  
All content follows the Redis open-source license.

**Author:** Burak  
**Tech Stack:** Redis 7.x, Docker Compose  
**Goal:** Automate and demonstrate a fully functional hash-slot-based Redis Cluster setup.
