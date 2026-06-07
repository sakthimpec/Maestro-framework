# Best Practices Guide

## Writing Maestro Flows

### DO

**Use `anyOf` for cross-platform resilience**
```yaml
- tapOn:
    anyOf:
      - id: "btn_login"        # Android resource ID
      - id: "login_btn"        # iOS accessibility ID
      - text: "Sign in"        # Text fallback
```

**Use `optional: true` for non-deterministic elements**
```yaml
- optional: true
  tapOn:
    text: "Dismiss"
    optional: true
```

**Always take screenshots at key checkpoints**
```yaml
- takeScreenshot: payment_confirmation_screen
```

**Use `waitForAnimationToComplete` after transitions**
```yaml
- tapOn:
    id: "btn_continue"
- waitForAnimationToComplete
- assertVisible:
    id: "screen_review"
```

**Write audit logs for all financial actions**
```yaml
- evalScript: ${js:
    output.log('[AUDIT] Transfer completed');
    output.log('[AUDIT] Timestamp: ' + new Date().toISOString());
  }
```

### DON'T

**Never hardcode credentials**
```yaml
# BAD — will fail security scan and block CI
- inputText: "mypassword123"

# GOOD
- inputText: ${PASSWORD}
```

**Never hardcode account numbers**
```yaml
# BAD
- inputText: "12345678"

# GOOD
- inputText: ${CURRENT_ACC_NUMBER}
```

**Never use fixed `sleep` — prefer explicit waits**
```yaml
# BAD
- evalScript: ${js: new Promise(r => setTimeout(r, 3000)) }

# GOOD
- waitForAnimationToComplete:
    timeout: 5000
```

**Never use index-based selectors as primary locators**
```yaml
# BAD — breaks if screen order changes
- tapOn:
    index: 2

# GOOD
- tapOn:
    id: "btn_confirm"
```

---

## Test Data Rules

1. All usernames, passwords, PINs, account numbers → environment variables
2. All `.env.*` files → in `.gitignore`, never committed
3. Rotate test credentials before each major release
4. Use dedicated test accounts — never production customer data
5. Anonymize reports before sharing externally (PCI DSS / GDPR)

---

## Localization Testing

When adding multi-language support:

1. Add locale-specific test data in `testdata/<env>/locales/<locale>.yaml`
2. Use element IDs (not text) as primary locators — text changes per locale
3. Test RTL layouts separately (Arabic, Urdu): run with `--locale ar-SA`
4. Verify currency formatting: `£` vs `$` vs `€` per locale

---

## Adding a New Flow

1. Create the file in the appropriate `flows/<module>/` directory
2. Start with `runFlow: ../reusable/_setup.yaml`
3. Use environment variables for all test data — no literals
4. Add `tags:` (smoke / regression / negative / security / compliance)
5. Take screenshots at: start, key interaction, success/failure
6. End with an audit log `evalScript`
7. Run security scan: `./maestro/utilities/security_scan.sh maestro/flows/`

---

## Banking-Specific Rules

| Rule | Reason |
|------|--------|
| Never log balance values | PCI DSS — financial data in logs |
| Never log full card numbers | PCI DSS — card data protection |
| Always verify OTP step is present in payment flows | PSD2 Strong Customer Authentication |
| Log timestamps on all money movement flows | FCA audit trail requirement |
| Mask sort codes and account numbers in reports | GDPR / PCI DSS |
| Use synthetic test accounts only | Prevents real customer data exposure |

---

## Device Farm Best Practices

**BrowserStack Automate**
- Use `idle_timeout: 90` for payment flows (they involve multiple auth steps)
- Enable video recording in UAT environment (config: `video_recording: true`)
- Tag builds with environment + commit hash for traceability

**Local Emulator / Simulator**
- Use Google APIs target for Android (required for biometric simulation)
- Boot simulator before running — add 30s warm-up in CI
- Clear emulator state between test runs: `adb shell pm clear <package>`

---

## Release Readiness Checklist

Before promoting to UAT/PROD:

- [ ] All smoke tests pass on both platforms
- [ ] Security scan passes (zero hardcoded credentials)
- [ ] Report anonymization verified
- [ ] No `TODO` or `FIXME` in flow files
- [ ] All `optional: true` elements reviewed — intentional?
- [ ] Test data rotated in target environment secrets store
- [ ] API health check passes for target environment
- [ ] Accessibility IDs match current app build (consult devs)
- [ ] PSD2 SCA flows validated with security team
- [ ] Compliance tags up to date in report generator
