#!/bin/bash

# ArgoCD Demo App Deployment Script for Minikube
# This script deploys the demo application using ArgoCD

set -e  # Exit on any error

echo "🚀 Deploying ArgoCD Demo App to Minikube"
echo "========================================"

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

# Check if Minikube is running
print_status "Checking Minikube status..."
if ! minikube status | grep -q "Running"; then
    print_warning "Minikube is not running. Starting Minikube..."
    minikube start
    print_success "Minikube started successfully"
else
    print_success "Minikube is running"
fi

# Check if kubectl is configured
print_status "Checking kubectl configuration..."
if ! kubectl cluster-info &> /dev/null; then
    print_error "kubectl is not configured properly"
    exit 1
fi
print_success "kubectl is configured"

# Check if ArgoCD is deployed
print_status "Checking ArgoCD deployment..."
if ! kubectl get namespace argocd &> /dev/null; then
    print_error "ArgoCD namespace not found. Please deploy ArgoCD first using deploy-argocd.sh"
    exit 1
fi

# Check if ArgoCD pods are running in argocd namespace
if ! kubectl get pods -n argocd | grep -q "argocd-demo-server.*Running"; then
    print_error "ArgoCD server is not running. Please ensure ArgoCD is properly deployed"
    exit 1
fi
print_success "ArgoCD is running in argocd namespace"

echo ""
print_status "Current setup:"
echo "- ArgoCD is running on Minikube (argocd namespace)"
echo "- Demo application will deploy to demo-app namespace"
echo "- Service will be accessible via NodePort 30081"
echo ""

# Check if ArgoCD application is already deployed
print_status "Checking existing ArgoCD application..."
if kubectl get application argocd-demo-app -n argocd &> /dev/null; then
    print_warning "Updating existing ArgoCD application..."
    kubectl apply -f argocd-app.yaml
else
    print_status "Creating new ArgoCD application..."
    kubectl apply -f argocd-app.yaml
fi

print_success "ArgoCD application configuration applied"

# Wait for application to be processed
print_status "Waiting for application to sync..."
sleep 10

# Check application status
echo ""
print_status "Application Status:"
kubectl get application argocd-demo-app -n argocd

echo ""
print_status "Pod Status:"
kubectl get pods -l app=argocd-demo-app -n demo-app 2>/dev/null || print_warning "Pods not yet created"

echo ""
print_status "Service Status:"
kubectl get svc argocd-demo-app-service -n demo-app 2>/dev/null || print_warning "Service not yet created"

echo ""
print_success "Deployment completed!"

# Start port-forward for the demo app
print_status "Starting port-forward for demo application..."
# Check if port 8081 is already in use
if lsof -Pi :8081 -sTCP:LISTEN -t >/dev/null 2>&1; then
    print_warning "Port 8081 is already in use. Skipping port-forward."
    echo "You can start port-forward manually with:"
    echo "kubectl port-forward service/argocd-demo-app-service -n demo-app 8081:80"
else
    kubectl port-forward service/argocd-demo-app-service -n demo-app 8081:80 &
    PF_PID=$!
    # Wait a moment for port-forward to start
    sleep 3
    echo "Port-forward started with PID: $PF_PID"
fi

echo ""
echo "🎯 Access your application:"
echo "1. Using Minikube service: ${GREEN}minikube service argocd-demo-app-service${NC}"
echo "2. Using Minikube IP: ${GREEN}http://$(minikube ip):30081${NC}"
echo "3. Using port-forward: ${GREEN}http://localhost:8081${NC} (if started above)"
echo ""
echo "📱 ArgoCD UI: ${GREEN}http://localhost:8080${NC} (admin/admin123)"
echo ""
echo "📋 Useful commands:"
echo "- Check app status: ${GREEN}argocd app list${NC}"
echo "- View app details: ${GREEN}argocd app get argocd-demo-app${NC}"
echo "- Check pods: ${GREEN}kubectl get pods -l app=argocd-demo-app${NC}"
echo "- Check service: ${GREEN}kubectl get svc argocd-demo-app-service${NC}"
if [ -n "$PF_PID" ]; then
    echo "- Stop port-forward: ${GREEN}kill $PF_PID${NC}"
else
    echo "- Start port-forward: ${GREEN}kubectl port-forward service/argocd-demo-app-service -n demo-app 8081:80${NC}"
fi
