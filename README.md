# ArgoCD GitOps Demo Application

A simple web application demonstrating GitOps principles with ArgoCD on Minikube. This project shows how changes to Git automatically trigger deployments through ArgoCD.

## 🎯 Project Overview

This demo includes:
- **Simple Web App**: HTML application with customizable colors and text
- **Kubernetes Manifests**: Deployment and service configurations
- **ArgoCD Configuration**: Automated GitOps deployment
- **Minikube Setup**: Local development environment
- **Namespace Separation**: ArgoCD in `argocd` namespace, demo app in `demo-app` namespace

## 📁 Project Structure

```
argocd-test/
├── simple-app/
│   ├── index.html          # Web application with colors and text
│   ├── Dockerfile          # Container configuration
│   └── k8s/
│       ├── deployment.yaml # Kubernetes deployment
│       └── service.yaml    # Kubernetes service
├── argocd-app.yaml         # ArgoCD application configuration
├── deploy-argocd.sh        # ArgoCD installation script
├── deploy-to-minikube.sh   # Minikube deployment script
├── build-and-push.sh       # Docker image build script
└── README.md              # This file
```

## 🚀 Quick Start

### Prerequisites
- Minikube installed and running
- kubectl configured
- Docker installed
- Git repository (GitHub/GitLab)

### 1. Deploy ArgoCD
```bash
# Deploy ArgoCD to Minikube
./deploy-argocd.sh
```

### 2. Deploy Demo Application
```bash
# Deploy the demo app using ArgoCD
./deploy-to-minikube.sh
```

### 3. Access Applications
```bash
# Access ArgoCD UI
kubectl port-forward service/argocd-demo-server -n default 8080:443
# Open: https://localhost:8080 (admin/admin123)

# Access Demo App
minikube service argocd-demo-app-service
# Or: http://192.168.49.2:30081
```

## 🔧 Detailed Setup

### Step 1: Prepare Git Repository
1. Push this code to your Git repository
2. Update `argocd-app.yaml` with your repository URL:
   ```yaml
   source:
     repoURL: https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
   ```

### Step 2: Deploy ArgoCD
```bash
# Create namespace and add Helm repos
kubectl create namespace argocd
helm repo add argo https://argoproj.github.io/argo-helm

# Install ArgoCD in argocd namespace
helm install argocd-demo argo/argo-cd -f argocd-custom-values.yaml -n argocd

# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### Step 3: Deploy Demo Application
```bash
# Apply ArgoCD application
kubectl apply -f argocd-app.yaml

# Check status
argocd app list
```

## 🎨 Customizing the Application

### Change Colors
Edit `simple-app/index.html`:
```css
.color-1 { background-color: #ff0000; } /* Red */
.color-2 { background-color: #00ff00; } /* Green */
.color-3 { background-color: #0000ff; } /* Blue */
.color-4 { background-color: #ffff00; } /* Yellow */
```

### Change Text
```html
<h1>🎨 My Custom ArgoCD Demo</h1>
<div class="message">
  This is my updated application with new colors!
</div>
```

### Change Version
```html
<div class="version">
    Version: v2.0.0 | Deployed via ArgoCD
</div>
```

## 🔄 GitOps Workflow

### Making Changes
1. **Edit the code**: Modify `simple-app/index.html`
2. **Build image**: `./build-and-push.sh`
3. **Commit changes**: 
   ```bash
   git add .
   git commit -m "Update app with new colors and text"
   git push origin main
   ```
4. **Watch ArgoCD**: Automatically syncs and deploys changes

### Monitoring
- **ArgoCD UI**: Check application status and sync history
- **Application Logs**: `kubectl logs -l app=argocd-demo-app`
- **Service Status**: `kubectl get svc argocd-demo-app-service`

## 🌐 Access URLs

### ArgoCD UI
- **URL**: https://localhost:8080
- **Username**: `admin`
- **Password**: `admin123` (or get from secret: `kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d`)

### Demo Application
- **Minikube Service**: `minikube service argocd-demo-app-service -n demo-app`
- **Direct IP**: `http://192.168.49.2:30081`
- **Port Forward**: `kubectl port-forward service/argocd-demo-app-service -n demo-app 8081:80`
  - Then access: `http://localhost:8081`

## 🐳 Docker Image Management

### Build Custom Image
```bash
# Update build-and-push.sh with your registry
REGISTRY="your-registry"

# Build and push
./build-and-push.sh

# Update deployment.yaml
image: your-registry/argocd-demo-app:latest
```

### Use Local Minikube Registry
```bash
# Enable Minikube registry
minikube addons enable registry

# Build in Minikube context
eval $(minikube docker-env)
docker build -t argocd-demo-app:latest simple-app/

# Update deployment to use local image
image: argocd-demo-app:latest
```

## 🔍 Troubleshooting

### Common Issues

1. **Port Conflicts**
   - ArgoCD uses NodePort 30080
   - Demo app uses NodePort 30081
   - Change ports in `service.yaml` if needed

2. **Image Pull Errors**
   - Ensure Docker image exists and is accessible
   - Check registry credentials
   - Use public images for testing (nginx:alpine)

3. **Sync Issues**
   - Check ArgoCD application logs
   - Verify Git repository URL and path
   - Ensure manifests are valid

4. **Service Not Accessible**
   - Check service status: `kubectl get svc`
   - Verify NodePort configuration
   - Use `minikube service` command

### Useful Commands
```bash
# Check ArgoCD status
argocd app list
argocd app get argocd-demo-app

# Check Kubernetes resources
kubectl get pods -l app=argocd-demo-app -n demo-app
kubectl get svc argocd-demo-app-service -n demo-app

# Check logs
kubectl logs -l app=argocd-demo-app -n demo-app
kubectl logs -n argocd deployment/argocd-demo-server

# Force sync
argocd app sync argocd-demo-app
```

## 📚 Learning Resources

- [ArgoCD Documentation](https://argo-cd.readthedocs.io/)
- [GitOps Principles](https://www.gitops.tech/)
- [Minikube Documentation](https://minikube.sigs.k8s.io/)
- [Kubernetes Manifests](https://kubernetes.io/docs/concepts/overview/working-with-objects/)

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test the GitOps workflow
5. Submit a pull request

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

---

**Happy GitOps! 🚀**
