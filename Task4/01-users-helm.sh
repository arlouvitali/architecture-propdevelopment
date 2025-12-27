#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHART_DIR="${SCRIPT_DIR}/helm-rbac"
VALUES_FILE="${CHART_DIR}/values.yaml"
RELEASE_NAME="rbac-propdev"
RELEASE_NS="rbac-system"

echo "==> Installing/Upgrading Helm release '${RELEASE_NAME}' in namespace '${RELEASE_NS}'"
echo "    Chart:  ${CHART_DIR}"
echo "    Values: ${VALUES_FILE}"
echo "    Stage:  users (namespaces + ServiceAccounts)"

helm upgrade --install "${RELEASE_NAME}" "${CHART_DIR}" \
  --namespace "${RELEASE_NS}" \
  --create-namespace \
  --reuse-values \
  --set enableUsers=true

echo
echo "Resources to be created at this stage:"
echo "  - Namespaces listed in values.yaml (.Values.namespaces)"
echo "  - ServiceAccounts listed in values.yaml (.Values.serviceAccounts)"
echo
echo "Verify:"
echo "  kubectl get ns"
echo "  kubectl -n client-zone get sa"
echo "  kubectl -n accounting get sa"
echo "  kubectl -n owner-zone get sa"
