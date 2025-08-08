# ArgoCD GitOps Demo Guide

A quick reference guide for demonstrating GitOps principles with ArgoCD.

## 🎯 Demo Overview

**Goal**: Show how changes to Git automatically trigger deployments through ArgoCD

**Duration**: 10-15 minutes

## 🚀 Demo Setup (Before Presentation)

### 1. Start the Demo
```bash
# Deploy ArgoCD (if not already running)
./deploy-argocd.sh

# Deploy the demo application
./deploy-to-minikube.sh
```

### 2. Verify Everything is Working
```bash
# Check ArgoCD status
argocd app list

# Check application status
kubectl get pods -l app=argocd-demo-app -n demo-app

# Access the application
minikube service argocd-demo-app-service -n demo-app

# Check ArgoCD is running in argocd namespace
kubectl get pods -n argocd | grep argocd-demo-server
```

## 🎬 Demo Script

### Introduction (2 minutes)
- "Today I'll demonstrate GitOps principles using ArgoCD"
- "GitOps means using Git as the single source of truth for deployments"
- "When we make changes to Git, ArgoCD automatically deploys them"

### Show Current State (2 minutes)
1. **Open ArgoCD UI**: `http://localhost:8080` (admin/admin123)
2. **Show application status**: Synced and Healthy
3. **Open demo app**: `minikube service argocd-demo-app-service`
4. **Point out**: "This is our current application state"

### Make Changes (5 minutes)
1. **Edit the application**:
   ```bash
   # Open simple-app/index.html in your editor
   # Change colors, text, or version number
   ```

2. **Build and push new image**:
   ```bash
   # Update build-and-push.sh with your registry
   ./build-and-push.sh
   ```

3. **Update deployment**:
   ```bash
   # Edit simple-app/k8s/deployment.yaml
   # Change image to your new image
   ```

4. **Commit and push to Git**:
   ```bash
   git add .
   git commit -m "Update app with new colors and text"
   git push origin main
   ```

### Show GitOps in Action (3 minutes)
1. **Watch ArgoCD UI**: Application status changes to "OutOfSync"
2. **Show automatic sync**: Status changes back to "Synced"
3. **Refresh demo app**: Show the changes are live
4. **Point out**: "No manual deployment needed - Git triggered everything"

### Key Points to Emphasize
- ✅ **Declarative**: Everything is defined in Git
- ✅ **Automated**: No manual deployment steps
- ✅ **Auditable**: All changes tracked in Git history
- ✅ **Reversible**: Can rollback to any previous state

## 🎨 Demo Variations

### Quick Demo (5 minutes)
- Use pre-built images
- Make simple text changes only
- Focus on the GitOps workflow

### Advanced Demo (15 minutes)
- Build custom Docker images
- Show multiple environment deployments
- Demonstrate rollback capabilities

### Interactive Demo
- Let audience suggest changes
- Make changes live during presentation
- Show real-time sync in ArgoCD UI

## 🔧 Troubleshooting During Demo

### Common Issues
1. **Application not syncing**
   ```bash
   argocd app sync argocd-demo-app
   ```

2. **Image pull errors**
   - Use public images for demo
   - Check registry credentials

3. **Service not accessible**
   ```bash
   minikube service argocd-demo-app-service
   ```

### Backup Plans
- Have screenshots ready
- Prepare video recording
- Use pre-recorded demo if needed

## 📊 Demo Metrics

Track these during your demo:
- **Setup time**: How long to get everything running
- **Sync time**: How fast ArgoCD detects and deploys changes
- **Audience engagement**: Questions and reactions

## 🎯 Demo Success Criteria

**Successful demo when:**
- ✅ Application deploys automatically from Git
- ✅ Changes are visible in the web app
- ✅ Audience understands GitOps benefits
- ✅ Questions about implementation details

## 📚 Follow-up Resources

After the demo, provide:
- Repository link for hands-on practice
- ArgoCD documentation
- GitOps learning resources
- Contact information for questions

---

**Remember**: Keep it simple, focus on the workflow, and emphasize the automation benefits!
