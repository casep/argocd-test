#! /bin/bash

# Deploy ArgoCD
kubectl create namespace argocd
helm repo add argo https://argoproj.github.io/argo-helm
helm repo list
helm install argocd-demo argo/argo-cd -f argocd-custom-values.yaml -n argocd
kubectl port-forward service/argocd-demo-server -n argocd 8080:443
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d