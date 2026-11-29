#!/usr/bin/env bash
# Installs kind (and kubectl if missing) inside the Codespace.
set -euo pipefail

if ! command -v kind >/dev/null; then
  curl -fsSLo /tmp/kind https://kind.sigs.k8s.io/dl/v0.25.0/kind-linux-amd64
  sudo install -m 0755 /tmp/kind /usr/local/bin/kind
fi

if ! command -v kubectl >/dev/null; then
  curl -fsSLo /tmp/kubectl "https://dl.k8s.io/release/$(curl -fsSL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
  sudo install -m 0755 /tmp/kubectl /usr/local/bin/kubectl
fi

pip install -r app/requirements-dev.txt
chmod +x scripts/*.sh
echo "Setup done: $(docker --version) | $(kind --version) | kubectl $(kubectl version --client -o json | python3 -c 'import sys,json;print(json.load(sys.stdin)["clientVersion"]["gitVersion"])')"
