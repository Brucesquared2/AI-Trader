# AI-Trader Docker Image
# Optimized for fast, single-task trading decisions

FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt && \
    pip install --no-cache-dir python-dotenv requests numpy pandas

# Copy application code
COPY . .

# Create necessary directories
RUN mkdir -p data/agent_data logs

# Environment variables
ENV PYTHONUNBUFFERED=1
ENV RUNTIME_ENV_PATH=/app/runtime_env.json

# Expose ports for MCP services
EXPOSE 8000 8001 8002 8003

# Default command - start MCP services and run trading
CMD ["python", "main.py"]
