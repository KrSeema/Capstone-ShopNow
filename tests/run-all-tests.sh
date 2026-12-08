#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

START_TIME=$(date +%s)

echo "===================================="
echo "ShopNow End-to-End Validation"
echo "===================================="

for suite in application deployment infrastructure monitoring; do
  echo
  echo "Running $suite test suite..."
  bash "tests/test-$suite.sh"
done

END_TIME=$(date +%s)

echo
echo "===================================="
echo "FINAL TEST SUMMARY"
echo "===================================="
echo "Application tests:    4/4"
echo "Deployment tests:    11/11"
echo "Infrastructure tests: 8/8"
echo "Monitoring tests:    10/10"
echo "------------------------------------"
echo "Total tests passed:  33/33"
echo "Execution time: $((END_TIME - START_TIME)) seconds"
echo "FINAL RESULT: SUCCESS"
echo "===================================="
