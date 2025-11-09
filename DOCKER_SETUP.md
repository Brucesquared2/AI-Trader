# 🐳 AI-Trader Docker Setup

**Fast, decisive trading with Qwen2.5:3b-instruct** - optimized for low CPU/RAM systems.

---

## 🚀 Quick Start (3 Commands)

```bash
# 1. Copy environment file
cp .env.example .env

# 2. Add your API keys to .env
nano .env  # or use any text editor

# 3. Start everything
docker-compose up -d
```

**That's it!** The system will:
- Pull Qwen2.5:3b-instruct model (~2GB download)
- Start Ollama service
- Launch AI-Trader application
- Begin autonomous trading

---

## 📋 Requirements

### Minimum System Requirements
- **RAM:** 4GB (6GB recommended)
- **Disk:** 5GB free space
- **CPU:** 2 cores minimum
- **Docker:** 20.10+ with Docker Compose

### Required API Keys
1. **Alpha Vantage** (free): https://www.alphavantage.co/support/#api-key
2. **Jina AI** (free): https://jina.ai/

---

## 🔧 Setup Instructions

### Step 1: Configure Environment

Edit `.env` file and add your API keys:

```bash
ALPHAADVANTAGE_API_KEY=your_alpha_vantage_key_here
JINA_API_KEY=your_jina_api_key_here
```

### Step 2: Start Services

```bash
docker-compose up -d
```

**First-time startup** will take 5-10 minutes to download the model.

### Step 3: Monitor Progress

```bash
# View all logs
docker-compose logs -f

# View only AI-Trader logs
docker-compose logs -f ai-trader

# View only Ollama logs
docker-compose logs -f ollama
```

### Step 4: Check Status

```bash
# Check running containers
docker-compose ps

# Should show:
# - ai-trader-ollama (healthy)
# - ai-trader-app (running)
```

---

## 🎮 Using the System

### Starting Trading

Trading starts automatically when containers launch. The AI will:
1. Analyze NASDAQ 100 stocks
2. Make autonomous buy/sell decisions
3. Log all trades to `./data/agent_data/`

### Viewing Results

```bash
# Check trading logs
ls -la ./data/agent_data/

# View live trading dashboard (if frontend is set up)
# Open: http://localhost:8000
```

### Stopping Trading

```bash
# Stop all services
docker-compose down

# Stop and remove volumes (fresh start)
docker-compose down -v
```

---

## 🛠️ Advanced Configuration

### Using Different Models

Edit `docker-compose.yml` and change the model in `init-model.sh`:

```bash
# For faster decisions (less RAM):
ollama pull qwen2.5:1.5b-instruct  # ~1.5GB RAM

# For better analysis (more RAM):
ollama pull qwen2.5:7b-instruct    # ~6GB RAM
ollama pull llama3.2:7b-instruct   # ~6GB RAM

# For maximum efficiency:
ollama pull phi3:mini              # ~2.5GB RAM
```

Then restart:
```bash
docker-compose restart
```

### Accessing Ollama Directly

```bash
# Test the model
docker exec -it ai-trader-ollama ollama run qwen2.5:3b-instruct "Should I buy AAPL?"

# List installed models
docker exec -it ai-trader-ollama ollama list

# Pull additional models
docker exec -it ai-trader-ollama ollama pull llama3.2:3b-instruct
```

### Resource Optimization

Edit `docker-compose.yml` to tune performance:

```yaml
ollama:
  environment:
    - OLLAMA_NUM_PARALLEL=1          # Processes 1 request at a time
    - OLLAMA_MAX_LOADED_MODELS=1     # Keeps 1 model in memory
    - OLLAMA_MAX_QUEUE=10            # Queue size for requests
```

---

## 📊 Data Persistence

All data is stored in Docker volumes and local directories:

```
./data/               # Trading data (persisted)
  ├── agent_data/     # AI trading logs
  └── daily_prices/   # Stock price data

./logs/               # Application logs (persisted)

ollama-data volume    # Model cache (Docker volume)
```

To backup your trading data:
```bash
tar -czf ai-trader-backup.tar.gz ./data ./logs
```

---

## 🔍 Troubleshooting

### Model Download Fails

```bash
# Check Ollama service health
docker-compose logs ollama

# Manually pull model
docker exec -it ai-trader-ollama ollama pull qwen2.5:3b-instruct
```

### AI-Trader Won't Start

```bash
# Check if .env file exists
cat .env

# Verify API keys are set
docker-compose config

# Restart with fresh logs
docker-compose down && docker-compose up
```

### Out of Memory

```bash
# Use smaller model
docker exec -it ai-trader-ollama ollama pull qwen2.5:1.5b-instruct

# Or stop other containers
docker stop $(docker ps -aq)
docker-compose up -d
```

### Ports Already in Use

Edit `docker-compose.yml` and change port mappings:

```yaml
ports:
  - "11434:11434"  # Change left number (host port)
  - "8000:8000"    # e.g., "9000:8000"
```

---

## 🧪 Testing the Setup

### 1. Check Ollama is Running

```bash
curl http://localhost:11434
# Should return: "Ollama is running"
```

### 2. Test Model Inference

```bash
docker exec -it ai-trader-ollama ollama run qwen2.5:3b-instruct "What is 2+2?"
# Should return: 4
```

### 3. Check Trading Services

```bash
curl http://localhost:8000  # Math service
curl http://localhost:8001  # Search service
curl http://localhost:8002  # Trade service
curl http://localhost:8003  # GetPrice service
```

---

## 📈 Performance Tips

### For Low-RAM Systems (4GB)
- Use `qwen2.5:1.5b-instruct` model
- Set `OLLAMA_MAX_LOADED_MODELS=1`
- Close other applications

### For Better Performance (8GB+)
- Use `qwen2.5:7b-instruct` model
- Increase `AGENT_MAX_STEP=50` in .env
- Enable SSD for Docker volumes

### For Multiple Trading Strategies
Run multiple instances with different ports:

```bash
# Copy and edit docker-compose.yml
cp docker-compose.yml docker-compose-strategy2.yml

# Edit ports in new file, then:
docker-compose -f docker-compose-strategy2.yml up -d
```

---

## 🔄 Updating

```bash
# Pull latest code
git pull

# Rebuild containers
docker-compose build --no-cache

# Restart with new version
docker-compose down
docker-compose up -d
```

---

## 🆘 Getting Help

1. **Check logs first:**
   ```bash
   docker-compose logs -f ai-trader
   ```

2. **Verify configuration:**
   ```bash
   docker-compose config
   ```

3. **Clean slate restart:**
   ```bash
   docker-compose down -v
   rm -rf ./data/agent_data/*
   docker-compose up -d
   ```

---

## 📝 Next Steps

- [ ] Review `./data/agent_data/` for trading logs
- [ ] Monitor performance with `docker stats`
- [ ] Set up the web dashboard (see main README)
- [ ] Experiment with different models
- [ ] Configure custom trading strategies

---

## ⚠️ Important Notes

- **First run:** Model download takes 5-10 minutes
- **Data usage:** ~2GB download for model + stock data
- **Trading:** This is for research/testing only (see disclaimer in main README)
- **Security:** Never commit your `.env` file with real API keys

---

## 🎯 Model Comparison

| Model | RAM | Speed | Decision Quality | Use Case |
|-------|-----|-------|------------------|----------|
| qwen2.5:1.5b | 1.5GB | ⚡⚡⚡ | ⭐⭐⭐ | Low-resource systems |
| **qwen2.5:3b** | 2-3GB | ⚡⚡⚡ | ⭐⭐⭐⭐ | **Recommended default** |
| qwen2.5:7b | 6GB | ⚡⚡ | ⭐⭐⭐⭐⭐ | Better analysis |
| llama3.2:3b | 2-3GB | ⚡⚡⚡ | ⭐⭐⭐⭐ | Alternative choice |
| phi3:mini | 2.5GB | ⚡⚡ | ⭐⭐⭐⭐⭐ | Most efficient |

---

**Ready to trade? Run `docker-compose up -d` and watch the AI work! 🚀**
