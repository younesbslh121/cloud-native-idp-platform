#!/bin/bash

set -euo pipefail

# Change to platform cluster
if [[ "$(kubectl config current-context)" != "kind-platform" ]]; then
    kubectl config use-context kind-platform || {
        echo "Failed to switch context to kind-platform"
        exit 1
    }
fi

NS=crossplane-system
REQUIRED_PROVIDERS=("provider-kubernetes" "provider-aws-sqs" "provider-aws-s3" "provider-aws-dynamodb" "provider-aws-sns" "provider-aws-lambda" "provider-aws-iam")
TIMEOUT=3600
INTERVAL=5
ELAPSED=0

if [ ! -f .env ]; then
    echo "❌ .env file not found at repository root. Copy .env.example to .env and fill in your AWS credentials."
    exit 1
fi

set -a
# shellcheck source=/dev/null
source .env
set +a

if [ -z "${AWS_ACCESS_KEY_ID:-}" ] || [ "${AWS_ACCESS_KEY_ID}" = "placeholder" ] || [ -z "${AWS_SECRET_ACCESS_KEY:-}" ] || [ "${AWS_SECRET_ACCESS_KEY}" = "placeholder" ]; then
    echo "❌ AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY must be set in .env"
    exit 1
fi

echo "Waiting for Crossplane to be ready..."
kubectl wait --for=condition=available --timeout=120s deployment -n "$NS" -l app.kubernetes.io/name=crossplane

echo "Ensuring AWS secret exists..."
AWS_CREDS=$(printf "[default]\naws_access_key_id = %s\naws_secret_access_key = %s\n" "${AWS_ACCESS_KEY_ID}" "${AWS_SECRET_ACCESS_KEY}")
kubectl create secret generic aws-secret -n "$NS" \
    --from-literal=creds="$AWS_CREDS" \
    --dry-run=client -o yaml | kubectl apply -f -

# Function to check if all required providers are healthy
check_providers_health() {
    for provider in "${REQUIRED_PROVIDERS[@]}"; do
        health_status=$(kubectl get providerrevisions.pkg.crossplane.io 2>/dev/null | grep "$provider" | awk '{print $2}' | head -n 1 || true)
        if [ "$health_status" != "True" ]; then
            echo "Provider $provider is not healthy yet. Waiting..."
            return 1
        fi
    done
    return 0
}

echo "Checking provider health status..."
while ! check_providers_health; do
    if [ "$ELAPSED" -ge "$TIMEOUT" ]; then
        echo "Timeout reached. Some providers did not become healthy in time."
        exit 1
    fi
    sleep $INTERVAL
    ELAPSED=$((ELAPSED + INTERVAL))
done

echo "All providers are healthy!"
echo "✅ Crossplane setup completed successfully! (Using real AWS resources)"
