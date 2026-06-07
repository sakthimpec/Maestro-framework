# Onboarding Guide for New Team Members

Welcome to the Enterprise Mobile Banking Test Framework.
This guide gets you from zero to running your first test in under an hour.

---

## What You Need to Know First

This framework uses **Maestro** — a tool that controls a mobile phone (or simulator) automatically, the same way a human tester would: tapping buttons, entering text, and checking what appears on screen.

You write tests in plain YAML files (simple text files with structured formatting). No programming degree required.

---

## Step 1: Set Up Your Machine

Follow [README.md](../README.md) Section 2 for full installation steps. Quick summary:

| Tool | Why You Need It | Install Time |
|------|----------------|--------------|
| Java 17 | Maestro runs on Java | ~5 minutes |
| Maestro CLI | The test runner | ~2 minutes |
| Android Studio | Run Android emulators | ~20 minutes |
| Xcode (Mac only) | Run iOS simulators | ~40 minutes |

---

## Step 2: Get the Project

```bash
# Clone the repository
git clone https://github.com/your-org/banking-maestro-framework.git
cd banking-maestro-framework

# Run the setup script (one-time)
./scripts/setup_project.sh
```

The setup script will:
- Ask for your Android Package ID and iOS Bundle ID
- Generate `.env.dev.example` template files
- Configure the project for your app

---

## Step 3: Configure Your Test Data

Your test credentials are **never stored in the project files**. They live in a secret `.env` file on your machine.

```bash
# Copy the template
cp .env.dev.example .env.dev

# Open it and fill in your test credentials
nano .env.dev    # or use VS Code, TextEdit, any text editor
```

Ask your team lead for the test credentials for the DEV environment.

---

## Step 4: Start a Device or Emulator

**Android emulator:**
1. Open Android Studio
2. Click "Device Manager" → "Create Virtual Device"
3. Choose "Pixel 7" → "API 34" → Finish
4. Click the Play ▶ button to start it

**iOS simulator (Mac only):**
```bash
# Start iPhone 15 Pro simulator
xcrun simctl boot "iPhone 15 Pro"
open -a Simulator
```

---

## Step 5: Run Your First Test

```bash
# Smoke tests on Android, DEV environment
./scripts/run_tests.sh --env dev --platform android --tags smoke
```

You will see Maestro control the app automatically. Expect it to take 2-5 minutes.

---

## Understanding the Folder Structure

```
maestro/
├── flows/          ← Test scripts (YAML files)
│   ├── login/      ← Login-related tests
│   ├── payments/   ← Payment tests
│   ├── transfers/  ← Transfer tests
│   └── reusable/   ← Shared steps used by multiple tests
├── testdata/       ← Test data templates (not real credentials)
│   ├── dev/
│   └── sit/
└── configs/        ← Device and environment configuration
    ├── android.yaml
    ├── ios.yaml
    └── environments.yaml
```

---

## How Tests Work (Simple Explanation)

Each test file (`.yaml`) describes a sequence of steps:

```yaml
# What app to test
appId: ${APP_ID}
---
# Steps:
- tapOn:
    text: "Sign in"          # Tap the "Sign in" button

- inputText: ${USERNAME}     # Type the username from your .env file

- assertVisible:
    text: "Account summary"  # Verify this text appears (test passes)
```

That's it. Real credentials come from your `.env.dev` file via `${USERNAME}`.

---

## Adding Your First Test Case

1. **Find the right folder** — login test? → `maestro/flows/login/`
2. **Copy a similar test** as a starting point
3. **Change only what's different** — the new scenario
4. **Run your new test**:

```bash
maestro test maestro/flows/login/your_new_test.yaml
```

---

## Getting Help

| Question | Who to Ask |
|----------|-----------|
| Can't connect emulator | Your local team |
| Need test credentials | Your team lead |
| Maestro syntax help | `maestro --help` or maestro.mobile.dev/docs |
| Framework questions | QA chapter Slack channel |
| New test idea | Raise it in sprint planning |

---

## Do Not

- Do not commit `.env.*` files (they contain passwords)
- Do not hardcode any account numbers or passwords in `.yaml` files
- Do not run tests against the PROD environment without explicit sign-off
- Do not share test reports externally before running anonymization
