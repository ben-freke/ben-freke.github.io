#!/bin/bash

# Build script for Hugo site
# This script builds the Hugo site and outputs static files to the public directory

set -e

echo "🚀 Starting Hugo build..."

# Check if Hugo is installed
if ! command -v hugo &> /dev/null; then
    echo "❌ Hugo is not installed. Please install Hugo first."
    echo "   Visit: https://gohugo.io/installation/"
    exit 1
fi

# Check Hugo version
HUGO_VERSION=$(hugo version | head -n1)
echo "📦 Using $HUGO_VERSION"

# Clean previous build
if [ -d "public" ]; then
    echo "🧹 Cleaning previous build..."
    rm -rf public
fi

# Build the site
echo "🔨 Building Hugo site..."
hugo \
    --gc \
    --minify \
    --baseURL "/"

# Check if build was successful
if [ -d "public" ] && [ "$(ls -A public)" ]; then
    echo "✅ Build completed successfully!"
    echo "📁 Static files are in the 'public' directory"
    echo "📊 Build statistics:"
    echo "   - Total files: $(find public -type f | wc -l)"
    echo "   - Total size: $(du -sh public | cut -f1)"
    echo ""
    echo "🌐 To serve the site locally, run:"
    echo "   cd public && python3 -m http.server 8000"
    echo "   Then visit: http://localhost:8000"
else
    echo "❌ Build failed or no files were generated"
    exit 1
fi 