# ArgoCD GitOps Demo Project

A complete demonstration of GitOps principles using ArgoCD, featuring a simple web application that automatically redeploys when Git changes are committed.

## 🚀 Project Overview

This project demonstrates GitOps continuous delivery using ArgoCD on Minikube. The demo includes:

- **ArgoCD**: Deployed in the `argocd` namespace using Helm
- **Demo Application**: A customizable web app deployed in the `demo-app` namespace
- **GitOps Workflow**: Automatic deployment triggered by Git commits
- **Namespace Separation**: ArgoCD in `argocd` namespace, demo app in `demo-app` namespace
- **ConfigMap-based**: HTML content served directly from Kubernetes ConfigMap (no Docker images needed)
- **Webhook Support**: Automatic sync triggered by Git webhooks

## 🎯 Quick Start

### Prerequisites
- Minikube running
- kubectl configured
- Helm installed
- Git repository access

### 1. Deploy ArgoCD
```bash
./deploy-argocd.sh
```

### 2. Deploy Demo Application
```bash
./deploy-to-minikube.sh
```

### 3. Access Applications
- **ArgoCD UI**: https://localhost:8080 (admin / password from script)
- **Demo App**: http://localhost:8081 (automatically port-forwarded)

**Note**: The demo app port-forward starts automatically when you run `./deploy-to-minikube.sh`

### 4. Set Up Webhooks (Optional)
For automatic deployments on Git pushes, see [WEBHOOK_SETUP.md](WEBHOOK_SETUP.md)

## 📁 Project Structure

```
argocd-test/
├── deploy-argocd.sh          # Deploy ArgoCD using Helm
├── deploy-to-minikube.sh     # Deploy demo app via ArgoCD
├── cleanup.sh                # Cleanup resources
├── argocd-values.yaml        # ArgoCD Helm values (minimal config)
├── argocd-app.yaml          # ArgoCD Application definition
├── simple-app/
│   └── k8s/
│       ├── deployment.yaml   # Demo app deployment
│       ├── service.yaml      # Demo app service
│       └── configmap.yaml    # HTML content as ConfigMap
├── README.md                 # This file
├── DEMO_GUIDE.md            # Demo presentation guide
├── WEBHOOK_SETUP.md         # Webhook configuration guide
└── HELM_COMMANDS.md         # Helm commands reference
```

## 🔧 Detailed Setup

### Deploy ArgoCD
The `deploy-argocd.sh` script:
- Creates `argocd` namespace
- Installs ArgoCD using Helm with minimal configuration
- Configures NodePort service for external access
- Waits for pods to be ready
- Retrieves admin password

**⚠️ IMPORTANT**: When using Helm manually, **ALWAYS** include the `-n argocd` flag:
```bash
# ✅ CORRECT - Deploys in argocd namespace
helm install argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd

# ❌ WRONG - Deploys in default namespace
helm install argocd-demo argo/argo-cd -f argocd-values.yaml
```

See [HELM_COMMANDS.md](HELM_COMMANDS.md) for complete reference.

#### Configuration
**Minimal ArgoCD Setup**:
- **ArgoCD Server** - UI and API (1 replica)
- **Application Controller** - Manages deployments (1 replica)
- **Repo Server** - Reads Git repositories (1 replica)
- **Essential services only** - Perfect for demos and learning

**Why Each Service is Required**:

**🔴 Redis (REQUIRED)**
- **Purpose**: Caching, session management, and internal communication between ArgoCD components
- **Why Required**: ArgoCD cannot function without Redis - it's used for storing application state, caching Git repository data, and coordinating between server, controller, and repo-server
- **Demo Impact**: Without Redis, you'll get "failed to list refs: dial tcp: lookup argocd-redis" errors

**🟡 ApplicationSet Controller (ENABLED for Demo)**
- **Purpose**: Manages multiple applications and provides advanced GitOps workflows
- **Why Enabled**: Allows ArgoCD to handle complex application deployments and provides better GitOps capabilities
- **Demo Impact**: Enables the demo app to be managed properly through ArgoCD

**🟢 Dex Authentication (DISABLED for Demo)**
- **Purpose**: Provides SSO and external authentication integration
- **Why Disabled**: For demo simplicity - uses basic admin/admin authentication instead
- **Production**: Should be enabled for proper security in production environments

**🔵 HA Mode (DISABLED for Demo)**
- **Purpose**: High availability with multiple instances and failover
- **Why Disabled**: Requires more resources and complexity - single instances are sufficient for demos
- **Production**: Enable for production reliability

**Manual Deployment**:
```bash
helm install argocd-demo argo/argo-cd -f argocd-values.yaml -n argocd
```

### Deploy Demo Application
The `deploy-to-minikube.sh` script:
- Creates `demo-app` namespace
- Applies Kubernetes manifests
- Creates ArgoCD Application
- **Automatically starts port-forwarding** for easy access
- Sets up port forwarding

**Access URLs after deployment:**
- **Demo App**: http://localhost:8081 (automatic port-forward)
- **ArgoCD UI**: https://localhost:8080 (admin / password from script)

### Application Architecture
- **Deployment**: 2 replicas of nginx:alpine
- **Service**: NodePort on port 30081
- **ConfigMap**: Contains the HTML content
- **Volume Mounts**: ConfigMap mounted to `/usr/share/nginx/html`

## 🎨 Customization

### Modify the Demo App
Edit `simple-app/k8s/configmap.yaml` to change:
- Colors and styling
- Text content
- Version information

### GitOps Workflow
1. Make changes to `configmap.yaml`
2. Commit and push to Git
3. ArgoCD automatically detects changes
4. Application redeploys with new content

## 📊 Monitoring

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

## 🌐 Access URLs

### ArgoCD UI
- **URL**: https://localhost:8080
- **Username**: `admin`
- **Password**: Retrieved from `deploy-argocd.sh` output
- **Port Forward**: `kubectl port-forward service/argocd-demo-server -n argocd 8080:443`

### Demo Application
- **URL**: http://localhost:8081
- **Port Forward**: `kubectl port-forward service/argocd-demo-app-service -n demo-app 8081:80`
- **Direct Access**: `minikube service argocd-demo-app-service -n demo-app`

## 🧹 Cleanup

### Remove Demo Application
```bash
./cleanup.sh
```

### Remove Everything (including ArgoCD)
```bash
./cleanup.sh --all
```

## 🔍 Troubleshooting

### Common Issues

#### Port Already in Use
```bash
# Check what's using the port
lsof -i :8080
lsof -i :8081

# Kill the process or use different ports
```

#### Pods Not Ready
```bash
# Check pod status
kubectl get pods -n demo-app
kubectl describe pod <pod-name> -n demo-app

# Check events
kubectl get events -n demo-app --sort-by='.lastTimestamp'
```

#### ConfigMap Not Mounted
```bash
# Verify ConfigMap exists
kubectl get configmap -n demo-app

# Check volume mounts
kubectl describe deployment argocd-demo-app -n demo-app

# Force restart deployment
kubectl rollout restart deployment/argocd-demo-app -n demo-app
```

#### ArgoCD Application Issues
```bash
# Check application status
argocd app list -n argocd

# Sync application
argocd app sync argocd-demo-app -n argocd

# View application details
argocd app get argocd-demo-app -n argocd
```

### Reset Everything
```bash
# Clean all resources
./cleanup.sh --all

# Restart Minikube if needed
minikube stop
minikube start

# Redeploy
./deploy-argocd.sh
./deploy-to-minikube.sh
```

## 📚 Resources

- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [Kubernetes ConfigMaps](https://kubernetes.io/docs/concepts/configuration/configmap/)
- [Helm Charts](https://helm.sh/docs/)
- [Minikube](https://minikube.sigs.k8s.io/)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test the deployment
5. Submit a pull request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🎯 Demo Guide

For a quick reference during presentations, see [DEMO_GUIDE.md](DEMO_GUIDE.md).

---

**Happy GitOps-ing! 🚀**
