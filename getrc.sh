#!/bin/bash

set -e

# ===== INPUT =====
NAMESPACE="$1"

if [[ -z "$NAMESPACE" ]]; then
  echo "Usage: $0 <namespace>"
  exit 1
fi

# ===== CONFIG =====
BASE_DOMAIN="app.pcd.platform9.com/keystone/v3"
OUTPUT_FILE="${NAMESPACE}.rc"

# ===== FETCH PASSWORD =====
echo "Fetching OS_PASSWORD for namespace: $NAMESPACE ..."
OS_PASSWORD=$(resmgr=$(kubectl get po -n $NAMESPACE -l du-app=resmgr -o jsonpath='{.items[0].metadata.name}');kubectl -n $NAMESPACE exec -it $resmgr -c resmgr -- consul-dump-yaml --start-key customers/$CUSTOMER_ID | grep infra_password | awk '{print $2}')

if [[ -z "$OS_PASSWORD" ]]; then
  echo "Failed to fetch OS_PASSWORD"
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
export OS_REGION_NAME=Pune
export OS_USER_DOMAIN_NAME=Default
export OS_PROJECT_DOMAIN_NAME=Default
export OS_PROJECT_NAME=services
export OS_INTERFACE=public
EOF

# ===== PERMISSIONS =====
chmod 600 "$OUTPUT_FILE"

echo "RC file created: $OUTPUT_FILE"
