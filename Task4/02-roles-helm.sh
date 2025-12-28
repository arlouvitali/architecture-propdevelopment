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
echo "    Stage:  roles (ClusterRoles only)"

helm upgrade --install "${RELEASE_NAME}" "${CHART_DIR}" \
  --namespace "${RELEASE_NS}" \
  --create-namespace \
  --reuse-values \
  --set enableRoles=true

echo
echo "ClusterRoles created/updated:"
echo "  - propdev-readonly"
echo "  - propdev-configurer"
echo "  - propdev-privileged-ops"
echo
echo "Verify:"
echo "  kubectl get clusterroles | grep -E 'propdev-(readonly|configurer|privileged-ops)' || true"
