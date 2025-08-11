# ArgoCD Helm Commands Reference

## 🚨 **IMPORTANT: Always Use Namespace Flag**

When deploying ArgoCD with Helm, **ALWAYS** include the `-n argocd` flag to ensure it deploys in the correct namespace.

## ✅ **Correct Commands**

### Install ArgoCD
```bash
# Install in argocd namespace (CORRECT)
helm install argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd

# ❌ WRONG - This will install in default namespace
helm install argocd-demo argo/argo-cd -f argocd-values.yaml
```

### Upgrade ArgoCD
```bash
# Upgrade in argocd namespace (CORRECT)
helm upgrade argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd

# ❌ WRONG - This will fail if not in default namespace
helm upgrade argocd-demo argo/argo-cd -f argocd-values.yaml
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

## 🔧 **Why This Matters**

1. **Namespace Isolation**: ArgoCD should run in its own namespace
2. **Avoid Conflicts**: Prevents conflicts with other applications
3. **Clean Organization**: Better resource management
4. **Security**: Proper namespace separation

## 📋 **Complete Deployment Workflow**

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

## 🚨 **Common Mistakes**

### ❌ **Wrong: Missing Namespace**
```bash
helm install argocd-demo argo/argo-cd -f argocd-custom-values.yaml
# Result: Installs in default namespace
```

### ❌ **Wrong: Wrong Namespace**
```bash
helm install argocd-demo argo/argo-cd -f argocd-custom-values.yaml -n default
# Result: Installs in default namespace (not recommended)
```

### ✅ **Correct: Proper Namespace**
```bash
helm install argocd-demo argo/argo-cd -f argocd-custom-values.yaml -n argocd
# Result: Installs in argocd namespace (recommended)
```

## 🔍 **Troubleshooting**

### Check Where ArgoCD is Installed
```bash
# Check all namespaces for ArgoCD pods
kubectl get pods -A | grep argocd

# Check Helm releases in all namespaces
helm list -A | grep argocd
```

### Move ArgoCD to Correct Namespace
If ArgoCD is installed in the wrong namespace:

1. **Uninstall from wrong namespace:**
   ```bash
   helm uninstall argocd-demo -n default
   ```

2. **Install in correct namespace:**
   ```bash
   helm install argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd
   ```

## 📚 **Best Practices**

1. **Always use `-n argocd`** with Helm commands
2. **Use the deployment script** (`./deploy-argocd.sh`) instead of manual commands
3. **Verify namespace** before and after installation
4. **Check for conflicts** in other namespaces


---

**Remember: The `-n argocd` flag is NOT optional! 🚨**
