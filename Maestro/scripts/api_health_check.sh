#!/usr/bin/env bash
# =============================================================================
# API HEALTH CHECK — Pre-flight Backend Validation
# =============================================================================
# Verifies backend APIs are reachable before starting UI test execution.
# Prevents misleading UI test failures caused by backend downtime.
#
# Usage: ./scripts/api_health_check.sh [env]
# Returns: 0 (healthy) or 1 (unhealthy)
# =============================================================================

set -euo pipefail

ENV="${1:-${APP_ENV:-dev}}"
CONFIG_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/maestro/configs/environments.yaml"
MAX_RETRIES=3
RETRY_DELAY=5
EXIT_CODE=0

# ── Parse base URL from environments.yaml ─────────────────────────────────
if command -v python3 &>/dev/null; then
  BASE_URL=$(python3 -c "
import sys
try:
  import yaml
  with open('$CONFIG_FILE') as f:
    config = yaml.safe_load(f)
  print(config['environments']['$ENV']['base_url'])
except Exception as e:
  print('')
" 2>/dev/null || echo "")
else
  BASE_URL=""
fi

if [[ -z "$BASE_URL" ]]; then
  echo "[HEALTH] Cannot determine base URL for '$ENV' — skipping health check"
  exit 0
fi

HEALTH_URL="${BASE_URL}/health"

echo "[HEALTH] Checking API availability: $HEALTH_URL"

check_endpoint() {
  local url="$1"
  local attempt=1

  while [[ $attempt -le $MAX_RETRIES ]]; do
    HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" \
      --connect-timeout 10 \
      --max-time 15 \
      "$url" 2>/dev/null || echo "000")

    if [[ "$HTTP_CODE" =~ ^(200|201|204)$ ]]; then
      echo "[HEALTH] ✓ $url responded with HTTP $HTTP_CODE"
      return 0
    fi

    echo "[HEALTH] Attempt $attempt/$MAX_RETRIES — HTTP $HTTP_CODE from $url"
    attempt=$((attempt + 1))
    [[ $attempt -le $MAX_RETRIES ]] && sleep $RETRY_DELAY
  done

  echo "[HEALTH] ✗ $url unreachable after $MAX_RETRIES attempts"
  return 1
}

check_endpoint "$HEALTH_URL" || EXIT_CODE=1

if [[ $EXIT_CODE -ne 0 ]]; then
  echo "[HEALTH] FAILED — Backend not reachable. Aborting test run."
  echo "[HEALTH] Verify: VPN connected? Environment up? Correct env selected?"
else
  echo "[HEALTH] PASSED — Backend is reachable."
fi

exit $EXIT_CODE
