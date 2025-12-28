#!/usr/bin/env bash
set -euo pipefail

NS="${1:-task5}"
RELEASE="${2:-nginx-fourapps}"

# Resolve paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHART_DIR="${SCRIPT_DIR}/helm-nginx-4apps"

# Prereq checks
if ! command -v kubectl >/dev/null 2>&1; then
  echo "kubectl is required but not found in PATH" >&2
  exit 1
fi
if ! command -v helm >/dev/null 2>&1; then
  echo "helm is required but not found in PATH" >&2
  exit 1
fi

echo "[*] Using namespace: ${NS}"
kubectl get ns "${NS}" >/dev/null 2>&1 || kubectl create namespace "${NS}"

echo "[*] Installing/Upgrading Helm release: ${RELEASE}"
helm upgrade --install "${RELEASE}" "${CHART_DIR}" -n "${NS}"

echo "[*] Waiting for pods to become Ready..."
set +e
kubectl -n "${NS}" rollout status deploy/front-end-app --timeout=120s
kubectl -n "${NS}" rollout status deploy/back-end-api-app --timeout=120s
kubectl -n "${NS}" rollout status deploy/admin-front-end-app --timeout=120s
kubectl -n "${NS}" rollout status deploy/admin-back-end-api-app --timeout=120s
set -e

echo
echo "[*] Current services in namespace ${NS}:"
kubectl -n "${NS}" get svc
echo
echo "[*] Current pods in namespace ${NS}:"
kubectl -n "${NS}" get pods -o wide

echo
echo "[i] To apply NetworkPolicies for Task5:"
echo "    kubectl -n ${NS} apply -f ${SCRIPT_DIR}/non-admin-api-allow.yaml"
