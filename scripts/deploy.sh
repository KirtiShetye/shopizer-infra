#!/bin/bash

# Deploy Shopizer using Docker Compose in Colima
# This script pulls the latest images and runs them

set -e

echo "🚀 Deploying Shopizer to Colima..."

# Check if Colima is running
if ! docker ps > /dev/null 2>&1; then
    echo "❌ Colima is not running. Start it with: colima start"
    exit 1
fi

# Stop existing containers
echo "🛑 Stopping existing containers..."
docker-compose down 2>/dev/null || true

# Pull latest images
echo "📥 Pulling latest Docker images..."
docker pull ghcr.io/kirtishetye/shopizer-backend:latest
docker pull ghcr.io/kirtishetye/shopizer-frontend:latest

# Start containers
echo "🚀 Starting containers..."
docker-compose up -d

# Wait for backend to be ready
echo "⏳ Waiting for backend to be ready..."
for i in {1..30}; do
    if curl -s http://localhost:8080/actuator/health > /dev/null 2>&1; then
        echo "✅ Backend is ready!"
        break
    fi
    sleep 2
done

echo ""
echo "✅ Deployment complete!"
echo ""
echo "📊 Container Status:"
docker-compose ps
echo ""
echo "🌐 Access the application:"
echo "   Frontend: http://localhost:3000"
echo "   Backend:  http://localhost:8080"
echo ""
echo "📝 View logs:"
echo "   docker-compose logs -f"
echo ""
echo "🛑 Stop containers:"
echo "   docker-compose down"
