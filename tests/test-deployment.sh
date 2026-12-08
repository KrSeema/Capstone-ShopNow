#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="seema-shopnow"

echo "===== ShopNow Deployment Tests ====="

for app in frontend backend admin; do
  kubectl rollout status deployment/shopnow-$app \
    -n "$NAMESPACE" --timeout=120s
  echo "PASS: $app deployment ready"
done

kubectl rollout status statefulset/mongo \
  -n "$NAMESPACE" --timeout=120s

echo "PASS: MongoDB StatefulSet ready"

for svc in frontend backend admin mongo; do
  kubectl get svc "$svc" -n "$NAMESPACE" >/dev/null
  echo "PASS: $svc service exists"
done

for app in frontend backend admin; do
  kubectl get hpa "shopnow-$app-hpa" \
    -n "$NAMESPACE" >/dev/null
  echo "PASS: $app HPA exists"
done

echo "===================================="
echo "Deployment tests passed: 11/11"
echo "===================================="
