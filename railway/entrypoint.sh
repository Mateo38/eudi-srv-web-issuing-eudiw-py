#!/bin/bash
set -e

CONFIG="/app/railway/config_issuer_backend.yaml"

# Substitute URLs from environment variables if set
if [ -n "$SERVICE_URL" ]; then
  sed -i "s|service_url:.*|service_url: \"$SERVICE_URL\"|" "$CONFIG"
  sed -i "s|base_url: \"https://eudi-issuer-production.up.railway.app/oidc\"|base_url: \"$SERVICE_URL/oidc\"|" "$CONFIG"
  sed -i "s|take_url:.*|take_url: \"$SERVICE_URL/token_status_list/take\"|" "$CONFIG"
  sed -i "s|set_url:.*|set_url: \"$SERVICE_URL/token_status_list/set\"|" "$CONFIG"
fi

if [ -n "$FRONTEND_URL" ]; then
  sed -i "s|wallet_tester_url:.*|wallet_tester_url: \"$FRONTEND_URL\"|" "$CONFIG"
  sed -i "s|url: \"https://eudi-issuer-frontend-production.up.railway.app\"|url: \"$FRONTEND_URL\"|" "$CONFIG"
  sed -i "s|user_verify_endpoint:.*|user_verify_endpoint: \"$FRONTEND_URL/oidc/verify/user\"|" "$CONFIG"
fi

if [ -n "$VERIFIER_URL" ]; then
  sed -i "s|dynamic_presentation_url:.*|dynamic_presentation_url: \"$VERIFIER_URL/ui/presentations\"|" "$CONFIG"
fi

# Create log directory
mkdir -p /tmp/logs

# Export config path
export ISSUER_CONFIG_PATH="$CONFIG"

# Start Flask on the correct port (Railway uses $PORT)
exec flask run --host=0.0.0.0 --port="${PORT:-5000}"
