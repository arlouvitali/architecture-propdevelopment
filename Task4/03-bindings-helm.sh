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
echo "    Stage:  bindings (RoleBinding/ClusterRoleBinding)"

helm upgrade --install "${RELEASE_NAME}" "${CHART_DIR}" \
  --namespace "${RELEASE_NS}" \
  --create-namespace \
  --reuse-values \
  --set enableBindings=true

echo
echo "RoleBindings created per values.yaml (.Values.roleBindings)."
echo
echo "Verify:"
echo "  kubectl -n client-zone get rolebindings"
echo "  kubectl -n accounting get rolebindings"
echo "  kubectl -n owner-zone get rolebindings"
echo
echo "Permission checks via impersonation examples:"
echo "  kubectl auth can-i --as=system:serviceaccount:client-zone:alice --namespace client-zone get pods"
echo "  kubectl auth can-i --as=system:serviceaccount:accounting:bob --namespace accounting get secrets"
echo "  kubectl auth can-i --as=system:serviceaccount:owner-zone:charlie --namespace owner-zone get secrets"
