# ArgoCD Helm Commands Reference


### Install ArgoCD
```bash
# Install in argocd namespace (CORRECT)
helm install argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd
```

### Upgrade ArgoCD
```bash
# Upgrade in argocd namespace (CORRECT)
helm upgrade argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd
```

### Check Helm Releases
```bash
# List releases in argocd namespace
helm list -n argocd

# List releases in all namespaces
helm list -A
```

### Uninstall ArgoCD
```bash
# Uninstall from argocd namespace
helm uninstall argocd-demo -n argocd
```

## **Why**

1. **Namespace Isolation**: ArgoCD should run in its own namespace
2. **Avoid Conflicts**: Prevents conflicts with other applications
3. **Clean Organization**: Better resource management
4. **Security**: Proper namespace separation

## **Complete Deployment Workflow**

```bash
# 1. Create namespace
kubectl create namespace argocd

# 2. Add Helm repo
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update

# 3. Install ArgoCD (with namespace flag!)
helm install argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd

# 4. Verify installation
kubectl get pods -n argocd
helm list -n argocd
```

## **Troubleshooting**

### Check Where ArgoCD is Installed
```bash
# Check all namespaces for ArgoCD pods
kubectl get pods -A | grep argocd

# Check Helm releases in all namespaces
helm list -A | grep argocd
```
---
