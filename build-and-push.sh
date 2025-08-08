#!/bin/bash

# Configuration
REGISTRY="your-registry"  # Change this to your Docker registry
IMAGE_NAME="argocd-demo-app"
TAG="latest"

echo "Building Docker image..."
docker build -t $REGISTRY/$IMAGE_NAME:$TAG simple-app/

echo "Pushing Docker image..."
docker push $REGISTRY/$IMAGE_NAME:$TAG

echo "Image pushed successfully: $REGISTRY/$IMAGE_NAME:$TAG"
echo ""
echo "Next steps:"
echo "1. Update the image in k8s/deployment.yaml to match your registry"
echo "2. Commit and push your changes to Git"
echo "3. Apply the ArgoCD application: kubectl apply -f argocd-app.yaml"
