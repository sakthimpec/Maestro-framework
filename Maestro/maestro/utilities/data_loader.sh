#!/usr/bin/env bash
# =============================================================================
# DATA LOADER — Resolves test data for the target environment
# =============================================================================
# Usage: source maestro/utilities/data_loader.sh [dev|sit|uat|prod]
#
# Loads environment-specific YAML test data and exports values as shell
# environment variables so Maestro flows can reference them via ${VAR}.
#
# Sensitive values are NEVER logged. They are masked in CI output.
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

TARGET_ENV="${1:-${APP_ENV:-dev}}"
TESTDATA_DIR="$PROJECT_ROOT/maestro/testdata/$TARGET_ENV"

# Validate environment
if [[ ! -d "$TESTDATA_DIR" ]]; then
  echo "[ERROR] Test data directory not found: $TESTDATA_DIR"
  echo "[ERROR] Valid environments: dev, sit, uat, prod"
  exit 1
fi

echo "[DATA_LOADER] Loading test data for environment: $TARGET_ENV"

# ── Resolve secrets: prefer env vars, fall back to .env file ──────────────
ENV_FILE="$PROJECT_ROOT/.env.$TARGET_ENV"
if [[ -f "$ENV_FILE" ]]; then
  # shellcheck disable=SC1090
  set -a
  source "$ENV_FILE"
  set +a
  echo "[DATA_LOADER] Loaded: .env.$TARGET_ENV"
else
  echo "[DATA_LOADER] No .env.$TARGET_ENV found — relying on pre-set environment variables"
fi

# ── Export standard framework variables ────────────────────────────────────
export APP_ENV="$TARGET_ENV"
export TESTDATA_DIR
export FRAMEWORK_VERSION="1.0.0"

# ── Parse active environment config from environments.yaml ────────────────
ENV_CONFIG="$PROJECT_ROOT/maestro/configs/environments.yaml"
if command -v python3 &>/dev/null; then
  TIMEOUT_MS=$(python3 -c "
import sys
try:
  import yaml
  with open('$ENV_CONFIG') as f:
    config = yaml.safe_load(f)
  print(config['environments']['$TARGET_ENV']['timeout_ms'])
except Exception:
  print(15000)
" 2>/dev/null || echo "15000")
  export MAESTRO_TIMEOUT_MS="$TIMEOUT_MS"
fi

# ── Security: validate no hardcoded secrets in test data ───────────────────
"$SCRIPT_DIR/security_scan.sh" "$TESTDATA_DIR" || {
  echo "[SECURITY] Test data security scan FAILED — aborting"
  exit 1
}

echo "[DATA_LOADER] Environment ready: $TARGET_ENV"
echo "[DATA_LOADER] Test data directory: $TESTDATA_DIR"
