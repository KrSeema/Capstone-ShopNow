#!/usr/bin/env bash
set -euo pipefail

NAMESPACE="seema-shopnow"
BASE_URL="http://127.0.0.1:18080"
PASSED=0

echo "===== ShopNow Application Tests ====="

kubectl port-forward svc/frontend 18080:80 \
  -n "$NAMESPACE" >/tmp/shopnow-test-forward.log 2>&1 &

PF_PID=$!
trap 'kill "$PF_PID" 2>/dev/null || true' EXIT

echo "Waiting for application connectivity..."

READY=0

for attempt in {1..30}; do
  if curl -fs --max-time 3 "$BASE_URL/health" >/dev/null 2>&1; then
    READY=1
    break
  fi
  sleep 2
done

if [ "$READY" -ne 1 ]; then
  echo "FAIL: Application connectivity timed out"
  cat /tmp/shopnow-test-forward.log
  exit 1
fi

echo "PASS: Frontend health check"
PASSED=$((PASSED + 1))

curl -fsS --max-time 15 \
  "$BASE_URL/seema/" >/dev/null

echo "PASS: Frontend homepage"
PASSED=$((PASSED + 1))

curl -fsS --max-time 15 \
  "$BASE_URL/seema/api/health" >/dev/null

echo "PASS: Backend API health"
PASSED=$((PASSED + 1))

curl -fsS --max-time 20 \
  "$BASE_URL/seema/api/products" |
python3 -c '
import json
import sys

response = json.load(sys.stdin)
products = response["products"]
assert isinstance(products, list), "Invalid product response"
assert len(products) > 0, "No products returned"

for product in products:
    for field in ("name", "price", "image"):
        assert field in product, f"Missing field: {field}"
    assert product["image"], "Empty image URL"

print(f"PASS: {len(products)} products retrieved and validated")
'

PASSED=$((PASSED + 1))

echo "===================================="
echo "Application tests passed: $PASSED/4"
echo "===================================="
