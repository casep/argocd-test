#!/bin/bash

# Cleanup Script for ArgoCD Demo Application
# This script removes the demo application and optionally ArgoCD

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

echo "🧹 ArgoCD Demo App Cleanup Script"
echo "================================"

# Function to cleanup demo application
cleanup_demo_app() {
    print_status "Cleaning up demo application..."
    
    # Delete ArgoCD application from argocd namespace
    if kubectl get application argocd-demo-app -n argocd &> /dev/null; then
        print_status "Deleting ArgoCD application from argocd namespace..."
        kubectl delete application argocd-demo-app -n argocd
        print_success "ArgoCD application deleted from argocd namespace"
    else
        print_warning "ArgoCD application not found"
    fi
    
    # Delete Kubernetes resources from demo-app namespace
    print_status "Deleting Kubernetes resources from demo-app namespace..."
    
    # Delete deployment
    if kubectl get deployment argocd-demo-app -n demo-app &> /dev/null; then
        kubectl delete deployment argocd-demo-app -n demo-app
        print_success "Deployment deleted from demo-app namespace"
    fi
    
    # Delete service
    if kubectl get service argocd-demo-app-service -n demo-app &> /dev/null; then
        kubectl delete service argocd-demo-app-service -n demo-app
        print_success "Service deleted from demo-app namespace"
    fi
    
    # Delete pods (if any remain)
    if kubectl get pods -l app=argocd-demo-app -n demo-app &> /dev/null; then
        kubectl delete pods -l app=argocd-demo-app -n demo-app
        print_success "Pods deleted from demo-app namespace"
    fi
    
    # Delete demo-app namespace
    if kubectl get namespace demo-app &> /dev/null; then
        print_status "Deleting demo-app namespace..."
        kubectl delete namespace demo-app
        print_success "demo-app namespace deleted"
    fi
    
    print_success "Demo application cleanup completed"
}

# Function to cleanup ArgoCD
cleanup_argocd() {
    print_status "Cleaning up ArgoCD..."
    
    # Delete ArgoCD Helm release from argocd namespace
    if helm list -n argocd | grep -q "argocd-demo"; then
        print_status "Uninstalling ArgoCD from argocd namespace..."
        helm uninstall argocd-demo -n argocd
        print_success "ArgoCD uninstalled from argocd namespace"
    else
        print_warning "ArgoCD Helm release not found"
    fi
    
    # Delete argocd namespace
    if kubectl get namespace argocd &> /dev/null; then
        print_status "Deleting argocd namespace..."
        kubectl delete namespace argocd
        print_success "argocd namespace deleted"
    fi
    
    print_success "ArgoCD cleanup completed"
}

# Main cleanup logic
echo ""
echo "What would you like to clean up?"
echo "1. Demo application only"
echo "2. Demo application and ArgoCD"
echo "3. Everything (Demo app, ArgoCD, and namespace)"
echo "4. Cancel"
echo ""

read -p "Enter your choice (1-4): " choice

case $choice in
    1)
        print_status "Cleaning up demo application only..."
        cleanup_demo_app
        ;;
    2)
        print_status "Cleaning up demo application and ArgoCD..."
        cleanup_demo_app
        cleanup_argocd
        ;;
    3)
        print_status "Cleaning up everything..."
        cleanup_demo_app
        cleanup_argocd
        print_status "Removing argocd namespace..."
        kubectl delete namespace argocd --ignore-not-found
        print_success "Complete cleanup finished"
        ;;
    4)
        print_status "Cleanup cancelled"
        exit 0
        ;;
    *)
        print_error "Invalid choice. Please run the script again."
        exit 1
        ;;
esac

echo ""
print_success "Cleanup completed successfully!"
echo ""
echo "📋 Verification commands:"
echo "- Check if demo app is gone: ${GREEN}kubectl get pods -l app=argocd-demo-app${NC}"
echo "- Check if ArgoCD is gone: ${GREEN}kubectl get pods -n default | grep argocd${NC}"
echo "- Check namespaces: ${GREEN}kubectl get namespaces | grep argocd${NC}"
