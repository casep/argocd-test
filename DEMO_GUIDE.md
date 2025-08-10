# ArgoCD GitOps Demo Guide

Quick reference guide for presenting the ArgoCD GitOps demonstration.

## 🚀 Quick Setup

### 1. Start Minikube
```bash
minikube start
```

### 2. Deploy ArgoCD
```bash
./deploy-argocd.sh
```

### 3. Deploy Demo App
```bash
./deploy-to-minikube.sh
```

### 4. Access Applications
- **ArgoCD UI**: https://localhost:8080
  - Username: `admin`
  - Password: Retrieved from deploy script output
- **Demo App**: http://localhost:8081

## 🎭 Demo Script

### Opening
"Today I'll demonstrate GitOps principles using ArgoCD. GitOps means using Git as the single source of truth for infrastructure and applications."

### Setup Overview
"First, I'll deploy ArgoCD to manage our Kubernetes cluster, then deploy a demo application that automatically updates when I commit changes to Git."

### Step 1: Deploy ArgoCD
```bash
./deploy-argocd.sh
```
**Key Points:**
- ArgoCD deployed in `argocd` namespace
- Uses Helm for installation
- Configured with NodePort for external access
- Admin password automatically retrieved

### Step 2: Deploy Demo Application
```bash
./deploy-to-minikube.sh
```
**Key Points:**
- Demo app deployed in `demo-app` namespace
- Uses ConfigMap for HTML content (no Docker images needed)
- ArgoCD automatically manages the deployment
- Port forwarding set up for easy access

### Step 3: Show Working Application
- Open http://localhost:8081
- Point out the custom UI with colors and text
- Show ArgoCD UI at https://localhost:8080

### Step 4: Demonstrate GitOps
1. **Make a change**: Edit `simple-app/k8s/configmap.yaml`
2. **Commit and push**: 
   ```bash
   git add .
   git commit -m "Update demo app colors"
   git push origin main
   ```
3. **Watch ArgoCD**: Show automatic sync and redeployment
4. **Verify change**: Refresh http://localhost:8081

## 🎯 Key Points to Emphasize

### GitOps Benefits
- **Declarative**: Everything defined in Git
- **Automated**: No manual deployments
- **Auditable**: Complete change history
- **Consistent**: Same process for all environments

### ArgoCD Features
- **Git as Source of Truth**: Monitors Git repository for changes
- **Automatic Sync**: Detects and applies changes
- **Health Monitoring**: Shows application status
- **Rollback Capability**: Can revert to previous versions

### Technical Architecture
- **Namespace Separation**: ArgoCD and demo app in different namespaces
- **ConfigMap Approach**: HTML content served directly from Kubernetes
- **No Docker Registry**: Simplifies demo setup
- **Port Forwarding**: Easy local access for demonstration

## 🔧 Demo Variations

### Change Colors
```yaml
# In simple-app/k8s/configmap.yaml
.color-1 { background-color: #ff0000; } /* Red */
.color-2 { background-color: #00ff00; } /* Green */
.color-3 { background-color: #0000ff; } /* Blue */
.color-4 { background-color: #ffff00; } /* Yellow */
```

### Change Text
```yaml
# In simple-app/k8s/configmap.yaml
<h1>🎨 My Custom ArgoCD Demo</h1>
<div class="message">
  This is my updated application with new content!
</div>
```

### Change Version
```yaml
# In simple-app/k8s/configmap.yaml
<div class="version">
  Version: v2.0.0 | Deployed via ArgoCD
</div>
```

## 📊 Monitoring Commands

### Check ArgoCD Status
```bash
kubectl get pods -n argocd
kubectl get applications -n argocd
```

### Check Demo App Status
```bash
kubectl get pods -n demo-app
kubectl get svc -n demo-app
```

### View Logs
```bash
# ArgoCD logs
kubectl logs -n argocd deployment/argocd-demo-argocd-server

# Demo app logs
kubectl logs -n demo-app deployment/argocd-demo-app
```

## 🚨 Troubleshooting

### Common Issues

#### Port Already in Use
```bash
lsof -i :8080  # Check ArgoCD port
lsof -i :8081  # Check demo app port
```

#### Pods Not Ready
```bash
kubectl get pods -n demo-app
kubectl describe pod <pod-name> -n demo-app
```

#### ConfigMap Not Mounted
```bash
kubectl rollout restart deployment/argocd-demo-app -n demo-app
```

#### ArgoCD Sync Issues
```bash
argocd app sync argocd-demo-app -n argocd
```

## 📈 Demo Metrics

### Success Indicators
- ✅ ArgoCD pods running in `argocd` namespace
- ✅ Demo app pods running in `demo-app` namespace
- ✅ Custom HTML accessible at http://localhost:8081
- ✅ ArgoCD UI accessible at https://localhost:8080
- ✅ Git changes trigger automatic redeployment

### Time Estimates
- **Setup**: 5-7 minutes
- **Demo**: 3-5 minutes
- **Q&A**: 5-10 minutes
- **Total**: 15-20 minutes

## 🎬 Demo Flow

1. **Introduction** (1 min)
   - Explain GitOps concept
   - Show project structure

2. **Setup** (5 min)
   - Deploy ArgoCD
   - Deploy demo app
   - Verify both are working

3. **Demonstration** (3 min)
   - Show working application
   - Make Git change
   - Watch automatic deployment

4. **Q&A** (5 min)
   - Answer questions
   - Show additional features
   - Discuss real-world applications

## 🔗 Resources

- **Project README**: [README.md](README.md)
- **ArgoCD Docs**: https://argo-cd.readthedocs.io/
- **GitOps Principles**: https://www.gitops.tech/

---

**Good luck with your demo! 🚀**
