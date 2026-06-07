# Compliance Checklist

> Reference: PCI DSS 4.0 · PSD2 · FCA · GDPR UK · WCAG 2.1 AA

This checklist must be reviewed and signed off before any release to Production.

---

## PCI DSS 4.0

| # | Requirement | Test Coverage | Status |
|---|-------------|---------------|--------|
| 1 | No card data stored in test logs | `anonymize_data.sh` masks card numbers | ☐ |
| 2 | No CVV in any file | Security scan checks for CVV patterns | ☐ |
| 3 | Card PAN masked in reports | Last 4 digits only visible | ☐ |
| 4 | Test card numbers are non-production | Use dedicated test BIN ranges | ☐ |
| 5 | Payment authorisation requires SCA | OTP/PIN step present in all payment flows | ☐ |
| 6 | Credentials not in source control | `.gitignore` + security scan enforced | ☐ |
| 7 | Test environment isolated from production | Separate URLs, separate accounts | ☐ |

---

## PSD2 / Strong Customer Authentication (SCA)

| # | Requirement | Framework Implementation | Status |
|---|-------------|--------------------------|--------|
| 1 | SCA on all payments > £30 | `_otp_entry.yaml` included in all payment flows | ☐ |
| 2 | SCA on transfers to new payees | OTP step in `internal_transfer.yaml` | ☐ |
| 3 | SCA on international transfers | OTP + PIN in `international_transfer.yaml` | ☐ |
| 4 | Biometric as valid SCA factor | `login_biometric.yaml` covers biometric flow | ☐ |
| 5 | Session timeout enforced | Test session expiry scenario exists | ☐ |
| 6 | Transaction monitoring audit trail | `[AUDIT]` logs in all financial flows | ☐ |

---

## FCA Requirements

| # | Requirement | Framework Implementation | Status |
|---|-------------|--------------------------|--------|
| 1 | Timestamp on all money movements | `evalScript` audit log in every financial flow | ☐ |
| 2 | Cross-border payment disclosure | FX rate screen assertion in intl transfer | ☐ |
| 3 | Clear error messages for failed transactions | Negative test flows capture error text | ☐ |
| 4 | Vulnerable customer journey accessible | Accessibility testing (WCAG AA) enabled | ☐ |
| 5 | Consumer Duty — clear pricing | Test confirms charges shown before confirmation | ☐ |

---

## GDPR UK

| # | Requirement | Framework Implementation | Status |
|---|-------------|--------------------------|--------|
| 1 | No personal data in test reports | `anonymize_data.sh` run post-execution | ☐ |
| 2 | No personal data in CI logs | Secret masking in all CI pipelines | ☐ |
| 3 | Test data uses synthetic customers | `users.yaml` — no real individuals | ☐ |
| 4 | Right to erasure testable | Test account deletion / data wipe flow | ☐ |
| 5 | Data residency — UK only | `data_residency: UK` in environments.yaml | ☐ |
| 6 | Audit log retention 90 days | `audit_log_retention_days: 90` configured | ☐ |

---

## WCAG 2.1 AA Accessibility

| # | Requirement | Test Coverage | Status |
|---|-------------|---------------|--------|
| 1 | All interactive elements have accessibility IDs | `accessibility.enabled: true` in device config | ☐ |
| 2 | Text contrast ratio ≥ 4.5:1 | Visual regression testing | ☐ |
| 3 | Touch targets ≥ 44×44pt | Element size validation | ☐ |
| 4 | Form fields labelled | Accessibility ID naming convention enforced | ☐ |
| 5 | Error messages accessible | TalkBack / VoiceOver screen reader testing | ☐ |
| 6 | RTL layout correct (Arabic, Urdu) | RTL locale test run | ☐ |

---

## Sign-off

| Role | Name | Date | Signature |
|------|------|------|-----------|
| QA Lead | | | |
| Security Engineer | | | |
| Compliance Officer | | | |
| Release Manager | | | |

---

*This checklist is reviewed per release. Version: 1.0. Owner: QA Chapter.*
