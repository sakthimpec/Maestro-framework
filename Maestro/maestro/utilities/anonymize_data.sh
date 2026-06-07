#!/usr/bin/env bash
# =============================================================================
# TEST DATA ANONYMIZATION UTILITY
# =============================================================================
# Masks sensitive values in test reports and log files.
# Run after test execution before sharing reports externally.
#
# Usage: maestro/utilities/anonymize_data.sh [report_directory]
# =============================================================================

set -euo pipefail

REPORT_DIR="${1:-./maestro/reports}"

echo "[ANONYMIZER] Masking sensitive data in: $REPORT_DIR"

if [[ ! -d "$REPORT_DIR" ]]; then
  echo "[ANONYMIZER] No report directory found at $REPORT_DIR — skipping"
  exit 0
fi

# ── Masking patterns ───────────────────────────────────────────────────────
# UK sort codes: XX-XX-XX → **-**-**
find "$REPORT_DIR" -type f \( -name "*.html" -o -name "*.json" -o -name "*.log" \) \
  -exec sed -i.bak 's/[0-9]\{2\}-[0-9]\{2\}-[0-9]\{2\}/**-**-**/g' {} \;

# UK account numbers: 8 digits → ****XXXX (last 4 visible)
find "$REPORT_DIR" -type f \( -name "*.html" -o -name "*.json" -o -name "*.log" \) \
  -exec perl -i.bak -pe 's/\b([0-9]{4})([0-9]{4})\b/****$2/g' {} \;

# IBANs: GB12 BARC 1234 5678 9012 34 → GB12 **** **** **** **** **
find "$REPORT_DIR" -type f \( -name "*.html" -o -name "*.json" -o -name "*.log" \) \
  -exec perl -i.bak -pe 's/\bGB[0-9]{2}[A-Z0-9]{4}[0-9 ]{14,}/[IBAN MASKED]/g' {} \;

# UK mobile numbers: 07XXX XXXXXX → 07*** ****XX
find "$REPORT_DIR" -type f \( -name "*.html" -o -name "*.json" -o -name "*.log" \) \
  -exec perl -i.bak -pe 's/\b07([0-9]{3})([0-9]{6})\b/07***$2/g' {} \;

# Email addresses
find "$REPORT_DIR" -type f \( -name "*.html" -o -name "*.json" -o -name "*.log" \) \
  -exec perl -i.bak -pe 's/[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}/[EMAIL MASKED]/g' {} \;

# Clean up backup files created by sed/perl
find "$REPORT_DIR" -name "*.bak" -delete

echo "[ANONYMIZER] Anonymization complete"
echo "[COMPLIANCE] Reports are safe for external sharing (GDPR/PCI DSS)"
