#!/bin/bash

# Docker Image Build and Push Script for ArgoCD Demo App
# This script builds and pushes the Docker image for the demo application

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

echo "🐳 Building and Pushing ArgoCD Demo App Docker Image"
echo "=================================================="

# Configuration
REGISTRY="your-registry"  # Change this to your Docker registry
IMAGE_NAME="argocd-demo-app"
TAG="latest"
FULL_IMAGE_NAME="${REGISTRY}/${IMAGE_NAME}:${TAG}"

# Check if Docker is running
print_status "Checking Docker status..."
if ! docker info &> /dev/null; then
    print_error "Docker is not running. Please start Docker and try again."
    exit 1
fi
print_success "Docker is running"

# Check if the app directory exists
print_status "Checking application directory..."
if [ ! -d "simple-app" ]; then
    print_error "simple-app directory not found. Please run this script from the project root."
    exit 1
fi
print_success "Application directory found"

# Check if Dockerfile exists
if [ ! -f "simple-app/Dockerfile" ]; then
    print_error "Dockerfile not found in simple-app directory."
    exit 1
fi
print_success "Dockerfile found"

# Check if index.html exists
if [ ! -f "simple-app/index.html" ]; then
    print_error "index.html not found in simple-app directory."
    exit 1
fi
print_success "index.html found"

# Validate registry configuration
if [ "$REGISTRY" = "your-registry" ]; then
    print_warning "Please update the REGISTRY variable in this script with your Docker registry."
    echo ""
    echo "Examples:"
    echo "- Docker Hub: docker.io/yourusername"
    echo "- GitHub Container Registry: ghcr.io/yourusername"
    echo "- Google Container Registry: gcr.io/your-project"
    echo "- AWS ECR: your-account.dkr.ecr.region.amazonaws.com"
    echo ""
    print_error "Cannot proceed without a valid registry. Please update the script and try again."
    exit 1
fi

# Build Docker image
print_status "Building Docker image..."
echo "Image: ${FULL_IMAGE_NAME}"
docker build -t "${FULL_IMAGE_NAME}" simple-app/

if [ $? -eq 0 ]; then
    print_success "Docker image built successfully"
else
    print_error "Failed to build Docker image"
    exit 1
fi

# Push Docker image
print_status "Pushing Docker image to registry..."
docker push "${FULL_IMAGE_NAME}"

if [ $? -eq 0 ]; then
    print_success "Docker image pushed successfully"
else
    print_error "Failed to push Docker image"
    exit 1
fi

echo ""
print_success "Image build and push completed!"
echo ""
echo "📋 Next steps:"
echo "1. Update the image in ${GREEN}simple-app/k8s/deployment.yaml${NC}:"
echo "   ${YELLOW}image: ${FULL_IMAGE_NAME}${NC}"
echo ""
echo "2. Commit and push your changes to Git:"
echo "   ${GREEN}git add .${NC}"
echo "   ${GREEN}git commit -m \"Update app with new image\"${NC}"
echo "   ${GREEN}git push origin main${NC}"
echo ""
echo "3. ArgoCD will automatically detect the changes and redeploy the application"
echo ""
echo "🔍 To verify the deployment:"
echo "- Check ArgoCD UI: ${GREEN}http://localhost:8080${NC}"
echo "- Check application status: ${GREEN}argocd app list${NC}"
echo "- Access your app: ${GREEN}minikube service argocd-demo-app-service${NC}"
