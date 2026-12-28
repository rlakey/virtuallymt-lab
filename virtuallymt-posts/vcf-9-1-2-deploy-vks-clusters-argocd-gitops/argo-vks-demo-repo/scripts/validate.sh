#!/usr/bin/env bash
set -euo pipefail

TARGETS=(
  infrastructure/clusters/argo-vks-demo/namespace-resources
)

for dir in infrastructure/clusters/argo-vks-demo/*; do
  [ -d "$dir" ] || continue
  [ "$(basename "$dir")" = "namespace-resources" ] && continue
  TARGETS+=("$dir")
  [ -d "$dir/apps" ] && TARGETS+=("$dir/apps")
done

for dir in "${TARGETS[@]}"; do
  echo "==> Validating $dir"
  OUT=$(kubectl kustomize "$dir")
  if echo "$OUT" | grep -qE "replace-me|REPLACEME"; then
    echo "ERROR: Unresolved placeholder in $dir" >&2
    exit 1
  fi
done

echo "All ${#TARGETS[@]} Kustomize builds clean!"