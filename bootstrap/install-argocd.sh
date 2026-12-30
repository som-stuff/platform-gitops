#!/usr/bin/env bash
set -euo pipefail

# Installs Argo CD into the current kubectl context.
ARGOCD_VERSION="${ARGOCD_VERSION:-stable}"
NAMESPACE="${ARGOCD_NAMESPACE:-argocd}"

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required" >&2; exit 1; }

echo "==> Creating namespace ${NAMESPACE}"
kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

echo "==> Installing Argo CD (${ARGOCD_VERSION})"
kubectl apply --server-side --force-conflicts -n "${NAMESPACE}" -f \
  "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

echo "==> Waiting for argocd-server to become ready"
kubectl -n "${NAMESPACE}" rollout status deployment/argocd-server --timeout=300s

echo
echo "Argo CD is ready."
echo "Port-forward the UI:"
echo "  kubectl -n ${NAMESPACE} port-forward svc/argocd-server 8080:443"
echo "Initial admin password:"
echo "  kubectl -n ${NAMESPACE} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
