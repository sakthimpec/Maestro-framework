#!/usr/bin/env bash
# =============================================================================
# QUALITY GATE — Full Pre-Release Validation
# =============================================================================
# Runs all quality checks in sequence. Fails build on any violation.
# Designed to run in CI before deploying to UAT or PROD.
#
# Usage: ./scripts/quality_gate.sh [env]
# =============================================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ENV="${1:-${APP_ENV:-sit}}"
FAILURES=0
REPORT=()

run_check() {
  local name="$1"
  local cmd="$2"
  echo ""
  echo "[ CHECK ] $name"
  echo "──────────────────────────────────────────────────────"
  if eval "$cmd"; then
    REPORT+=("✅  PASS  $name")
    echo "[ PASS ]"
  else
    REPORT+=("❌  FAIL  $name")
    echo "[ FAIL ] $name"
    FAILURES=$((FAILURES + 1))
  fi
}

echo "================================================================"
echo " QUALITY GATE — Enterprise Mobile Banking Framework"
echo " Environment : $ENV"
echo " Started     : $(date)"
echo "================================================================"

# 1. Security scan — no hardcoded credentials
run_check "Security Scan (hardcoded credentials)" \
  "chmod +x '$PROJECT_ROOT/maestro/utilities/security_scan.sh' && '$PROJECT_ROOT/maestro/utilities/security_scan.sh' '$PROJECT_ROOT'"

# 2. YAML syntax validation
run_check "YAML Syntax Validation" \
  "python3 -c \"
import yaml, sys, os
errors = []
for root, dirs, files in os.walk('$PROJECT_ROOT/maestro'):
  for f in files:
    if f.endswith('.yaml'):
      p = os.path.join(root, f)
      try: yaml.safe_load(open(p).read())
      except yaml.YAMLError as e: errors.append(f'{p}: {e}')
if errors:
  [print('FAIL:', e) for e in errors]
  sys.exit(1)
print(f'All YAML files valid ({len([f for r,d,fs in os.walk(\"$PROJECT_ROOT/maestro\") for f in fs if f.endswith(\".yaml\")])} files checked)')
\""

# 3. Environment config exists
run_check "Environment Config ($ENV exists)" \
  "python3 -c \"
import yaml, sys
with open('$PROJECT_ROOT/maestro/configs/environments.yaml') as f:
  config = yaml.safe_load(f)
if '$ENV' not in config.get('environments', {}):
  print('ERROR: environment $ENV not in environments.yaml')
  sys.exit(1)
print('Environment $ENV found in environments.yaml')
\""

# 4. Test data directory exists
run_check "Test Data Directory ($ENV)" \
  "test -d '$PROJECT_ROOT/maestro/testdata/$ENV' && echo 'Test data dir exists'"

# 5. No .env files committed
run_check "No secrets committed (.env files)" \
  "! git -C '$PROJECT_ROOT' ls-files | grep -E '^\.env\.(dev|sit|uat|prod)$' > /dev/null 2>&1 && echo 'No secret .env files tracked'"

# 6. Required flows exist
run_check "Required flows present" \
  "test -f '$PROJECT_ROOT/maestro/flows/login/login_standard.yaml' && \
   test -f '$PROJECT_ROOT/maestro/flows/payments/bill_payment.yaml' && \
   test -f '$PROJECT_ROOT/maestro/flows/transfers/own_account_transfer.yaml' && \
   echo 'All required flows present'"

# 7. Reusable components exist
run_check "Reusable components present" \
  "test -f '$PROJECT_ROOT/maestro/flows/reusable/_setup.yaml' && \
   test -f '$PROJECT_ROOT/maestro/flows/reusable/_otp_entry.yaml' && \
   echo 'Reusable flows present'"

# 8. API health check (skip in dry-run mode)
if [[ "${SKIP_HEALTH_CHECK:-false}" != "true" ]]; then
  run_check "API Health Check ($ENV)" \
    "'$SCRIPT_DIR/api_health_check.sh' '$ENV'"
fi

# 9. README exists and is non-empty
run_check "README.md present and non-empty" \
  "test -s '$PROJECT_ROOT/README.md' && echo 'README.md exists'"

# 10. Documentation present
run_check "Documentation present" \
  "test -f '$PROJECT_ROOT/documentation/architecture.md' && \
   test -f '$PROJECT_ROOT/documentation/compliance_checklist.md' && \
   test -f '$PROJECT_ROOT/documentation/best_practices.md' && \
   echo 'Documentation complete'"

# ── Summary ────────────────────────────────────────────────────────────────
echo ""
echo "================================================================"
echo " QUALITY GATE SUMMARY"
echo "================================================================"
for item in "${REPORT[@]}"; do
  echo " $item"
done
echo ""
echo " Total checks : ${#REPORT[@]}"
echo " Passed       : $(( ${#REPORT[@]} - FAILURES ))"
echo " Failed       : $FAILURES"
echo "================================================================"

if [[ $FAILURES -gt 0 ]]; then
  echo " QUALITY GATE FAILED — $FAILURES check(s) did not pass"
  echo " Fix the issues above before promoting to $ENV"
  exit 1
else
  echo " QUALITY GATE PASSED — Ready to proceed"
  exit 0
fi
