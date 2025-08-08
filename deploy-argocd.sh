#! /bin/bash

# Deploy ArgoCD
kubectl create namespace argocd
helm repo add argoproj/argo-helm
helm repo add argo https://argoproj.github.io/argo-helm
helm repo list
vim argocd-custom-values.yaml
helm repo list
helm install argocd-demo argo/argo-cd -f argocd-custom-values.yaml
kubectl port-forward service/argocd-demo-server -n default 8080:443
kubectl -n default get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
kubectl port-forward service/argocd-demo-server -n default 8080:443