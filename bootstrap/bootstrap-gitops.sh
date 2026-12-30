#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required" >&2; exit 1; }

echo "==> Applying AppProject"
kubectl apply -f "${ROOT_DIR}/argocd/projects/platform.yaml"

echo "==> Applying root Application (app-of-apps)"
kubectl apply -f "${ROOT_DIR}/bootstrap/root-app.yaml"

echo "==> Waiting for root Application to sync"
kubectl -n argocd wait --for=jsonpath='{.status.sync.status}'=Synced application/platform-root --timeout=180s || true

echo
echo "Platform GitOps bootstrap complete."
kubectl -n argocd get applications
