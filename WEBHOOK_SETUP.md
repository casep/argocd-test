# ArgoCD Webhook Setup Guide

This guide explains how to set up webhooks to automatically trigger ArgoCD deployments when Git changes are pushed.

## 🎯 **What Webhooks Do**

Webhooks allow ArgoCD to automatically detect Git changes and trigger deployments without manual intervention. When you push to Git, the webhook notifies ArgoCD, which then syncs your application.

## 🔗 **Method 1: GitHub Webhook (Recommended)**

### Step 1: Get ArgoCD Webhook URL

Since you're using port-forwarding, your webhook URL is:
```
https://localhost:8080/api/webhook
```

**Note**: For production, you'll need to expose ArgoCD server externally or use a service like ngrok.

### Step 2: Configure GitHub Webhook

1. **Go to your GitHub repository**: `https://github.com/heshand/argocd-test`
2. **Navigate to**: `Settings` → `Webhooks`
3. **Click**: `Add webhook`
4. **Configure the webhook**:
   - **Payload URL**: `https://localhost:8080/api/webhook`
   - **Content type**: `application/json`
   - **Secret**: Create a secure secret (e.g., `my-secret-key`)
   - **Events**: Select `Just the push event`
   - **Active**: ✅ Checked
5. **Click**: `Add webhook`

### Step 3: Test the Webhook

1. **Make a change** to your repository:
   ```bash
   # Edit a file
   echo "# Test webhook" >> README.md
   
   # Commit and push
   git add .
   git commit -m "Test webhook trigger"
   git push origin main
   ```

2. **Check GitHub webhook delivery**:
   - Go to your webhook in GitHub
   - Click on the webhook
   - Check "Recent Deliveries" tab
   - Look for successful delivery (green checkmark)

3. **Check ArgoCD sync**:
   ```bash
   # Check application status
   argocd app list -n argocd
   
   # Check sync history
   argocd app get argocd-demo-app -n argocd
   ```

## 🔗 **Method 2: GitLab Webhook**

### Step 1: Configure GitLab Webhook

1. **Go to your GitLab project**
2. **Navigate to**: `Settings` → `Webhooks`
3. **Configure**:
   - **URL**: `https://localhost:8080/api/webhook`
   - **Secret Token**: Create a secure token
   - **Triggers**: Select `Push events`
4. **Click**: `Add webhook`

## 🔗 **Method 3: Bitbucket Webhook**

### Step 1: Configure Bitbucket Webhook

1. **Go to your Bitbucket repository**
2. **Navigate to**: `Repository settings` → `Webhooks`
3. **Click**: `Add webhook`
4. **Configure**:
   - **Title**: `ArgoCD Webhook`
   - **URL**: `https://localhost:8080/api/webhook`
   - **Triggers**: Select `Repository push`
5. **Click**: `Create`

## 🔧 **Advanced Webhook Configuration**

### Custom Webhook Secret

If you want to use a custom secret for security:

1. **Create a Kubernetes secret**:
   ```bash
   kubectl create secret generic webhook-secret \
     --from-literal=webhook-secret-key=your-secret-here \
     -n argocd
   ```

2. **Update ArgoCD server configuration** to use this secret

### Webhook Authentication

For production environments, consider:
- **HTTPS with valid certificates**
- **IP whitelisting** (GitHub's IP ranges)
- **Webhook secret validation**
- **Rate limiting**

## 🚨 **Troubleshooting Webhooks**

### Common Issues

#### 1. Webhook Not Delivering
- **Check GitHub webhook delivery logs**
- **Verify webhook URL is accessible**
- **Check ArgoCD server logs**:
  ```bash
  kubectl logs -n argocd deployment/argocd-demo-argocd-server | grep webhook
  ```

#### 2. ArgoCD Not Syncing
- **Check application sync policy**:
  ```bash
  argocd app get argocd-demo-app -n argocd -o yaml | grep -A 10 syncPolicy
  ```
- **Verify webhook is enabled**:
  ```bash
  kubectl get applications argocd-demo-app -n argocd -o yaml | grep -A 5 syncPolicy
  ```

#### 3. Port Forwarding Issues
- **Ensure ArgoCD port-forward is running**:
  ```bash
  kubectl port-forward service/argocd-demo-server -n argocd 8080:443
  ```
- **Check if port is available**:
  ```bash
  lsof -i :8080
  ```

### Debug Commands

```bash
# Check webhook delivery in GitHub
# Go to Settings → Webhooks → Click webhook → Recent Deliveries

# Check ArgoCD application status
argocd app list -n argocd

# Check application sync history
argocd app get argocd-demo-app -n argocd

# Check ArgoCD server logs
kubectl logs -n argocd deployment/argocd-demo-argocd-server | grep -i webhook

# Test webhook manually (if needed)
curl -X POST https://localhost:8080/api/webhook \
  -H "Content-Type: application/json" \
  -d '{"ref":"refs/heads/main","repository":{"name":"argocd-test"}}'
```

## 🌐 **Production Considerations**

### External Access
For production, you'll need to expose ArgoCD server externally:

1. **LoadBalancer Service**:
   ```yaml
   server:
     service:
       type: LoadBalancer
   ```

2. **Ingress Configuration**:
   ```yaml
   server:
     ingress:
       enabled: true
       hosts:
         - argocd.yourdomain.com
   ```

3. **Use ngrok for testing**:
   ```bash
   # Install ngrok
   brew install ngrok
   
   # Create tunnel
   ngrok http 8080
   
   # Use the ngrok URL as webhook URL
   ```

### Security Best Practices
- **Use HTTPS** for all webhook URLs
- **Implement webhook secret validation**
- **Limit webhook access** to necessary repositories
- **Monitor webhook delivery** and failures
- **Implement rate limiting** to prevent abuse

## 📊 **Monitoring Webhooks**

### Check Webhook Status
```bash
# GitHub: Settings → Webhooks → Check delivery status
# GitLab: Settings → Webhooks → Check delivery status
# Bitbucket: Repository settings → Webhooks → Check delivery status
```

### ArgoCD Monitoring
```bash
# Check application sync status
argocd app list -n argocd

# View sync history
argocd app get argocd-demo-app -n argocd

# Check recent events
kubectl get events -n demo-app --sort-by='.lastTimestamp'
```

## 🎯 **Quick Test Workflow**

1. **Set up webhook** in your Git provider
2. **Make a small change** to your repository
3. **Commit and push**:
   ```bash
   echo "# Webhook test $(date)" >> README.md
   git add .
   git commit -m "Test webhook trigger"
   git push origin main
   ```
4. **Check webhook delivery** in your Git provider
5. **Verify ArgoCD sync** in the UI or CLI
6. **Check application deployment**:
   ```bash
   kubectl get pods -n demo-app
   curl http://localhost:8081
   ```

---

**Happy Webhook-ing! 🚀**
