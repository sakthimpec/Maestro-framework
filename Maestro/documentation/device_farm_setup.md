# Device Farm Setup Guide

## BrowserStack Automate — Mobile

### Prerequisites
- BrowserStack account with Automate + App Automate access
- Project's BrowserStack credentials stored as CI secrets:
  - `BROWSERSTACK_USERNAME`
  - `BROWSERSTACK_ACCESS_KEY`

### Enable in Configuration

In `maestro/configs/android.yaml`:
```yaml
device_farm:
  enabled: true
  provider: "browserstack"
```

### Upload App Build to BrowserStack

```bash
# Upload APK and get app_url
curl -u "$BROWSERSTACK_USERNAME:$BROWSERSTACK_ACCESS_KEY" \
  -X POST "https://api-cloud.browserstack.com/app-automate/upload" \
  -F "file=@builds/android/app.apk" \
  -F "custom_id=BankingApp-${APP_ENV}"
```

### Running on BrowserStack via Maestro

Maestro supports BrowserStack App Automate via its cloud driver. Use:

```bash
maestro --device "bs://<device_session_id>" test maestro/flows/
```

For automated device selection, use the BrowserStack REST API to start a session, capture the session ID, and pass it to Maestro. See `scripts/browserstack_run.sh` for a working example.

---

## Sauce Labs Real Device Cloud

### Setup

```bash
export SAUCELABS_USERNAME="your-username"
export SAUCELABS_ACCESS_KEY="your-access-key"
export SAUCELABS_REGION="eu"
```

### Upload App

```bash
curl -u "$SAUCELABS_USERNAME:$SAUCELABS_ACCESS_KEY" \
  -X POST "https://api.eu-central-1.saucelabs.com/v1/storage/upload" \
  -H "Content-Type: application/octet-stream" \
  --data-binary @builds/android/app.apk
```

---

## Firebase Test Lab

### Setup
```bash
gcloud auth login
gcloud config set project your-firebase-project
```

### Run
```bash
gcloud firebase test android run \
  --type robo \
  --app builds/android/app.apk \
  --device model=Pixel7,version=33 \
  --timeout 5m
```

---

## Recommended Device Matrix

### Android (Minimum Coverage)

| Device | OS | Priority | Rationale |
|--------|----|----------|-----------|
| Samsung Galaxy S24 | 14 | P1 | #1 UK banking app device |
| Google Pixel 8 | 14 | P1 | Clean Android reference |
| Samsung Galaxy A54 | 13 | P2 | Popular mid-range |
| Xiaomi Redmi Note 12 | 12 | P2 | High-volume segment |
| Samsung Galaxy Tab S9 | 14 | P3 | Tablet layout |

### iOS (Minimum Coverage)

| Device | OS | Priority | Rationale |
|--------|----|----------|-----------|
| iPhone 15 Pro | 17 | P1 | Latest flagship |
| iPhone 14 | 16 | P1 | High install base |
| iPhone 13 mini | 15 | P2 | Small screen coverage |
| iPad Air 5 | 16 | P2 | Tablet layout |
| iPhone SE (3rd gen) | 15 | P3 | Low-end iOS |

---

## Cost Optimisation Tips

1. Run smoke suite on P1 devices only (pull request gate)
2. Run full regression on all devices nightly
3. Use BrowserStack parallel execution — run 5 devices simultaneously
4. Cache app uploads — only re-upload when build hash changes
5. Use emulators locally; real devices only in UAT/PROD pipelines
