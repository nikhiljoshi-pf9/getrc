#!/bin/bash

set -e

# ===== INPUT =====
read -rp "Enter Infra Region: " INFRA_REGION
read -rp "Enter Workload Region: " WORKLOAD_REGION

if [[ -z "$INFRA_REGION" || -z "$WORKLOAD_REGION" ]]; then
  echo "Both inputs are required"
  exit 1
fi

# ===== NAMESPACE =====
NAMESPACE="${INFRA_REGION}-${WORKLOAD_REGION}"

# ===== CONFIG =====
BASE_DOMAIN="app.pcd.platform9.com/keystone/v3"
OUTPUT_FILE="${NAMESPACE}.rc"

# ===== FETCH EXACT REGION NAME =====
echo "Fetching OS_REGION_NAME for namespace: $NAMESPACE ..."
EXACT_REGION_NAME=$(resmgr=$(kubectl get po -n $NAMESPACE -l du-app=resmgr -o jsonpath='{.items[0].metadata.name}'); \
kubectl -n $NAMESPACE exec -i $resmgr -c resmgr -- \
consul-dump-yaml --start-key customers/$CUSTOMER_ID | \
grep -i $WORKLOAD_REGION | grep -i region_id | awk '{print $2}' | tr -d '\r')

# ===== FETCH PASSWORD =====
echo "Fetching OS_PASSWORD for namespace: $NAMESPACE ..."
OS_PASSWORD=$(resmgr=$(kubectl get po -n $NAMESPACE -l du-app=resmgr -o jsonpath='{.items[0].metadata.name}'); \
kubectl -n $NAMESPACE exec -i $resmgr -c resmgr -- \
consul-dump-yaml --start-key customers/$CUSTOMER_ID | \
grep infra_password | awk '{print $2}' | tr -d '\r')

if [[ -z "$OS_PASSWORD" ]]; then
  echo "Failed to fetch OS_PASSWORD"
  exit 1
fi

if [[ -z "$EXACT_REGION_NAME" ]]; then
  echo "Failed to fetch OS_REGION_NAME"
  exit 1
fi

# ===== BUILD AUTH URL =====
OS_AUTH_URL="https://${NAMESPACE}.${BASE_DOMAIN}"

# ===== CREATE RC FILE =====
cat <<EOF > "$OUTPUT_FILE"
export OS_USERNAME=admin@platform9.net
export OS_PASSWORD=${OS_PASSWORD}
export OS_AUTH_URL=${OS_AUTH_URL}
export OS_AUTH_TYPE=password
export OS_IDENTITY_API_VERSION=3
export OS_REGION_NAME=${EXACT_REGION_NAME}
export OS_USER_DOMAIN_NAME=Default
export OS_PROJECT_DOMAIN_NAME=Default
export OS_PROJECT_NAME=admin
export OS_INTERFACE=public
EOF

# ===== PERMISSIONS =====
chmod 600 "$OUTPUT_FILE"

echo "RC file created: $OUTPUT_FILE"
