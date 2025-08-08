# ArgoCD Demo Application

This repository contains a simple web application to demonstrate ArgoCD's GitOps capabilities. The app displays colored boxes and text that can be easily modified to show automatic deployments.

## Project Structure

```
├── simple-app/
│   ├── index.html          # The web application
│   ├── Dockerfile          # Container configuration
│   └── k8s/
│       ├── deployment.yaml # Kubernetes deployment
│       └── service.yaml    # Kubernetes service
├── argocd-app.yaml         # ArgoCD application configuration
├── build-and-push.sh       # Script to build and push Docker image
└── README.md              # This file
```

## Setup Instructions

### 1. Prepare Your Git Repository

1. Push this code to your Git repository (GitHub, GitLab, etc.)
2. Update the `argocd-app.yaml` file with your repository URL:
   ```yaml
   source:
     repoURL: https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
   ```

### 2. Build and Push Docker Image

1. Update the registry in `build-and-push.sh`:
   ```bash
   REGISTRY="your-registry"  # e.g., docker.io/yourusername
   ```

2. Update the image in `simple-app/k8s/deployment.yaml`:
   ```yaml
   image: your-registry/argocd-demo-app:latest
   ```

3. Build and push the image:
   ```bash
   ./build-and-push.sh
   ```

### 3. Deploy with ArgoCD

1. Apply the ArgoCD application:
   ```bash
   kubectl apply -f argocd-app.yaml
   ```

2. Check the application status in ArgoCD UI (http://localhost:8080)

### 4. Access Your Application

The application will be available on NodePort 30080:
```bash
kubectl get svc argocd-demo-app-service
```

## Demonstrating GitOps

### Making Changes

1. **Change Colors**: Modify the CSS in `simple-app/index.html`:
   ```css
   .color-1 { background-color: #ff0000; } /* Red */
   .color-2 { background-color: #00ff00; } /* Green */
   ```

2. **Change Text**: Update the HTML content:
   ```html
   <h1>🎨 Updated ArgoCD Demo App</h1>
   <div class="message">
     This is the updated version with new colors!
   </div>
   ```

3. **Change Version**: Update the version number:
   ```html
   <div class="version">
       Version: v1.1.0 | Deployed via ArgoCD
   </div>
   ```

### GitOps Workflow

1. Make your changes to the code
2. Build and push a new Docker image:
   ```bash
   ./build-and-push.sh
   ```
3. Commit and push your changes to Git:
   ```bash
   git add .
   git commit -m "Update app with new colors and text"
   git push origin main
   ```
4. ArgoCD will automatically detect the changes and redeploy the application

## Monitoring

- **ArgoCD UI**: Check application status at http://localhost:8080
- **Application Logs**: 
  ```bash
  kubectl logs -l app=argocd-demo-app
  ```
- **Service Status**:
  ```bash
  kubectl get pods -l app=argocd-demo-app
  kubectl get svc argocd-demo-app-service
  ```

## Troubleshooting

1. **Image Pull Errors**: Ensure your Docker image is accessible and the registry credentials are configured
2. **Sync Issues**: Check ArgoCD application logs for sync errors
3. **Service Not Accessible**: Verify the NodePort service is properly configured

## Next Steps

- Add more complex applications
- Implement blue-green deployments
- Add monitoring and logging
- Set up different environments (dev, staging, prod)
