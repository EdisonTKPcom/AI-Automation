#!/bin/bash

# Verification script for AI Automation platform

set -e

echo "========================================="
echo "AI Automation Platform Verification"
echo "========================================="
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

ERRORS=0

# Check directory structure
echo -e "${YELLOW}Checking directory structure...${NC}"
REQUIRED_DIRS=("flows/examples" "flows/templates" "scripts" "docs/guides" "docs/workflows" "config")

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "${GREEN}✓${NC} $dir exists"
    else
        echo -e "${RED}✗${NC} $dir missing"
        ((ERRORS++))
    fi
done
echo ""

# Check required files
echo -e "${YELLOW}Checking required files...${NC}"
REQUIRED_FILES=(
    ".env.example"
    ".gitignore"
    "Dockerfile"
    "docker-compose.yml"
    "README.md"
    "scripts/import-workflows.sh"
    "scripts/export-workflows.sh"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $file exists"
    else
        echo -e "${RED}✗${NC} $file missing"
        ((ERRORS++))
    fi
done
echo ""

# Validate JSON workflow files
echo -e "${YELLOW}Validating JSON workflow files...${NC}"
for file in flows/examples/*.json flows/templates/*.json; do
    if [ -f "$file" ]; then
        if python3 -c "import json; json.load(open('$file'))" 2>/dev/null; then
            echo -e "${GREEN}✓${NC} $file is valid JSON"
        else
            echo -e "${RED}✗${NC} $file has JSON errors"
            ((ERRORS++))
        fi
    fi
done
echo ""

# Validate YAML files
echo -e "${YELLOW}Validating YAML files...${NC}"
if python3 -c "import yaml; yaml.safe_load(open('docker-compose.yml'))" 2>/dev/null; then
    echo -e "${GREEN}✓${NC} docker-compose.yml is valid YAML"
else
    echo -e "${RED}✗${NC} docker-compose.yml has YAML errors"
    ((ERRORS++))
fi
echo ""

# Check shell scripts
echo -e "${YELLOW}Checking shell scripts...${NC}"
for script in scripts/*.sh; do
    if [ -f "$script" ]; then
        # Check if executable
        if [ -x "$script" ]; then
            echo -e "${GREEN}✓${NC} $script is executable"
        else
            echo -e "${YELLOW}⚠${NC} $script is not executable (run: chmod +x $script)"
        fi
        
        # Check syntax
        if bash -n "$script" 2>/dev/null; then
            echo -e "${GREEN}✓${NC} $script syntax is valid"
        else
            echo -e "${RED}✗${NC} $script has syntax errors"
            ((ERRORS++))
        fi
    fi
done
echo ""

# Check documentation
echo -e "${YELLOW}Checking documentation...${NC}"
DOC_FILES=(
    "docs/guides/setup-installation.md"
    "docs/guides/environment-config.md"
    "docs/guides/deployment.md"
    "docs/guides/api-integrations.md"
    "docs/workflows/lead-generation.md"
    "docs/workflows/email-reply-automation.md"
    "docs/workflows/data-sync-automation.md"
)

for doc in "${DOC_FILES[@]}"; do
    if [ -f "$doc" ]; then
        echo -e "${GREEN}✓${NC} $doc exists"
    else
        echo -e "${RED}✗${NC} $doc missing"
        ((ERRORS++))
    fi
done
echo ""

# Check environment template
echo -e "${YELLOW}Checking environment template...${NC}"
if [ -f ".env.example" ]; then
    REQUIRED_VARS=(
        "N8N_BASIC_AUTH_USER"
        "N8N_BASIC_AUTH_PASSWORD"
        "OPENAI_API_KEY"
        "DB_POSTGRESDB_PASSWORD"
    )
    
    for var in "${REQUIRED_VARS[@]}"; do
        if grep -q "^${var}=" .env.example; then
            echo -e "${GREEN}✓${NC} $var defined in .env.example"
        else
            echo -e "${RED}✗${NC} $var missing in .env.example"
            ((ERRORS++))
        fi
    done
fi
echo ""

# Summary
echo "========================================="
if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed!${NC}"
    echo "========================================="
    exit 0
else
    echo -e "${RED}✗ Found $ERRORS error(s)${NC}"
    echo "========================================="
    exit 1
fi
