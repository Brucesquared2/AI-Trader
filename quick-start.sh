#!/bin/bash

# ==================================================
# AI-Trader Quick Start Script
# ==================================================
# Automated setup for Docker-based AI trading
# ==================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}"
echo "=================================================="
echo "   🚀 AI-Trader Quick Start"
echo "=================================================="
echo -e "${NC}"

# Check if Docker is installed
echo -e "${YELLOW}Checking dependencies...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker is not installed${NC}"
    echo "Please install Docker: https://docs.docker.com/get-docker/"
    exit 1
fi

if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo -e "${RED}✗ Docker Compose is not installed${NC}"
    echo "Please install Docker Compose: https://docs.docker.com/compose/install/"
    exit 1
fi

echo -e "${GREEN}✓ Docker installed${NC}"

# Check if .env exists
if [ ! -f .env ]; then
    echo ""
    echo -e "${YELLOW}Creating .env file...${NC}"
    cp .env.example .env
    echo -e "${GREEN}✓ .env file created${NC}"
    echo ""
    echo -e "${RED}⚠️  ACTION REQUIRED:${NC}"
    echo "Please edit .env file and add your API keys:"
    echo "  - ALPHAADVANTAGE_API_KEY (get at: https://www.alphavantage.co/support/#api-key)"
    echo "  - JINA_API_KEY (get at: https://jina.ai/)"
    echo ""
    read -p "Press Enter after you've added your API keys..."
else
    echo -e "${GREEN}✓ .env file exists${NC}"
fi

# Validate .env has required keys
echo ""
echo -e "${YELLOW}Validating configuration...${NC}"
if ! grep -q "ALPHAADVANTAGE_API_KEY=.\+" .env || ! grep -q "JINA_API_KEY=.\+" .env; then
    echo -e "${RED}✗ API keys not configured in .env${NC}"
    echo "Please add your API keys to the .env file"
    exit 1
fi
echo -e "${GREEN}✓ Configuration valid${NC}"

# Check system resources
echo ""
echo -e "${YELLOW}Checking system resources...${NC}"
AVAILABLE_RAM=$(free -m | awk 'NR==2{print $7}')
if [ "$AVAILABLE_RAM" -lt 2000 ]; then
    echo -e "${YELLOW}⚠️  Warning: Low available RAM (${AVAILABLE_RAM}MB)${NC}"
    echo "Recommended: 4GB+ for best performance"
    read -p "Continue anyway? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
else
    echo -e "${GREEN}✓ Sufficient RAM available (${AVAILABLE_RAM}MB)${NC}"
fi

# Stop any existing containers
echo ""
echo -e "${YELLOW}Stopping any existing containers...${NC}"
docker-compose down 2>/dev/null || true
echo -e "${GREEN}✓ Ready for fresh start${NC}"

# Build and start services
echo ""
echo -e "${BLUE}"
echo "=================================================="
echo "   🐳 Starting AI-Trader Services"
echo "=================================================="
echo -e "${NC}"
echo ""
echo "This will:"
echo "  1. Build AI-Trader container"
echo "  2. Start Ollama service"
echo "  3. Download Qwen2.5:3b model (~2GB)"
echo "  4. Launch trading application"
echo ""
echo -e "${YELLOW}⏱️  First-time setup takes 5-10 minutes...${NC}"
echo ""

docker-compose up -d --build

echo ""
echo -e "${YELLOW}Waiting for services to start...${NC}"
sleep 5

# Monitor initialization
echo ""
echo -e "${BLUE}Monitoring initialization progress...${NC}"
echo "(This will show the model download progress)"
echo ""
docker-compose logs -f ollama-init &
LOGS_PID=$!

# Wait for init to complete (max 10 minutes)
TIMEOUT=600
ELAPSED=0
while [ $ELAPSED -lt $TIMEOUT ]; do
    if docker-compose ps ollama-init 2>/dev/null | grep -q "Exit 0"; then
        kill $LOGS_PID 2>/dev/null || true
        echo ""
        echo -e "${GREEN}✓ Model initialization complete!${NC}"
        break
    fi
    sleep 5
    ELAPSED=$((ELAPSED + 5))
done

if [ $ELAPSED -ge $TIMEOUT ]; then
    kill $LOGS_PID 2>/dev/null || true
    echo ""
    echo -e "${RED}✗ Initialization timeout${NC}"
    echo "Check logs with: docker-compose logs ollama-init"
    exit 1
fi

# Check service health
echo ""
echo -e "${YELLOW}Checking service health...${NC}"
sleep 3

if docker-compose ps | grep -q "ai-trader-ollama.*healthy"; then
    echo -e "${GREEN}✓ Ollama service: healthy${NC}"
else
    echo -e "${RED}✗ Ollama service: not healthy${NC}"
fi

if docker-compose ps | grep -q "ai-trader-app.*Up"; then
    echo -e "${GREEN}✓ AI-Trader app: running${NC}"
else
    echo -e "${YELLOW}⚠️  AI-Trader app: starting...${NC}"
fi

# Final status
echo ""
echo -e "${BLUE}"
echo "=================================================="
echo "   ✅ AI-Trader is Running!"
echo "=================================================="
echo -e "${NC}"
echo ""
echo "🎯 Quick Commands:"
echo ""
echo "  View logs:        docker-compose logs -f ai-trader"
echo "  Stop trading:     docker-compose down"
echo "  Restart:          docker-compose restart"
echo "  Check status:     docker-compose ps"
echo ""
echo "📊 Access Points:"
echo ""
echo "  Ollama API:       http://localhost:11434"
echo "  Trading data:     ./data/agent_data/"
echo "  Application logs: ./logs/"
echo ""
echo "🔧 Test the model:"
echo ""
echo "  docker exec -it ai-trader-ollama ollama run qwen2.5:3b-instruct 'Should I buy AAPL?'"
echo ""
echo -e "${GREEN}Happy Trading! 🚀${NC}"
echo ""
echo -e "${YELLOW}View live logs with: docker-compose logs -f${NC}"
echo ""
