#!/usr/bin/env bash
set -eo pipefail
cd "$(dirname "$0")"
source ./env.sh
if [ "$(docker inspect -f '{{.State.Running}}' darya-lab-control-plane)" = false ]; then
  docker start darya-lab-control-plane
fi
for n in {1..60}; do
  kubectl get nodes --request-timeout=3s 2>/dev/null && break
  sleep 2
done
kubectl wait --for=condition=Ready nodes --all --timeout=120s
kubectl -n monitoring rollout status deployment --timeout=150s
kubectl -n monitoring get pods,svc
git remote -v
terraform plan -no-color
curl -fsS --retry 10 --retry-connrefused --retry-delay 2 http://127.0.0.1:18080/metrics
echo "Grafana   http://127.0.0.1:3000/d/darya-lab"
echo "Prometheus http://127.0.0.1:9090/targets"
echo "Демо       http://127.0.0.1:18080/demo"
