#!/bin/bash

# ArgoCD Deployment Script
# This script deploys ArgoCD to the 'argocd' namespace using Helm

# Color codes for output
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

# Set namespace variable
NAMESPACE="argocd"
VALUES_FILE="argocd-values.yaml"

print_status "Using ArgoCD configuration: $VALUES_FILE"

# Validate namespace doesn't exist in wrong location
print_status "Checking for existing ArgoCD installations..."
if kubectl get namespace default -o jsonpath='{.metadata.name}' 2>/dev/null | grep -q "default" && \
   kubectl get deployments -n default 2>/dev/null | grep -q "argocd"; then
    print_warning "Found ArgoCD in default namespace. This may cause conflicts."
    echo "Consider cleaning up the default namespace installation first:"
    echo "kubectl delete deployment argocd-demo -n default"
    echo "kubectl delete svc argocd-demo-server -n default"
fi

# Create namespace (ignore if already exists)
print_status "Creating $NAMESPACE namespace..."
kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -

# Verify namespace exists
if ! kubectl get namespace $NAMESPACE >/dev/null 2>&1; then
    print_error "Failed to create namespace $NAMESPACE"
    exit 1
fi

print_success "Namespace $NAMESPACE is ready"

# Add Helm repository
print_status "Adding ArgoCD Helm repository..."
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

# Install ArgoCD with explicit namespace
print_status "Installing ArgoCD in namespace: $NAMESPACE using $VALUES_FILE..."
if helm list -n $NAMESPACE | grep -q "argocd-demo"; then
    print_warning "ArgoCD is already installed in $NAMESPACE. Upgrading..."
    helm upgrade argocd-demo argo/argo-cd -f $VALUES_FILE -n $NAMESPACE
else
    print_status "Installing new ArgoCD instance..."
    helm install argocd-demo argo/argo-cd -f $VALUES_FILE -n $NAMESPACE
fi

# Verify installation
if [ $? -ne 0 ]; then
    print_error "Helm installation failed"
    exit 1
fi

# Wait for pods to be ready
print_status "Waiting for ArgoCD pods to be ready in namespace: $NAMESPACE..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-server -n $NAMESPACE --timeout=300s

# Also wait for other critical pods
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-application-controller -n $NAMESPACE --timeout=300s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-repo-server -n $NAMESPACE --timeout=300s

# Verify all pods are in correct namespace
print_status "Verifying all ArgoCD components are in $NAMESPACE namespace..."
WRONG_NAMESPACE_PODS=$(kubectl get pods -A | grep argocd | grep -v $NAMESPACE | wc -l)
if [ "$WRONG_NAMESPACE_PODS" -gt 0 ]; then
    print_warning "Found ArgoCD pods in other namespaces:"
    kubectl get pods -A | grep argocd | grep -v $NAMESPACE
    echo "This may indicate a configuration issue."
fi

# Get the admin password
print_status "Getting admin password from namespace: $NAMESPACE..."
sleep 10  # Give some time for secrets to be created

# Try different secret names
PASSWORD=""
if kubectl get secret argocd-initial-admin-secret -n $NAMESPACE &> /dev/null; then
    PASSWORD=$(kubectl -n $NAMESPACE get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)
elif kubectl get secret argocd-demo-argocd-server -n $NAMESPACE &> /dev/null; then
    PASSWORD=$(kubectl -n $NAMESPACE get secret argocd-demo-argocd-server -o jsonpath="{.data.password}" | base64 -d)
else
    print_warning "Could not find admin password secret in $NAMESPACE. You may need to check the secret name manually:"
    echo "kubectl get secrets -n $NAMESPACE"
fi

if [ -n "$PASSWORD" ]; then
    print_success "Admin password: $PASSWORD"
else
    print_warning "Please check the secret manually:"
    echo "kubectl get secrets -n $NAMESPACE"
    echo "kubectl -n $NAMESPACE get secret <secret-name> -o jsonpath='{.data.password}' | base64 -d"
fi

# Start port-forward
print_status "Starting port-forward for ArgoCD UI from namespace: $NAMESPACE..."
# Check if port 8080 is already in use
if lsof -Pi :8080 -sTCP:LISTEN -t >/dev/null 2>&1; then
    print_warning "Port 8080 is already in use. Skipping port-forward."
    echo "You can start port-forward manually with:"
    echo "kubectl port-forward service/argocd-demo-server -n $NAMESPACE 8080:443"
else
    kubectl port-forward service/argocd-demo-server -n $NAMESPACE 8080:443 &
    PF_PID=$!
    # Wait a moment for port-forward to start
    sleep 5
    echo "Port-forward started with PID: $PF_PID"
fi

print_success "ArgoCD deployment completed successfully in namespace: $NAMESPACE!"
echo ""
echo "🎯 Access ArgoCD UI:"
echo "- URL: https://localhost:8080"
echo "- Username: admin"
echo "- Password: $PASSWORD"
echo ""
echo "📋 Configuration: Minimal ArgoCD setup with essential services only"
echo "- ArgoCD Server (UI and API)"
echo "- Application Controller (manages deployments)"
echo "- Repo Server (reads Git repositories)"
echo ""
echo "📋 Useful commands:"
echo "- Check ArgoCD status: kubectl get pods -n $NAMESPACE"
echo "- Check ArgoCD services: kubectl get svc -n $NAMESPACE"
echo "- Check ArgoCD applications: kubectl get applications -n $NAMESPACE"
if [ -n "$PF_PID" ]; then
    echo "- Stop port-forward: kill $PF_PID"
else
    echo "- Start port-forward: kubectl port-forward service/argocd-demo-server -n $NAMESPACE 8080:443"
fi
echo "- Check secrets: kubectl get secrets -n $NAMESPACE"
echo ""
echo "⚠️  IMPORTANT: All ArgoCD components are now running in the '$NAMESPACE' namespace"