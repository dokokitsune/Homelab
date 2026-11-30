#!/usr/bin/env bash
set -euo pipefail

# Install into the ephemeral workspace without sudo or a container runtime.
kustomize_version=5.8.2
kubeconform_version=0.8.0
tool_dir=$(mktemp -d "${RUNNER_TEMP:?RUNNER_TEMP must be set}/manifest-tools.XXXXXX")
mkdir -p "$tool_dir/bin" "$tool_dir/kustomize" "$tool_dir/kubeconform"

curl_flags=(--fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120)

cd "$tool_dir/kustomize"
kustomize_url="https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize/v${kustomize_version}"
curl "${curl_flags[@]}" "$kustomize_url/kustomize_v${kustomize_version}_linux_amd64.tar.gz" -o kustomize.tar.gz
curl "${curl_flags[@]}" "$kustomize_url/checksums.txt" -o checksums.txt
# Select only the exact asset; sha256sum checks both its name and content.
awk -v asset="kustomize_v${kustomize_version}_linux_amd64.tar.gz" '$2 == asset || $2 == "*" asset {print $1 "  kustomize.tar.gz"}' checksums.txt > selected-checksum.txt
test -s selected-checksum.txt
sha256sum --check selected-checksum.txt
tar -xzf kustomize.tar.gz kustomize
install -m 0755 kustomize "$tool_dir/bin/kustomize"

cd "$tool_dir/kubeconform"
kubeconform_url="https://github.com/yannh/kubeconform/releases/download/v${kubeconform_version}"
curl "${curl_flags[@]}" "$kubeconform_url/kubeconform-linux-amd64.tar.gz" -o kubeconform-linux-amd64.tar.gz
curl "${curl_flags[@]}" "$kubeconform_url/CHECKSUMS" -o CHECKSUMS
awk '$2 == "kubeconform-linux-amd64.tar.gz" || $2 == "*kubeconform-linux-amd64.tar.gz"' CHECKSUMS > selected-checksum.txt
test -s selected-checksum.txt
sha256sum --check selected-checksum.txt
tar -xzf kubeconform-linux-amd64.tar.gz kubeconform
install -m 0755 kubeconform "$tool_dir/bin/kubeconform"

printf '%s\n' "$tool_dir/bin" >> "${GITHUB_PATH:?GITHUB_PATH must be set}"
"$tool_dir/bin/kustomize" version
"$tool_dir/bin/kubeconform" -v
