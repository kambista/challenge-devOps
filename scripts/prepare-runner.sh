#!/usr/bin/env bash
# Solo en una VM nueva y desechable con Ubuntu 24.04 amd64.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get -o Acquire::Retries=3 update
apt-get -o Acquire::Retries=3 install -y docker.io git jq curl ca-certificates unzip shellcheck libicu74 libdigest-sha-perl
systemctl enable --now docker
useradd -m -s /bin/bash -G docker runner
cd /home/runner
curl -fsSL --retry 3 https://github.com/actions/runner/releases/download/v2.339.1/actions-runner-linux-x64-2.339.1.tar.gz -o runner.tar.gz
echo '54f810059f43463d2caf9d57fec2fc04fab8f57fd207c6d77be57ff7f07ba11f  runner.tar.gz' | sha256sum -c -
sudo -u runner tar xzf runner.tar.gz
base=https://dl.k8s.io/release/v1.36.0/bin/linux/amd64
curl -fsSL --retry 3 "$base/kubectl" -o kubectl
curl -fsSL --retry 3 "$base/kubectl.sha256" -o kubectl.sha256
echo "$(cat kubectl.sha256)  kubectl" | sha256sum -c -
install -m 755 kubectl /usr/local/bin/
sudo -u runner docker info >/dev/null
sudo -u runner ./bin/Runner.Listener --version
kubectl version --client
echo runner-ready
