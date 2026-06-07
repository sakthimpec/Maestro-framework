# Enterprise Mobile Banking Test Framework

> Automated mobile testing for banking applications — Android & iOS

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Software Installation](#2-software-installation)
3. [Project Setup](#3-project-setup)
4. [Running Tests](#4-running-tests)
5. [Understanding Results](#5-understanding-results)
6. [Adding New Test Cases](#6-adding-new-test-cases)
7. [Common Errors & Fixes](#7-common-errors--fixes)
8. [FAQ](#8-faq)

---

## 1. Project Overview

### What Is Maestro?

Maestro is a tool that controls a mobile phone automatically — exactly like a human tester would. It taps buttons, types text, swipes screens, and checks that the right things appear. You describe what you want it to do in simple text files, and it does the rest.

Think of it as a robot tester that never gets tired and runs the same steps perfectly every time.

### Why Does This Framework Exist?

Manual testing is slow, expensive, and error-prone at scale. A banking app may have hundreds of screens and thousands of possible journeys. This framework lets the team:

- Run hundreds of test scenarios in minutes instead of days
- Catch regressions automatically before they reach customers
- Test on real devices and emulators, including multiple device types simultaneously
- Meet banking regulatory requirements (PCI DSS, PSD2, FCA, GDPR)

### Supported Platforms

| Platform | Devices |
|----------|---------|
| Android | Physical phones, Android emulators (Android Studio) |
| iOS | Physical iPhones/iPads, iOS Simulators (Xcode, Mac only) |

### How It's Organised

Tests are grouped by feature area:

| Folder | What It Tests |
|--------|--------------|
| `maestro/flows/login/` | Signing in, signing out, PIN, biometrics |
| `maestro/flows/onboarding/` | New customer registration |
| `maestro/flows/payments/` | Bill pay, QR pay, card payments |
| `maestro/flows/transfers/` | Moving money between accounts |
| `maestro/flows/accounts/` | Viewing balances and transactions |
| `maestro/flows/cards/` | Freeze, unfreeze, card management |

---

## 2. Software Installation

> You only need to do this once on your machine. Take your time — there is no rush.

### 2.1 Install Java 17

Maestro needs Java to run.

**Mac:**
```bash
# Check if you already have Java:
java -version

# If not installed, install with Homebrew:
brew install openjdk@17

# Then add to your path:
echo 'export PATH="/opt/homebrew/opt/openjdk@17/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

**Windows:**
1. Go to: https://adoptium.net/
2. Download "Temurin 17 (LTS)" for Windows x64
3. Run the installer — accept all defaults
4. Restart your terminal / Command Prompt

**Verify:**
```bash
java -version
# You should see: openjdk version "17..."
```

> **Screenshot placeholder:** `screenshots/setup/java_version_check.png`

---

### 2.2 Install Maestro

**Mac / Linux:**
```bash
curl -Ls "https://get.maestro.mobile.dev" | bash
```

After installation, restart your terminal, then verify:
```bash
maestro --version
# You should see: Maestro v1.xx.x
```

**Windows:**
```powershell
iwr "https://get.maestro.mobile.dev/windows" | iex
```

> **Screenshot placeholder:** `screenshots/setup/maestro_install_success.png`

---

### 2.3 Install Android Studio (for Android testing)

1. Download from: https://developer.android.com/studio
2. Run the installer — accept all defaults
3. On first launch, complete the setup wizard (downloads SDK components)
4. Create a virtual device:
   - Open Android Studio → **Device Manager** → **Create Virtual Device**
   - Choose: **Pixel 7** → **API Level 34** → **Finish**
   - Click the ▶ play button to start the emulator

> **Screenshot placeholder:** `screenshots/setup/android_studio_emulator.png`

---

### 2.4 Install Xcode (for iOS testing — Mac only)

1. Open the **App Store** on your Mac
2. Search for "Xcode" and install it (large download — ~15 GB)
3. After install, open Xcode once to accept the licence
4. Install command-line tools:
```bash
xcode-select --install
```

> **Screenshot placeholder:** `screenshots/setup/xcode_installed.png`

---

### 2.5 Check Everything Works

Run this in your terminal:
```bash
# Check Java
java -version

# Check Maestro
maestro --version

# Check Android tools
adb --version

# Check iOS tools (Mac only)
xcrun simctl list devices | grep "iPhone 15 Pro"
```

All four commands should return a version number without errors.

> **Screenshot placeholder:** `screenshots/setup/all_tools_verified.png`

---

## 3. Project Setup

### 3.1 Get the Code

```bash
# Clone the repository (ask your team lead for the URL)
git clone https://github.com/your-org/banking-maestro-framework.git

# Go into the project folder
cd banking-maestro-framework
```

> **Screenshot placeholder:** `screenshots/setup/git_clone_success.png`

### 3.2 Run the Setup Script

```bash
./scripts/setup_project.sh
```

This script will ask you a few questions:
- **Android Package ID** — ask your team lead (e.g. `com.mybank.android`)
- **iOS Bundle ID** — ask your team lead (e.g. `com.mybank.ios`)
- **App Display Name** — the name shown on the device (e.g. `MyBank`)
- **Environment** — type `dev` and press Enter

> **Screenshot placeholder:** `screenshots/setup/setup_script_complete.png`

### 3.3 Set Up Your Test Credentials

The framework never stores real passwords in code files. They go in a special secret file on your machine only.

```bash
# Create your local secrets file from the template
cp .env.dev.example .env.dev

# Open it with any text editor
open .env.dev        # Mac: opens in TextEdit
notepad .env.dev     # Windows
```

Fill in the values your team lead provides. Example of what it looks like:

```
DEV_STANDARD_USER=john.test@testbank.com
DEV_STANDARD_PASS=Secr3tP@ss
DEV_STANDARD_CUSTOMER_ID=12345678
```

Save the file. **This file stays on your machine only — never share or commit it.**

### 3.4 Place the App Build

Ask your team lead for the latest test app build, then copy it here:

```
# Android
builds/android/app.apk

# iOS
builds/ios/app.app    (for simulator)
builds/ios/app.ipa    (for real device)
```

Create the folder first if needed:
```bash
mkdir -p builds/android builds/ios
```

---

## 4. Running Tests

### Before Running: Start Your Emulator / Simulator

**Android emulator:**
1. Open Android Studio
2. Click Device Manager → click the ▶ button next to your emulator
3. Wait for it to fully boot (you'll see the home screen)

**iOS simulator (Mac only):**
```bash
open -a Simulator
```

---

### Run All Tests (Android, DEV environment)

```bash
./scripts/run_tests.sh --env dev --platform android
```

> **Screenshot placeholder:** `screenshots/running/tests_running.png`

---

### Run Only Login Tests

```bash
./scripts/run_tests.sh --env dev --platform android --suite login
```

---

### Run Only Payment Tests

```bash
./scripts/run_tests.sh --env dev --platform android --suite payments
```

---

### Run Only Smoke Tests (Quick Check — runs the most important tests)

```bash
./scripts/run_tests.sh --env dev --platform android --tags smoke
```

---

### Run iOS Tests

```bash
./scripts/run_tests.sh --env dev --platform ios
```

---

### Run Against SIT Environment

```bash
./scripts/run_tests.sh --env sit --platform android
```

---

### Run a Single Test File

```bash
maestro test maestro/flows/login/login_standard.yaml
```

---

### What You'll See While Tests Run

```
[ RUNNING ] Platform: android | Suite: all | Env: dev
──────────────────────────────────────────────────────────────
[CMD] maestro test maestro/flows/ ...

 ✅  login_standard          PASSED   (12s)
 ✅  login_biometric         PASSED   (8s)
 ✅  account_summary         PASSED   (15s)
 ❌  bill_payment            FAILED   (23s)
        > Element not found: btn_confirm
 ✅  own_account_transfer    PASSED   (18s)
```

> **Screenshot placeholder:** `screenshots/running/test_execution_output.png`

---

## 5. Understanding Results

### What Does "PASSED" Mean?

The test ran all steps without any errors. Every screen appeared as expected, every button was found, and every assertion (check) was true.

### What Does "FAILED" Mean?

Something didn't match what the test expected. Common causes:
- The app showed a different screen than expected
- A button couldn't be found (maybe it's named differently in this app version)
- The test data (credentials) are wrong
- The backend API was down

### Where Are the Reports?

| Type | Location |
|------|----------|
| HTML report | `maestro/reports/report_dev_android_<timestamp>.html` |
| Screenshots | `screenshots/android/` |
| Raw XML (for CI) | `maestro/reports/raw/` |

**To open the HTML report:**
```bash
# Mac
open maestro/reports/*.html

# Windows
start maestro/reports/*.html
```

> **Screenshot placeholder:** `screenshots/results/html_report_example.png`

### Reading the HTML Report

The report shows:
- **Green rows** = passed tests
- **Red rows** = failed tests
- **Duration** = how long each test took
- **Screenshots** = what the screen looked like at key moments
- **Environment** = which environment was tested (dev/sit/uat/prod)

> **Screenshot placeholder:** `screenshots/results/report_passed_failed.png`

### Where Are the Screenshots?

Screenshots are taken automatically at key points during every test. If a test fails, the screenshot shows exactly what was on screen when it broke.

```
screenshots/
└── android/
    ├── login_start.png
    ├── login_credentials_entered.png
    ├── login_success.png
    └── bill_payment_error.png     ← Failure screenshot
```

---

## 6. Adding New Test Cases

### Step 1: Identify Which Folder

| Feature | Folder |
|---------|--------|
| Login / logout | `maestro/flows/login/` |
| New customer sign-up | `maestro/flows/onboarding/` |
| Bill pay, QR pay | `maestro/flows/payments/` |
| Money transfers | `maestro/flows/transfers/` |
| Account balance, history | `maestro/flows/accounts/` |
| Card freeze / unfreeze | `maestro/flows/cards/` |

### Step 2: Copy a Similar Test

```bash
# Example: adding a new login test
cp maestro/flows/login/login_standard.yaml \
   maestro/flows/login/login_new_scenario.yaml
```

### Step 3: Edit Your New File

Open the file in any text editor. Change only the steps that are different for your scenario. The structure is:

```yaml
# Always start with these two lines
appId: ${APP_ID}
---
# Then list your steps
- tapOn:
    text: "Sign in"        # What to tap

- inputText: ${USERNAME}   # What to type (${} means: get value from .env file)

- assertVisible:
    text: "Welcome back"   # What should appear if the test passes
```

### Step 4: Add Test Data (if needed)

If your test needs new values (e.g. a new biller name), add them to `.env.dev`:

```
# Add at the bottom of .env.dev
MY_NEW_BILLER_NAME=Gas Company
MY_NEW_CONSUMER_NUMBER=98765432
```

Then use `${MY_NEW_BILLER_NAME}` in your flow file.

### Step 5: Run and Verify

```bash
maestro test maestro/flows/payments/my_new_payment.yaml
```

Watch the emulator — does it do what you expect?

### Step 6: Add to the Suite

Once working, your new test will automatically be included when running:

```bash
./scripts/run_tests.sh --env dev --platform android --suite payments
```

> **Screenshot placeholder:** `screenshots/adding_tests/new_flow_running.png`

---

## 7. Common Errors & Fixes

### Error: "Device not detected"

**Symptom:**
```
Error: No device connected. Connect a device or start an emulator.
```

**Fix:**
1. Check the emulator is running (you should see the Android home screen)
2. Run: `adb devices` — your emulator should appear in the list
3. If empty: restart Android Studio and the emulator
4. Still not working? Restart your computer

> **Screenshot placeholder:** `screenshots/errors/device_not_detected.png`

---

### Error: "App not installed" / "App not found"

**Symptom:**
```
Error: App com.mybank.android is not installed on the device
```

**Fix:**
1. Install the APK manually:
   ```bash
   adb install builds/android/app.apk
   ```
2. Open the app once manually to accept any first-launch permissions
3. Re-run the test

> **Screenshot placeholder:** `screenshots/errors/app_not_installed.png`

---

### Error: "Environment variables not set"

**Symptom:**
Test fails immediately, or you see `${USERNAME}` appearing literally in the test instead of a real value.

**Fix:**
1. Check your `.env.dev` file exists: `ls -la .env.dev`
2. Open it and make sure the variables have values (not empty)
3. Re-source the file: `source .env.dev`
4. Ask your team lead for the correct credentials

---

### Error: "API health check failed"

**Symptom:**
```
[ERROR] API health check failed. Aborting test run.
```

**Fix:**
1. Are you on VPN? Banking test environments usually require VPN
2. Check with your team — is the environment up?
3. Try a different environment: `--env dev` instead of `--env sit`

---

### Error: "Login failed" / test fails at login step

**Symptom:**
Login test fails and screenshot shows "Invalid credentials" error.

**Fix:**
1. Check your `.env.dev` credentials are correct
2. Try logging in manually with those credentials — do they work?
3. Has the test account been locked? Ask your team lead to unlock it
4. Is the test account still active in the DEV environment?

---

### Error: "Element not found: btn_confirm"

**Symptom:**
```
Element not found: id=btn_confirm
```

**Fix:**
This usually means the app has been updated and a button's ID has changed.

1. Open the app manually and navigate to that screen
2. Check what the button is called now
3. Update the flow file to use the new ID, or add it as an `anyOf` option:
   ```yaml
   - tapOn:
       anyOf:
         - id: "btn_confirm"
         - id: "btn_confirm_v2"    # Add the new name here
         - text: "Confirm"
   ```

---

### Error: YAML syntax error

**Symptom:**
```
Error parsing YAML: mapping values are not allowed here
```

**Fix:**
YAML is very sensitive to spaces. Common mistakes:
- Using tabs instead of spaces for indentation
- Missing a `-` before a step
- Extra or missing spaces

Use VS Code with the YAML extension — it highlights errors immediately.

---

## 8. FAQ

### Do I need coding knowledge?

No. The test files are written in YAML, which is plain readable text, not programming code. If you can write a list of instructions in English, you can write a Maestro flow.

### How do I run a single test?

```bash
maestro test maestro/flows/login/login_standard.yaml
```

### How do I change which environment I'm testing?

Use `--env` when running tests:
```bash
# Dev
./scripts/run_tests.sh --env dev --platform android

# SIT
./scripts/run_tests.sh --env sit --platform android

# UAT
./scripts/run_tests.sh --env uat --platform android
```

Also make sure you have the matching `.env.<environment>` file set up (e.g. `.env.sit`).

### How do I update test data?

1. Open the relevant `.env.<environment>` file (e.g. `.env.dev`)
2. Change the value next to the variable name
3. Save the file
4. Re-run your tests — no other changes needed

### Where do I find the reports?

After a test run:
```bash
# List recent reports
ls maestro/reports/

# Open the latest report (Mac)
open $(ls -t maestro/reports/*.html | head -1)
```

### Why can't I commit my `.env.dev` file?

It contains real test credentials (usernames, passwords, account numbers). Committing those to the repository would be a serious security violation. The `.gitignore` file prevents this from happening accidentally.

### How do I test on a real phone instead of an emulator?

**Android:**
1. Enable Developer Options on the phone (Settings → About → tap Build Number 7 times)
2. Enable USB Debugging
3. Connect via USB cable
4. Trust the computer on the phone when prompted
5. Run: `adb devices` — your phone should appear
6. Run tests normally — Maestro will use the phone automatically

**iOS:**
1. Connect iPhone via USB (or USB-C)
2. Trust the computer on the iPhone when prompted
3. Get the device UDID: `xcrun simctl list` or via Xcode → Devices
4. Set `IOS_DEVICE_UDID=<your-udid>` in your `.env.dev`

### Who do I contact if something is wrong?

| Issue | Contact |
|-------|---------|
| Test credentials not working | Team lead / test environment owner |
| Maestro not installing | QA chapter / IT support |
| Tests failing after an app update | Developer who changed the screen |
| Report looks wrong | QA chapter Slack |
| New test request | Raise in sprint planning |

---

## Quick Reference Card

```
┌─────────────────────────────────────────────────────────────────┐
│              QUICK COMMAND REFERENCE                             │
├─────────────────────────────────────────────────────────────────┤
│ Run all tests (Android, dev)                                     │
│   ./scripts/run_tests.sh --env dev --platform android            │
│                                                                  │
│ Run smoke tests only                                             │
│   ./scripts/run_tests.sh --env dev --platform android --tags smoke│
│                                                                  │
│ Run a single flow                                                │
│   maestro test maestro/flows/login/login_standard.yaml           │
│                                                                  │
│ Run iOS tests                                                    │
│   ./scripts/run_tests.sh --env dev --platform ios                │
│                                                                  │
│ Run both platforms                                               │
│   ./scripts/run_tests.sh --env sit --platform both               │
│                                                                  │
│ Check connected devices                                          │
│   adb devices            (Android)                              │
│   xcrun simctl list      (iOS)                                   │
│                                                                  │
│ View reports                                                     │
│   open maestro/reports/*.html                                    │
│                                                                  │
│ Security scan                                                    │
│   ./maestro/utilities/security_scan.sh .                         │
└─────────────────────────────────────────────────────────────────┘
```

---

## Framework Information

| Item | Detail |
|------|--------|
| Automation Tool | Maestro |
| Supported Platforms | Android, iOS |
| Environments | DEV, SIT, UAT, PROD |
| CI/CD | GitHub Actions, Azure DevOps, Jenkins, GitLab |
| Compliance | PCI DSS 4.0, PSD2, FCA, GDPR UK, WCAG 2.1 AA |
| Framework Version | 1.0.0 |

---

*For architecture details, see [documentation/architecture.md](documentation/architecture.md)*
*For compliance information, see [documentation/compliance_checklist.md](documentation/compliance_checklist.md)*
*For best practices, see [documentation/best_practices.md](documentation/best_practices.md)*
*For onboarding help, see [documentation/onboarding_guide.md](documentation/onboarding_guide.md)*
