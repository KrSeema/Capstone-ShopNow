#!/usr/bin/env bash
set -euo pipefail

REGION="ap-southeast-2"
CLUSTER="seema-shopnow-eks"
NODEGROUP="seema-shopnow-nodes"
NAMESPACE="seema-shopnow"

echo "===== ShopNow Infrastructure Tests ====="

STATUS=$(aws eks describe-cluster \
  --name "$CLUSTER" \
  --region "$REGION" \
  --query 'cluster.status' --output text)

[[ "$STATUS" == "ACTIVE" ]]
echo "PASS: EKS cluster is ACTIVE"

STATUS=$(aws eks describe-nodegroup \
  --cluster-name "$CLUSTER" \
  --nodegroup-name "$NODEGROUP" \
  --region "$REGION" \
  --query 'nodegroup.status' --output text)

[[ "$STATUS" == "ACTIVE" ]]
echo "PASS: EKS node group is ACTIVE"

kubectl get nodes -o json | python3 -c '
import json, sys
nodes = json.load(sys.stdin)["items"]
assert len(nodes) == 2, "Expected two worker nodes"
for node in nodes:
    assert any(
        c["type"] == "Ready" and c["status"] == "True"
        for c in node["status"]["conditions"]
    ), "Worker node is not Ready"
print("PASS: Both worker nodes are Ready")
'

for app in frontend backend admin; do
  aws ecr describe-repositories \
    --repository-names "seema-shopnow/$app" \
    --region "$REGION" >/dev/null
  echo "PASS: $app ECR repository exists"
done

kubectl get pvc -n "$NAMESPACE" -o json | python3 -c '
import json, sys
claims = json.load(sys.stdin)["items"]
assert claims, "No persistent volume claims found"
assert all(c["status"]["phase"] == "Bound" for c in claims)
print("PASS: Persistent storage is Bound")
'

terraform -chdir=terraform init -backend=false -input=false -no-color
terraform -chdir=terraform validate -no-color
echo "PASS: Terraform configuration is valid"

echo "===================================="
echo "Infrastructure tests passed: 8/8"
echo "===================================="
