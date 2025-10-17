FROM n8nio/n8n:latest

# Install additional dependencies if needed
USER root

# Install common utilities
RUN apk add --no-cache \
    python3 \
    py3-pip \
    curl \
    git

# Create necessary directories
RUN mkdir -p /home/node/.n8n/custom-extensions

USER node

# Set working directory
WORKDIR /home/node

# Expose n8n port
EXPOSE 5678

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
  CMD wget --quiet --tries=1 --spider http://localhost:5678/healthz || exit 1

# Default command
CMD ["n8n"]
