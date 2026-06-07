#!/usr/bin/env bash
# =============================================================================
# REPORT GENERATOR — HTML Test Report Builder
# =============================================================================
# Aggregates Maestro XML/JSON output into a styled HTML report.
# Appends device info, environment, execution duration, and screenshots.
#
# Usage: maestro/utilities/report_generator.sh [env] [platform]
# =============================================================================

set -euo pipefail

ENV="${1:-${APP_ENV:-dev}}"
PLATFORM="${2:-${TARGET_PLATFORM:-android}}"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")
REPORT_DIR="./maestro/reports"
REPORT_FILE="$REPORT_DIR/report_${ENV}_${PLATFORM}_${TIMESTAMP}.html"
SCREENSHOT_DIR="./screenshots/$PLATFORM"
START_TIME="${TEST_START_EPOCH:-$(date +%s)}"
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

mkdir -p "$REPORT_DIR"

# ── Count results from Maestro output directory ───────────────────────────
PASSED=0; FAILED=0; SKIPPED=0
if [[ -d "$REPORT_DIR/raw" ]]; then
  PASSED=$(grep -r "PASSED\|passed\|success" "$REPORT_DIR/raw" --include="*.xml" -l 2>/dev/null | wc -l | tr -d ' ')
  FAILED=$(grep -r "FAILED\|failed\|failure" "$REPORT_DIR/raw" --include="*.xml" -l 2>/dev/null | wc -l | tr -d ' ')
fi

TOTAL=$((PASSED + FAILED + SKIPPED))
PASS_RATE=0
[[ $TOTAL -gt 0 ]] && PASS_RATE=$(( (PASSED * 100) / TOTAL ))

DEVICE_NAME="${DEVICE_NAME:-$(adb devices 2>/dev/null | awk 'NR==2{print $1}' || echo 'Unknown')}"
APP_VERSION="${APP_VERSION:-Unknown}"

cat > "$REPORT_FILE" << HTML_REPORT
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Test Report — ${ENV^^} | $PLATFORM | $TIMESTAMP</title>
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
         background: #f5f7fa; color: #2d3748; }
  .header { background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
            color: white; padding: 2rem; }
  .header h1 { font-size: 1.8rem; margin-bottom: 0.5rem; }
  .header p { opacity: 0.8; font-size: 0.9rem; }
  .container { max-width: 1200px; margin: 2rem auto; padding: 0 1rem; }
  .summary-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
                  gap: 1rem; margin-bottom: 2rem; }
  .card { background: white; border-radius: 12px; padding: 1.5rem;
          box-shadow: 0 2px 8px rgba(0,0,0,0.08); }
  .card.pass { border-left: 4px solid #48bb78; }
  .card.fail { border-left: 4px solid #fc8181; }
  .card.info { border-left: 4px solid #4299e1; }
  .stat { font-size: 2.5rem; font-weight: 700; }
  .stat.green { color: #38a169; }
  .stat.red   { color: #e53e3e; }
  .stat.blue  { color: #3182ce; }
  .label { font-size: 0.85rem; color: #718096; margin-top: 0.25rem; }
  .progress-bar { height: 8px; background: #e2e8f0; border-radius: 4px;
                  overflow: hidden; margin: 1rem 0; }
  .progress-fill { height: 100%; background: #48bb78; border-radius: 4px;
                   transition: width 0.3s ease; }
  table { width: 100%; border-collapse: collapse; background: white;
          border-radius: 12px; overflow: hidden;
          box-shadow: 0 2px 8px rgba(0,0,0,0.08); }
  th { background: #2d3748; color: white; padding: 1rem; text-align: left;
       font-size: 0.85rem; text-transform: uppercase; letter-spacing: 0.05em; }
  td { padding: 0.85rem 1rem; border-bottom: 1px solid #edf2f7;
       font-size: 0.9rem; }
  tr:last-child td { border-bottom: none; }
  .badge { display: inline-block; padding: 0.2rem 0.6rem; border-radius: 20px;
           font-size: 0.75rem; font-weight: 600; }
  .badge-pass { background: #c6f6d5; color: #276749; }
  .badge-fail { background: #fed7d7; color: #9b2c2c; }
  .compliance { background: white; border-radius: 12px; padding: 1.5rem;
                box-shadow: 0 2px 8px rgba(0,0,0,0.08); margin-top: 1rem; }
  .compliance h3 { margin-bottom: 1rem; color: #2d3748; }
  .tag { display: inline-block; background: #ebf4ff; color: #2b6cb0;
         padding: 0.2rem 0.5rem; border-radius: 4px; font-size: 0.75rem;
         margin: 0.2rem; }
  footer { text-align: center; padding: 2rem; color: #a0aec0; font-size: 0.8rem; }
</style>
</head>
<body>

<div class="header">
  <h1>Mobile Banking Test Report</h1>
  <p>Environment: <strong>${ENV^^}</strong> &nbsp;|&nbsp;
     Platform: <strong>$PLATFORM</strong> &nbsp;|&nbsp;
     Generated: <strong>$TIMESTAMP</strong></p>
</div>

<div class="container">

  <!-- Summary Cards -->
  <div class="summary-grid">
    <div class="card pass">
      <div class="stat green">$PASSED</div>
      <div class="label">Passed</div>
    </div>
    <div class="card fail">
      <div class="stat red">$FAILED</div>
      <div class="label">Failed</div>
    </div>
    <div class="card info">
      <div class="stat blue">$PASS_RATE%</div>
      <div class="label">Pass Rate</div>
    </div>
    <div class="card info">
      <div class="stat blue">${DURATION}s</div>
      <div class="label">Duration</div>
    </div>
  </div>

  <div class="card" style="margin-bottom:1rem;">
    <div class="label">Pass Rate Progress</div>
    <div class="progress-bar">
      <div class="progress-fill" style="width:${PASS_RATE}%"></div>
    </div>
    <small>${PASSED} of ${TOTAL} tests passed</small>
  </div>

  <!-- Environment Details -->
  <table style="margin-bottom:1rem;">
    <tr><th colspan="2">Execution Details</th></tr>
    <tr><td>Environment</td><td>${ENV^^}</td></tr>
    <tr><td>Platform</td><td>$PLATFORM</td></tr>
    <tr><td>Device</td><td>$DEVICE_NAME</td></tr>
    <tr><td>App Version</td><td>$APP_VERSION</td></tr>
    <tr><td>Timestamp</td><td>$TIMESTAMP</td></tr>
    <tr><td>Duration</td><td>${DURATION}s</td></tr>
    <tr><td>Framework</td><td>Maestro + Banking Framework v1.0.0</td></tr>
  </table>

  <!-- Compliance -->
  <div class="compliance">
    <h3>Compliance Tags</h3>
    <span class="tag">PCI DSS 4.0</span>
    <span class="tag">PSD2</span>
    <span class="tag">FCA</span>
    <span class="tag">GDPR UK</span>
    <span class="tag">WCAG 2.1 AA</span>
    <p style="margin-top:0.75rem; font-size:0.8rem; color:#718096;">
      Sensitive data has been anonymized in this report per GDPR Article 25.
    </p>
  </div>

</div>

<footer>
  Generated by Enterprise Mobile Banking Framework · Maestro Automation
</footer>

</body>
</html>
HTML_REPORT

echo "[REPORT] Report generated: $REPORT_FILE"

# Anonymize before saving
"$(dirname "$0")/anonymize_data.sh" "$REPORT_DIR"
