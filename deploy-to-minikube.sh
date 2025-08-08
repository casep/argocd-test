#!/bin/bash

echo "🚀 Deploying ArgoCD Demo App to Minikube"
echo "========================================"

# Check if Minikube is running
if ! minikube status | grep -q "Running"; then
    echo "❌ Minikube is not running. Starting Minikube..."
    minikube start
else
    echo "✅ Minikube is running"
fi

# Check if ArgoCD is deployed
if ! kubectl get namespace argocd >/dev/null 2>&1; then
    echo "❌ ArgoCD namespace not found. Please deploy ArgoCD first using deploy-argocd.sh"
    exit 1
fi

echo ""
echo "📋 Current setup:"
echo "- ArgoCD is running on Minikube"
echo "- Application will deploy to the same Minikube cluster"
echo "- Service will be accessible via NodePort 30080"
echo ""

# Check if ArgoCD application is already deployed
if kubectl get application argocd-demo-app -n argocd >/dev/null 2>&1; then
    echo "🔄 Updating existing ArgoCD application..."
    kubectl apply -f argocd-app.yaml
else
    echo "🆕 Creating new ArgoCD application..."
    kubectl apply -f argocd-app.yaml
fi

echo ""
echo "⏳ Waiting for application to sync..."
sleep 5

# Check application status
echo ""
echo "📊 Application Status:"
kubectl get application argocd-demo-app -n argocd

echo ""
echo "🐳 Pod Status:"
kubectl get pods -l app=argocd-demo-app

echo ""
echo "🌐 Service Status:"
kubectl get svc argocd-demo-app-service

echo ""
echo "🎯 Access your application:"
echo "1. Using Minikube service: minikube service argocd-demo-app-service"
echo "2. Using Minikube IP: http://$(minikube ip):30080"
echo "3. Using port-forward: kubectl port-forward service/argocd-demo-app-service 8081:80"
echo ""
echo "📱 ArgoCD UI: http://localhost:8080 (if port-forward is running)"
