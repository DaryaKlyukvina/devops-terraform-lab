set -eo pipefail
source ./env.sh
test "$(kubectl config current-context)" = kind-darya-lab
for image in grafana/grafana:13.4.0 prom/prometheus:v3.17.0 python:3.13-alpine; do
  docker image save --platform linux/amd64 "$image" | docker exec -i darya-lab-control-plane ctr -n k8s.io images import --platform linux/amd64 -
done
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring create secret generic grafana-admin --from-file=password=.local/password --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring create configmap dashboard --from-file=dashboard.json --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring create configmap exporter --from-file=exporter.py --dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring apply -f monitoring.yaml
kubectl -n monitoring rollout restart deployment
kubectl -n monitoring rollout status deployment --timeout=240s
