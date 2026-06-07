#!/usr/bin/env bash
# =============================================================================
# PROJECT SETUP — New Project Initialisation Script
# =============================================================================
# Run this ONCE when starting a new banking project to configure the framework.
# After this script, only test data (secrets) setup remains.
#
# Usage: ./scripts/setup_project.sh
# =============================================================================

set -euo pipefail

echo "============================================================"
echo " ENTERPRISE MOBILE BANKING FRAMEWORK — Project Setup"
echo "============================================================"
echo ""

# ── Step 1: Collect project details ───────────────────────────────────────
read -p "Android Package ID (e.g. com.mybank.android): " ANDROID_APP_ID
read -p "iOS Bundle ID       (e.g. com.mybank.ios):     " IOS_APP_ID
read -p "App Display Name    (e.g. MyBank):             " APP_NAME
read -p "Initial environment [dev/sit/uat/prod] (dev):  " INIT_ENV
INIT_ENV="${INIT_ENV:-dev}"

echo ""
echo "[SETUP] Configuring project:"
echo "  Android Package : $ANDROID_APP_ID"
echo "  iOS Bundle ID   : $IOS_APP_ID"
echo "  App Name        : $APP_NAME"
echo "  Environment     : $INIT_ENV"
echo ""

# ── Step 2: Update android.yaml ───────────────────────────────────────────
ANDROID_CONFIG="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/maestro/configs/android.yaml"
IOS_CONFIG="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/maestro/configs/ios.yaml"
ENVS_CONFIG="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/maestro/configs/environments.yaml"

sed -i.bak "s|app_id: \"com.bankingapp.android\"|app_id: \"$ANDROID_APP_ID\"|" "$ANDROID_CONFIG"
sed -i.bak "s|app_name: \"Banking App\"|app_name: \"$APP_NAME\"|" "$ANDROID_CONFIG"

sed -i.bak "s|app_id: \"com.bankingapp.ios\"|app_id: \"$IOS_APP_ID\"|" "$IOS_CONFIG"
sed -i.bak "s|app_name: \"Banking App\"|app_name: \"$APP_NAME\"|" "$IOS_CONFIG"

sed -i.bak "s|active: dev|active: $INIT_ENV|" "$ENVS_CONFIG"

# Clean up backups
find "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/maestro/configs" -name "*.bak" -delete

# ── Step 3: Create .env template files ────────────────────────────────────
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

for env in dev sit uat prod; do
  ENV_TEMPLATE="$PROJECT_ROOT/.env.$env.example"
  if [[ ! -f "$PROJECT_ROOT/.env.$env" ]]; then
    cat > "$ENV_TEMPLATE" << ENV_TEMPLATE
# =============================================================================
# $env ENVIRONMENT — SECRET VARIABLES TEMPLATE
# =============================================================================
# 1. Copy this file: cp .env.$env.example .env.$env
# 2. Fill in real values in .env.$env
# 3. NEVER commit .env.$env to source control
# =============================================================================

# App
APP_ID=
APP_ENV=$env

# Standard Customer
${env^^}_STANDARD_USER=
${env^^}_STANDARD_PASS=
${env^^}_STANDARD_CUSTOMER_ID=
${env^^}_STANDARD_MOBILE=
${env^^}_STANDARD_EMAIL=
${env^^}_STANDARD_PIN=

# Premium Customer
${env^^}_PREMIUM_USER=
${env^^}_PREMIUM_PASS=
${env^^}_PREMIUM_CUSTOMER_ID=
${env^^}_PREMIUM_MOBILE=
${env^^}_PREMIUM_EMAIL=
${env^^}_PREMIUM_PIN=

# Accounts
${env^^}_CURRENT_ACC_NUMBER=
${env^^}_CURRENT_SORT_CODE=
${env^^}_CURRENT_IBAN=
${env^^}_SAVINGS_ACC_NUMBER=
${env^^}_SAVINGS_SORT_CODE=
${env^^}_SAVINGS_IBAN=

# Beneficiaries
${env^^}_BENE1_NAME=
${env^^}_BENE1_ACC_NUMBER=
${env^^}_BENE1_SORT_CODE=
${env^^}_BENE1_BANK=

# Devices
ANDROID_DEVICE_NAME=
ANDROID_DEVICE_UDID=
IOS_DEVICE_NAME=
IOS_DEVICE_UDID=

# OTP (test environment mock OTP service)
OTP_VALUE=
ENV_TEMPLATE
    echo "[SETUP] Created: .env.$env.example"
  fi
done

# ── Step 4: Add .env files to .gitignore ──────────────────────────────────
GITIGNORE="$PROJECT_ROOT/.gitignore"
if [[ ! -f "$GITIGNORE" ]] || ! grep -q "\.env\." "$GITIGNORE"; then
  cat >> "$GITIGNORE" << 'GITIGNORE_CONTENT'

# Secret environment files — NEVER commit these
.env
.env.*
!.env.*.example

# Generated reports and screenshots
maestro/reports/raw/
maestro/reports/*.html

# Build artifacts
builds/

# IDE
.idea/
*.iml
.DS_Store
GITIGNORE_CONTENT
  echo "[SETUP] Updated .gitignore"
fi

# ── Step 5: Verify Maestro installation ────────────────────────────────────
echo ""
echo "[SETUP] Checking Maestro installation..."
if command -v maestro &>/dev/null; then
  MAESTRO_VERSION=$(maestro --version 2>/dev/null || echo "unknown")
  echo "[SETUP] ✓ Maestro installed: $MAESTRO_VERSION"
else
  echo "[SETUP] ✗ Maestro not found."
  echo "[SETUP] Install with: curl -Ls 'https://get.maestro.mobile.dev' | bash"
fi

echo ""
echo "============================================================"
echo " SETUP COMPLETE"
echo ""
echo " Next steps:"
echo "  1. Copy .env.$INIT_ENV.example → .env.$INIT_ENV"
echo "  2. Fill in your test credentials in .env.$INIT_ENV"
echo "  3. Place your app build at: builds/android/app.apk"
echo "                              builds/ios/app.ipa"
echo "  4. Run: ./scripts/run_tests.sh --env $INIT_ENV --platform android"
echo "============================================================"
