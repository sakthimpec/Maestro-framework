#!/usr/bin/env bash
# =============================================================================
# SECURITY SCAN — Hardcoded Credential & Sensitive Data Detector
# =============================================================================
# Fails the build if any test file contains hardcoded sensitive values.
# Called automatically by data_loader.sh and the CI quality gate.
#
# Usage: maestro/utilities/security_scan.sh [target_directory]
# Returns: 0 (pass) or 1 (fail)
# =============================================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${1:-$SCRIPT_DIR/../..}"
FINDINGS=0

echo "============================================================"
echo " SECURITY SCAN — Checking for hardcoded sensitive data"
echo " Target: $TARGET_DIR"
echo "============================================================"

# ── Patterns that should NEVER appear in source files ────────────────────
# Each entry: "DESCRIPTION|REGEX"
FORBIDDEN_PATTERNS=(
  # UK sort codes (must come from env vars)
  "Hardcoded sort code|[0-9]{2}-[0-9]{2}-[0-9]{2}"
  # UK account numbers (8 digits standalone in value position)
  "Hardcoded account number|account_number:\s*['\"]?[0-9]{8}['\"]?"
  # IBAN in value position
  "Hardcoded IBAN|iban:\s*['\"]?GB[0-9]{2}[A-Z0-9]{18}['\"]?"
  # BIC / SWIFT
  "Hardcoded BIC|bic:\s*['\"]?[A-Z]{6}[A-Z0-9]{2,5}['\"]?"
  # Passwords in value position (not env var references)
  "Hardcoded password|password:\s*['\"]?(?!\$\{)[A-Za-z0-9@#\$%!&]{6,}['\"]?"
  # PINs
  "Hardcoded PIN|pin:\s*['\"]?[0-9]{4,6}['\"]?"
  # UK mobile numbers
  "Hardcoded mobile|mobile_number:\s*['\"]?07[0-9]{9}['\"]?"
  # Customer/account IDs (numeric, 8+ digits in value)
  "Hardcoded customer ID|customer_id:\s*['\"]?[0-9]{8,}['\"]?"
  # API keys (common patterns)
  "API key pattern|api_key:\s*['\"]?[A-Za-z0-9_\-]{20,}['\"]?"
  # Generic secrets
  "Hardcoded secret|secret:\s*['\"]?(?!\$\{)[A-Za-z0-9_\-]{10,}['\"]?"
  # Bearer tokens
  "Bearer token|[Bb]earer [A-Za-z0-9\-._~+/]+=*"
  # Private key markers
  "Private key|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----"
)

# ── File types to scan ─────────────────────────────────────────────────────
SCAN_EXTENSIONS=("*.yaml" "*.yml" "*.json" "*.sh" "*.env" "*.properties" "*.xml" "*.js" "*.ts")

# ── Directories to exclude ─────────────────────────────────────────────────
EXCLUDE_DIRS=(".git" "node_modules" "vendor" "reports" "screenshots")

build_find_cmd() {
  local cmd="find $TARGET_DIR"
  for excl in "${EXCLUDE_DIRS[@]}"; do
    cmd+=" -not -path '*/$excl/*'"
  done
  cmd+=" \( "
  local first=true
  for ext in "${SCAN_EXTENSIONS[@]}"; do
    if $first; then first=false; else cmd+=" -o "; fi
    cmd+="-name '$ext'"
  done
  cmd+=" \)"
  echo "$cmd"
}

FILES=$(eval "$(build_find_cmd)" 2>/dev/null)

for file in $FILES; do
  # Skip .env.example and template files
  if [[ "$file" == *.example ]] || [[ "$file" == *template* ]]; then
    continue
  fi

  for pattern_entry in "${FORBIDDEN_PATTERNS[@]}"; do
    DESC="${pattern_entry%%|*}"
    REGEX="${pattern_entry##*|}"

    # Grep but exclude lines that are already using env var syntax ${...}
    MATCHES=$(grep -nP "$REGEX" "$file" 2>/dev/null | grep -vP '\$\{[A-Z_]+\}' | grep -vP '^[[:space:]]*#' || true)

    if [[ -n "$MATCHES" ]]; then
      echo ""
      echo "[FAIL] $DESC found in: $file"
      echo "$MATCHES" | while IFS= read -r line; do
        echo "       Line: $line"
      done
      FINDINGS=$((FINDINGS + 1))
    fi
  done
done

# ── .env files must not be committed ──────────────────────────────────────
ENV_FILES=$(find "$TARGET_DIR" -name ".env" -not -name ".env.example" -not -path "*/.git/*" 2>/dev/null || true)
if [[ -n "$ENV_FILES" ]]; then
  echo ""
  echo "[WARN] .env files detected (should be in .gitignore):"
  echo "$ENV_FILES"
fi

echo ""
echo "============================================================"
if [[ $FINDINGS -eq 0 ]]; then
  echo " SECURITY SCAN PASSED — No hardcoded sensitive data found"
  echo "============================================================"
  exit 0
else
  echo " SECURITY SCAN FAILED — $FINDINGS finding(s) detected"
  echo " All sensitive values must use environment variable syntax: \${VAR_NAME}"
  echo "============================================================"
  exit 1
fi
