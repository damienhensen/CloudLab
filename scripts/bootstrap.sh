#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

# Always use the Azure cluster, never the default kubectl context.
export KUBECONFIG="$PWD/infrastructure/ansible/kubeconfig.yaml"
[[ -s "$KUBECONFIG" ]] || { echo 'Azure kubeconfig is missing' >&2; exit 1; }
kubectl get node vm-cloudlab-control vm-cloudlab-worker >/dev/null

ARGOCD_VERSION=$(tr -d '[:space:]' < kubernetes/platform/argocd-version.txt)
[[ "$ARGOCD_VERSION" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo 'Expected a pinned Argo CD release tag' >&2; exit 1; }

# Platform configuration and prerequisites.
kubectl apply -f kubernetes/platform/traefik-config.yaml
for attempt in {1..60}; do
    if kubectl get gatewayclass traefik >/dev/null 2>&1; then break; fi
    sleep 5
done
kubectl wait --for=condition=Accepted gatewayclass/traefik --timeout=300s
kubectl apply -f kubernetes/namespace.yaml
for secret in acr-secret postgres-secret; do
    kubectl -n cloudlab get secret "$secret" >/dev/null || { echo "Missing secret: $secret (see README.md)" >&2; exit 1; }
done

kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

kubectl get secret monitoring-grafana -n monitoring >/dev/null || {
    echo "Missing Grafana secret (see README.md)" >&2
    exit 1
}

# Install the pinned Argo CD release.
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply --server-side -n argocd -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
kubectl wait --for=condition=Established crd/applications.argoproj.io --timeout=180s
kubectl rollout status deployment/argocd-server -n argocd --timeout=300s
kubectl rollout status deployment/argocd-repo-server -n argocd --timeout=300s

# If using a private Git repository, configure Argo CD read access first.
kubectl apply -f kubernetes/argocd/cloudlab.yaml
kubectl apply -f kubernetes/argocd/monitoring.yaml
kubectl get applications -n argocd
