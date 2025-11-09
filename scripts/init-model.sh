#!/bin/sh

# ==================================================
# Ollama Model Initialization Script
# ==================================================
# This script pulls the Qwen2.5:3b-instruct model
# for fast, decisive trading decisions
# ==================================================

set -e

echo "=================================================="
echo "AI-Trader Model Initialization"
echo "=================================================="
echo ""

# Wait for Ollama service to be fully ready
echo "Waiting for Ollama service to be ready..."
sleep 5

# Check if Ollama is accessible
OLLAMA_HOST="${OLLAMA_HOST:-ollama:11434}"
MAX_RETRIES=30
RETRY_COUNT=0

while [ $RETRY_COUNT -lt $MAX_RETRIES ]; do
    if curl -s "http://${OLLAMA_HOST}" > /dev/null 2>&1; then
        echo "✓ Ollama service is ready!"
        break
    fi
    RETRY_COUNT=$((RETRY_COUNT + 1))
    echo "Waiting for Ollama... ($RETRY_COUNT/$MAX_RETRIES)"
    sleep 2
done

if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo "✗ Failed to connect to Ollama service"
    exit 1
fi

echo ""
echo "=================================================="
echo "Pulling Qwen2.5:3b-instruct model..."
echo "=================================================="
echo "This may take a few minutes on first run..."
echo ""

# Pull the model
ollama pull qwen2.5:3b-instruct

echo ""
echo "=================================================="
echo "✓ Model ready for trading!"
echo "=================================================="
echo ""
echo "Model Details:"
echo "  Name: Qwen2.5:3b-instruct"
echo "  Size: ~2-3GB RAM"
echo "  Optimized for: Fast, decisive trading decisions"
echo ""

# Optional: Pull alternative models (commented out by default)
# Uncomment the ones you want to use

# echo "Pulling alternative models..."
# ollama pull llama3.2:3b-instruct  # Meta's latest
# ollama pull phi3:mini              # Microsoft's efficient model

echo "✓ Initialization complete!"
echo ""
