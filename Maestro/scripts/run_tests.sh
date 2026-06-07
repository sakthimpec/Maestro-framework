#!/usr/bin/env bash
# =============================================================================
# RUN TESTS — Master Test Execution Script
# =============================================================================
# Usage examples:
#
#   Run all tests on Android, DEV environment:
#     ./scripts/run_tests.sh --env dev --platform android
#
#   Run only login suite on iOS, UAT:
#     ./scripts/run_tests.sh --env uat --platform ios --suite login
#
#   Run smoke tests on both platforms:
#     ./scripts/run_tests.sh --env sit --platform both --tags smoke
#
#   Run against BrowserStack:
#     ./scripts/run_tests.sh --env uat --platform android --device-farm browserstack
#
# Options:
#   --env           dev | sit | uat | prod (default: dev)
#   --platform      android | ios | both  (default: android)
#   --suite         login | onboarding | payments | transfers | accounts | cards | all
#   --tags          Maestro tag filter (e.g. smoke, regression)
#   --device-farm   local | browserstack | saucelabs (default: local)
#   --parallel      Run Android and iOS in parallel (default: false)
#   --report        Generate HTML report after run (default: true)
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

# ── Defaults ───────────────────────────────────────────────────────────────
ENV="dev"
PLATFORM="android"
SUITE="all"
TAGS=""
DEVICE_FARM="local"
PARALLEL=false
GENERATE_REPORT=true
EXIT_CODE=0
TEST_START_EPOCH=$(date +%s)
export TEST_START_EPOCH

# ── Argument parser ────────────────────────────────────────────────────────
while [[ $# -gt 0 ]]; do
  case "$1" in
    --env)           ENV="$2";         shift 2 ;;
    --platform)      PLATFORM="$2";    shift 2 ;;
    --suite)         SUITE="$2";       shift 2 ;;
    --tags)          TAGS="$2";        shift 2 ;;
    --device-farm)   DEVICE_FARM="$2"; shift 2 ;;
    --parallel)      PARALLEL=true;    shift ;;
    --no-report)     GENERATE_REPORT=false; shift ;;
    *)               echo "[ERROR] Unknown option: $1"; exit 1 ;;
  esac
done

# ── Validate inputs ────────────────────────────────────────────────────────
[[ "$ENV" =~ ^(dev|sit|uat|prod)$ ]] || { echo "[ERROR] Invalid env: $ENV"; exit 1; }
[[ "$PLATFORM" =~ ^(android|ios|both)$ ]] || { echo "[ERROR] Invalid platform: $PLATFORM"; exit 1; }

export APP_ENV="$ENV"
export TARGET_PLATFORM="$PLATFORM"

echo "================================================================"
echo " ENTERPRISE MOBILE BANKING FRAMEWORK"
echo " Environment : $ENV"
echo " Platform    : $PLATFORM"
echo " Suite       : $SUITE"
echo " Tags        : ${TAGS:-all}"
echo " Device Farm : $DEVICE_FARM"
echo " Started     : $(date)"
echo "================================================================"

# ── Pre-flight: Load test data & security scan ─────────────────────────────
echo "[PRE-FLIGHT] Loading test data..."
source "$PROJECT_ROOT/maestro/utilities/data_loader.sh" "$ENV"

echo "[PRE-FLIGHT] Running API health check..."
"$SCRIPT_DIR/api_health_check.sh" "$ENV" || {
  echo "[ERROR] API health check failed. Aborting test run."
  exit 1
}

# ── Build flow path list ───────────────────────────────────────────────────
FLOWS_DIR="$PROJECT_ROOT/maestro/flows"
case "$SUITE" in
  login)      FLOW_PATH="$FLOWS_DIR/login" ;;
  onboarding) FLOW_PATH="$FLOWS_DIR/onboarding" ;;
  payments)   FLOW_PATH="$FLOWS_DIR/payments" ;;
  transfers)  FLOW_PATH="$FLOWS_DIR/transfers" ;;
  accounts)   FLOW_PATH="$FLOWS_DIR/accounts" ;;
  cards)      FLOW_PATH="$FLOWS_DIR/cards" ;;
  all)        FLOW_PATH="$FLOWS_DIR" ;;
  *)          echo "[ERROR] Unknown suite: $SUITE"; exit 1 ;;
esac

# ── Build maestro command ──────────────────────────────────────────────────
build_maestro_cmd() {
  local target_platform="$1"
  local config_file

  if [[ "$target_platform" == "android" ]]; then
    config_file="$PROJECT_ROOT/maestro/configs/android.yaml"
    DEVICE_ID="${ANDROID_DEVICE_UDID:-}"
  else
    config_file="$PROJECT_ROOT/maestro/configs/ios.yaml"
    DEVICE_ID="${IOS_DEVICE_UDID:-}"
  fi

  local cmd="maestro test"

  [[ -n "$DEVICE_ID" ]] && cmd+=" --device $DEVICE_ID"
  [[ -n "$TAGS" ]] && cmd+=" --include-tags $TAGS"

  cmd+=" --format junit"
  cmd+=" --output $PROJECT_ROOT/maestro/reports/raw/${target_platform}_${ENV}_$(date +%Y%m%d_%H%M%S).xml"
  cmd+=" $FLOW_PATH"

  echo "$cmd"
}

# ── Execute ────────────────────────────────────────────────────────────────
run_platform() {
  local target_platform="$1"
  echo ""
  echo "[ RUNNING ] Platform: $target_platform | Suite: $SUITE | Env: $ENV"
  echo "──────────────────────────────────────────────────────────────"

  mkdir -p "$PROJECT_ROOT/maestro/reports/raw"

  local maestro_cmd
  maestro_cmd="$(build_maestro_cmd "$target_platform")"
  echo "[CMD] $maestro_cmd"
  echo ""

  eval "$maestro_cmd" || {
    echo "[WARN] Some tests failed on $target_platform"
    EXIT_CODE=1
  }
}

if [[ "$PLATFORM" == "both" ]] && $PARALLEL; then
  run_platform "android" &
  run_platform "ios" &
  wait
elif [[ "$PLATFORM" == "both" ]]; then
  run_platform "android"
  run_platform "ios"
else
  run_platform "$PLATFORM"
fi

# ── Post-execution: generate report ────────────────────────────────────────
if $GENERATE_REPORT; then
  echo ""
  echo "[REPORT] Generating HTML report..."
  "$PROJECT_ROOT/maestro/utilities/report_generator.sh" "$ENV" "$PLATFORM" || true
fi

echo ""
echo "================================================================"
echo " EXECUTION COMPLETE"
echo " Duration    : $(($(date +%s) - TEST_START_EPOCH))s"
echo " Exit Code   : $EXIT_CODE"
echo " Reports     : $PROJECT_ROOT/maestro/reports/"
echo " Screenshots : $PROJECT_ROOT/screenshots/$PLATFORM/"
echo "================================================================"

exit $EXIT_CODE
