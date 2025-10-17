#!/bin/bash

# n8n Workflow Import Script
# This script imports n8n workflow JSON files into your n8n instance

set -e

# Configuration
N8N_HOST="${N8N_HOST:-localhost}"
N8N_PORT="${N8N_PORT:-5678}"
N8N_USER="${N8N_BASIC_AUTH_USER:-admin}"
N8N_PASSWORD="${N8N_BASIC_AUTH_PASSWORD:-changeme}"
WORKFLOWS_DIR="${1:-./flows/examples}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}n8n Workflow Import Tool${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Check if workflows directory exists
if [ ! -d "$WORKFLOWS_DIR" ]; then
    echo -e "${RED}Error: Workflows directory not found: $WORKFLOWS_DIR${NC}"
    exit 1
fi

# Check if n8n is running
echo -e "${YELLOW}Checking n8n connection...${NC}"
if ! curl -s -f "http://${N8N_HOST}:${N8N_PORT}/healthz" > /dev/null; then
    echo -e "${RED}Error: Cannot connect to n8n at http://${N8N_HOST}:${N8N_PORT}${NC}"
    echo -e "${YELLOW}Please ensure n8n is running (try: docker-compose up -d)${NC}"
    exit 1
fi

echo -e "${GREEN}✓ n8n is running${NC}"
echo ""

# Import workflows
echo -e "${YELLOW}Importing workflows from: $WORKFLOWS_DIR${NC}"
echo ""

IMPORTED=0
FAILED=0

for workflow_file in "$WORKFLOWS_DIR"/*.json; do
    if [ -f "$workflow_file" ]; then
        filename=$(basename "$workflow_file")
        echo -e "Importing: ${YELLOW}$filename${NC}"
        
        # Import workflow via n8n API
        response=$(curl -s -w "\n%{http_code}" -X POST \
            "http://${N8N_HOST}:${N8N_PORT}/rest/workflows" \
            -u "${N8N_USER}:${N8N_PASSWORD}" \
            -H "Content-Type: application/json" \
            -d @"$workflow_file")
        
        http_code=$(echo "$response" | tail -n1)
        
        if [ "$http_code" = "200" ] || [ "$http_code" = "201" ]; then
            echo -e "${GREEN}✓ Successfully imported${NC}"
            ((IMPORTED++))
        else
            echo -e "${RED}✗ Failed to import (HTTP $http_code)${NC}"
            ((FAILED++))
        fi
        echo ""
    fi
done

# Summary
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Import Summary${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "Successfully imported: ${GREEN}$IMPORTED${NC}"
echo -e "Failed: ${RED}$FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}All workflows imported successfully!${NC}"
    exit 0
else
    echo -e "${YELLOW}Some workflows failed to import. Please check the errors above.${NC}"
    exit 1
fi
