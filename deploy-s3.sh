#!/bin/bash

# Deploy script for Hugo site to MinIO
# This script builds the Hugo site and uploads it to a MinIO bucket

set -e

# Configuration
MINIO_BUCKET_NAME="${MINIO_BUCKET_NAME:-}"
MINIO_ENDPOINT="${MINIO_ENDPOINT:-}"
MINIO_ACCESS_KEY_ID="${MINIO_ACCESS_KEY_ID:-}"
MINIO_SECRET_ACCESS_KEY="${MINIO_SECRET_ACCESS_KEY:-}"
MINIO_TARGET_DIR="${MINIO_TARGET_DIR:-}"
MINIO_REGION="${MINIO_REGION:-us-east-1}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Starting Hugo build and S3 deployment...${NC}"

# Check if Hugo is installed
if ! command -v hugo &> /dev/null; then
    echo -e "${RED}❌ Hugo is not installed. Please install Hugo first.${NC}"
    echo "   Visit: https://gohugo.io/installation/"
    exit 1
fi

# Check if MinIO Client is installed
if ! command -v mc &> /dev/null; then
    echo -e "${RED}❌ MinIO Client (mc) is not installed. Please install it first.${NC}"
    echo "   Visit: https://min.io/docs/minio/linux/reference/minio-mc.html"
    echo "   Or install with: brew install minio/stable/mc"
    exit 1
fi

# Check if MinIO configuration is provided
if [ -z "$MINIO_BUCKET_NAME" ] || [ -z "$MINIO_ENDPOINT" ] || [ -z "$MINIO_ACCESS_KEY_ID" ] || [ -z "$MINIO_SECRET_ACCESS_KEY" ]; then
    echo -e "${YELLOW}⚠️  MinIO configuration environment variables are not set.${NC}"
    echo "Please set them before running this script:"
    echo "   export MINIO_BUCKET_NAME=your-bucket-name"
    echo "   export MINIO_ENDPOINT=https://your-minio-server:9000"
    echo "   export MINIO_ACCESS_KEY_ID=your-access-key"
    echo "   export MINIO_SECRET_ACCESS_KEY=your-secret-key"
    echo "   ./deploy-s3.sh"
    exit 1
fi

# Configure MinIO alias if not already configured
if ! mc alias ls | grep -q "my-minio"; then
    echo -e "${GREEN}🔧 Configuring MinIO alias...${NC}"
    mc alias set my-minio $MINIO_ENDPOINT $MINIO_ACCESS_KEY_ID $MINIO_SECRET_ACCESS_KEY
fi

# Check Hugo version
HUGO_VERSION=$(hugo version | head -n1)
echo -e "${GREEN}📦 Using $HUGO_VERSION${NC}"

# Clean previous build
if [ -d "public" ]; then
    echo -e "${YELLOW}🧹 Cleaning previous build...${NC}"
    rm -rf public
fi

# Build the site
echo -e "${GREEN}🔨 Building Hugo site...${NC}"
hugo \
    --gc \
    --minify \
    --baseURL "/"

# Check if build was successful
if [ -d "public" ] && [ "$(ls -A public)" ]; then
    echo -e "${GREEN}✅ Build completed successfully!${NC}"
    echo -e "${GREEN}📁 Static files are in the 'public' directory${NC}"
    echo -e "${GREEN}📊 Build statistics:${NC}"
    echo "   - Total files: $(find public -type f | wc -l)"
    echo "   - Total size: $(du -sh public | cut -f1)"
    
    # Deploy to MinIO
    echo -e "${GREEN}☁️  Deploying to MinIO bucket: $MINIO_BUCKET_NAME${NC}"
    
    # Upload all files to MinIO
    echo "📤 Uploading files to MinIO..."
    if [ -n "$MINIO_TARGET_DIR" ]; then
        echo "📁 Target directory: $MINIO_TARGET_DIR"
        mc mirror --overwrite --remove ./public my-minio/$MINIO_BUCKET_NAME/$MINIO_TARGET_DIR
    else
        mc mirror --overwrite --remove ./public my-minio/$MINIO_BUCKET_NAME
    fi
    
    echo -e "${GREEN}✅ Successfully deployed to MinIO bucket: $MINIO_BUCKET_NAME${NC}"
    if [ -n "$MINIO_TARGET_DIR" ]; then
        echo -e "${GREEN}📁 Files uploaded to: $MINIO_TARGET_DIR${NC}"
    fi
    echo -e "${GREEN}🌐 Your site should be available at your MinIO endpoint${NC}"
    
else
    echo -e "${RED}❌ Build failed or no files were generated${NC}"
    exit 1
fi 