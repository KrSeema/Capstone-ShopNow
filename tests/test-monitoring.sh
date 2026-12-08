#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="monitoring"

echo "===== ShopNow Monitoring Tests ====="

for component in \
  shopnow-monitoring-grafana \
  shopnow-monitoring-kube-state-metrics \
  shopnow-monitoring-kube-pr-operator
do
  kubectl rollout status deployment/"$component" \
    -n "$NAMESPACE" --timeout=120s
  echo "PASS: $component is ready"
done

kubectl rollout status \
  daemonset/shopnow-monitoring-prometheus-node-exporter \
  -n "$NAMESPACE" --timeout=120s

echo "PASS: Prometheus node exporter is ready"

for resource in prometheus alertmanager servicemonitor prometheusrule scrapeconfig; do
  kubectl get "$resource" -n "$NAMESPACE" -o json |
  python3 -c '
import json, sys
assert json.load(sys.stdin)["items"], "No monitoring resources found"
'
  echo "PASS: $resource configuration exists"
done

kubectl get configmap -n "$NAMESPACE" \
  -l grafana_dashboard=1 -o json |
python3 -c '
import json, sys
assert json.load(sys.stdin)["items"], "No Grafana dashboards found"
'

echo "PASS: Grafana dashboard configuration exists"

echo "===================================="
echo "Monitoring tests passed: 10/10"
echo "===================================="
