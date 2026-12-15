set -eo pipefail
source ./env.sh
node=kindest/node:v1.37.0@sha256:a1ed56cfb0e7b93589bdf97c8cd566405a265939e3620fc4f5de89adff580ae5
if ! kind get clusters | grep -Fxq darya-lab; then
  kind create cluster --name darya-lab --image "$node" --config kind.yaml --wait 180s
else
  kind export kubeconfig --name darya-lab
fi
kubectl wait --for=condition=Ready nodes --all --timeout=180s
