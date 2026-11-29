#!/usr/bin/env bash
# Run the whole stack locally on a free kind cluster (no AWS cost).
# Needs: docker, kind, kubectl.
set -euo pipefail

CLUSTER=demo
IMAGE=cloud-devops-demo:local

cd "$(dirname "$0")/.."

echo "==> Building image"
docker build --build-arg APP_VERSION=local -t "$IMAGE" app

echo "==> Creating kind cluster (skipped if it exists)"
kind get clusters | grep -qx "$CLUSTER" || kind create cluster --name "$CLUSTER"

echo "==> Loading image into the cluster"
kind load docker-image "$IMAGE" --name "$CLUSTER"

echo "==> Deploying"
kubectl apply -f k8s/namespace.yaml
sed "s|IMAGE_PLACEHOLDER|$IMAGE|; s|VERSION_PLACEHOLDER|local|" k8s/deployment.yaml | kubectl apply -f -
kubectl apply -f k8s/service.yaml
kubectl rollout status deployment/demo-api -n demo --timeout=120s

echo "==> Done. In another terminal run:"
echo "    kubectl port-forward svc/demo-api 8080:80 -n demo"
echo "    curl localhost:8080"
