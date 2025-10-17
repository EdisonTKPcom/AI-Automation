#!/bin/bash

# n8n Workflow Export Script
# This script exports workflows from your n8n instance

set -e

# Configuration
N8N_HOST="${N8N_HOST:-localhost}"
N8N_PORT="${N8N_PORT:-5678}"
N8N_USER="${N8N_BASIC_AUTH_USER:-admin}"
N8N_PASSWORD="${N8N_BASIC_AUTH_PASSWORD:-changeme}"
OUTPUT_DIR="${1:-./flows/backup}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}n8n Workflow Export Tool${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# Check if n8n is running
echo -e "${YELLOW}Checking n8n connection...${NC}"
if ! curl -s -f "http://${N8N_HOST}:${N8N_PORT}/healthz" > /dev/null; then
    echo -e "${RED}Error: Cannot connect to n8n at http://${N8N_HOST}:${N8N_PORT}${NC}"
    exit 1
fi

echo -e "${GREEN}✓ n8n is running${NC}"
echo ""

# Fetch all workflows
echo -e "${YELLOW}Fetching workflows...${NC}"
workflows=$(curl -s -u "${N8N_USER}:${N8N_PASSWORD}" \
    "http://${N8N_HOST}:${N8N_PORT}/rest/workflows")

if [ -z "$workflows" ] || [ "$workflows" = "[]" ]; then
    echo -e "${YELLOW}No workflows found to export.${NC}"
    exit 0
fi

# Parse and export each workflow
echo "$workflows" | jq -c '.data[]' | while read -r workflow; do
    workflow_id=$(echo "$workflow" | jq -r '.id')
    workflow_name=$(echo "$workflow" | jq -r '.name' | sed 's/[^a-zA-Z0-9-]/_/g')
    
    output_file="${OUTPUT_DIR}/${workflow_name}_${workflow_id}.json"
    
    echo -e "Exporting: ${YELLOW}$workflow_name${NC}"
    echo "$workflow" | jq '.' > "$output_file"
    echo -e "${GREEN}✓ Saved to: $output_file${NC}"
    echo ""
done

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}Export completed successfully!${NC}"
echo -e "${GREEN}========================================${NC}"
echo -e "Workflows exported to: ${YELLOW}$OUTPUT_DIR${NC}"
