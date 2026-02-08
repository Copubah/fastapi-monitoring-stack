#!/bin/bash

echo "=== Testing FastAPI Monitoring Stack ==="
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to check if service is up
check_service() {
    local url=$1
    local name=$2
    
    if curl -s -o /dev/null -w "%{http_code}" "$url" | grep -q "200\|302"; then
        echo -e "${GREEN}✓${NC} $name is UP"
        return 0
    else
        echo -e "${RED}✗${NC} $name is DOWN"
        return 1
    fi
}

echo "1. Checking services..."
check_service "http://localhost:8000/" "FastAPI"
check_service "http://localhost:9090/-/healthy" "Prometheus"
check_service "http://localhost:9093/-/healthy" "Alertmanager"
check_service "http://localhost:3000/api/health" "Grafana"

echo ""
echo "2. Testing FastAPI endpoints..."
echo -e "${YELLOW}Testing root endpoint:${NC}"
curl -s http://localhost:8000/ | jq '.' 2>/dev/null || curl -s http://localhost:8000/

echo ""
echo -e "${YELLOW}Testing metrics endpoint:${NC}"
curl -s http://localhost:8000/metrics | head -n 5

echo ""
echo "3. Generating traffic..."
for i in {1..20}; do
    curl -s http://localhost:8000/ > /dev/null
    echo -n "."
done
echo " Done!"

echo ""
echo "4. Generating errors to trigger alerts..."
echo -e "${YELLOW}Sending requests to /error endpoint (70% will fail):${NC}"
for i in {1..30}; do
    response=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8000/error)
    if [ "$response" == "500" ]; then
        echo -n "E"
    else
        echo -n "."
    fi
done
echo " Done!"

echo ""
echo "5. Waiting for alerts to fire (2 minutes)..."
echo -e "${YELLOW}Alert rules require 2 minutes of high error rate${NC}"
for i in {1..12}; do
    sleep 10
    echo -n "."
done
echo " Done!"

echo ""
echo "=== Test Complete ==="
echo ""
echo "Next steps:"
echo "1. Check Prometheus alerts: http://localhost:9090/alerts"
echo "2. Check Alertmanager: http://localhost:9093"
echo "3. View Grafana dashboard: http://localhost:3000"
echo ""
echo "To see active alerts in Prometheus:"
echo "  curl -s http://localhost:9090/api/v1/alerts | jq '.data.alerts[] | select(.state==\"firing\")'"
echo ""
