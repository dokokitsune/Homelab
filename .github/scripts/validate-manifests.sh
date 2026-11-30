#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."
manifest_dir=$(mktemp -d "${RUNNER_TEMP:-/tmp}/homelab-manifests.XXXXXX")
roots=(
  clusters/base/flux-system
  infrastructure/controllers
  infrastructure/configs
  apps
  monitoring/controllers
)

for root in "${roots[@]}"; do
  printf 'Rendering %s\n' "$root"
  rendered="$manifest_dir/${root//\//-}.yaml"
  kustomize build "$root" > "$rendered"
  # Validate built-in Kubernetes resources. CRs without published schemas are
  # counted as skipped; API admission and reconciliation validate them on deploy.
  kubeconform -strict -summary -ignore-missing-schemas \
    -kubernetes-version 1.35.0 "$rendered"
done
