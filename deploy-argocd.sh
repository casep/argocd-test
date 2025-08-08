#! /bin/bash

# Deploy ArgoCD
echo "🚀 Deploying ArgoCD to Minikube"
echo "================================"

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

# Create namespace (ignore if already exists)
print_status "Creating argocd namespace..."
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

# Add Helm repository
print_status "Adding ArgoCD Helm repository..."
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

# Install ArgoCD
print_status "Installing ArgoCD..."
if helm list -n argocd | grep -q "argocd-demo"; then
    print_warning "ArgoCD is already installed. Upgrading..."
    helm upgrade argocd-demo argo/argo-cd -f argocd-custom-values.yaml -n argocd
else
    helm install argocd-demo argo/argo-cd -f argocd-custom-values.yaml -n argocd
fi

# Wait for pods to be ready
print_status "Waiting for ArgoCD pods to be ready..."
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-server -n argocd --timeout=300s

# Also wait for other critical pods
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-application-controller -n argocd --timeout=300s
kubectl wait --for=condition=ready pod -l app.kubernetes.io/name=argocd-repo-server -n argocd --timeout=300s

# Get the admin password
print_status "Getting admin password..."
sleep 10  # Give some time for secrets to be created

# Try different secret names
PASSWORD=""
if kubectl get secret argocd-initial-admin-secret -n argocd &> /dev/null; then
    PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)
elif kubectl get secret argocd-demo-argocd-server -n argocd &> /dev/null; then
    PASSWORD=$(kubectl -n argocd get secret argocd-demo-argocd-server -o jsonpath="{.data.password}" | base64 -d)
else
    print_warning "Could not find admin password secret. You may need to check the secret name manually:"
    echo "kubectl get secrets -n argocd"
fi

if [ -n "$PASSWORD" ]; then
    print_success "Admin password: $PASSWORD"
else
    print_warning "Please check the secret manually:"
    echo "kubectl get secrets -n argocd"
    echo "kubectl -n argocd get secret <secret-name> -o jsonpath='{.data.password}' | base64 -d"
fi

# Start port-forward
print_status "Starting port-forward for ArgoCD UI..."
# Check if port 8080 is already in use
if lsof -Pi :8080 -sTCP:LISTEN -t >/dev/null 2>&1; then
    print_warning "Port 8080 is already in use. Skipping port-forward."
    echo "You can start port-forward manually with:"
    echo "kubectl port-forward service/argocd-demo-server -n argocd 8080:443"
else
    kubectl port-forward service/argocd-demo-server -n argocd 8080:443 &
    PF_PID=$!
    # Wait a moment for port-forward to start
    sleep 5
    echo "Port-forward started with PID: $PF_PID"
fi

print_success "ArgoCD deployment completed!"
echo ""
echo "🎯 Access ArgoCD UI:"
echo "- URL: https://localhost:8080"
echo "- Username: admin"
echo "- Password: $PASSWORD"
echo ""
echo "📋 Useful commands:"
echo "- Check ArgoCD status: kubectl get pods -n argocd"
if [ -n "$PF_PID" ]; then
    echo "- Stop port-forward: kill $PF_PID"
else
    echo "- Start port-forward: kubectl port-forward service/argocd-demo-server -n argocd 8080:443"
fi
echo "- Check secrets: kubectl get secrets -n argocd"