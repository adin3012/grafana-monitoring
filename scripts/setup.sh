#!/bin/bash

set -e

echo "========================================="
echo "Grafana Monitoring Stack Setup"
echo "========================================="
echo ""

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker and try again."
    exit 1
fi

echo "✓ Docker is running"
echo ""

# Create necessary directories
echo "Creating necessary directories..."
mkdir -p logs
mkdir -p config/grafana/provisioning/{datasources,dashboards,alerting}
mkdir -p config/prometheus
mkdir -p config/loki
mkdir -p config/promtail
mkdir -p dashboards

echo "✓ Directories created"
echo ""

# Make log generation scripts executable
echo "Making scripts executable..."
chmod +x scripts/generate_security_logs.sh
chmod +x scripts/generate_app_logs.sh

echo "✓ Scripts are now executable"
echo ""

# Pull Docker images
echo "Pulling Docker images (this may take a few minutes)..."
docker-compose pull

echo "✓ Docker images pulled"
echo ""

# Start services
echo "Starting services..."
docker-compose up -d

echo ""
echo "========================================="
echo "Setup Complete!"
echo "========================================="
echo ""
echo "Services are starting up. This may take 1-2 minutes."
echo ""
echo "Access URLs:"
echo "  • Grafana:       http://localhost:3000 (admin/admin)"
echo "  • Prometheus:    http://localhost:9090"
echo "  • AlertManager:  http://localhost:9093"
echo "  • Loki:          http://localhost:3100"
echo ""
echo "To generate test logs, run:"
echo "  cd scripts"
echo "  ./generate_security_logs.sh &"
echo "  ./generate_app_logs.sh &"
echo ""
echo "Useful commands:"
echo "  • Check status:     docker-compose ps"
echo "  • View logs:        docker-compose logs -f [service]"
echo "  • Stop services:    docker-compose down"
echo "  • Restart services: docker-compose restart"
echo ""
