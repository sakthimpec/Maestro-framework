# Framework Architecture

## Overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                    CI/CD PIPELINE LAYER                             │
│   GitHub Actions   Azure DevOps   Jenkins   GitLab CI              │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────────────┐
│                  QUALITY GATE LAYER                                 │
│   Security Scan   YAML Validation   API Health Check               │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────────────┐
│                  TEST EXECUTION LAYER                               │
│              Maestro Test Runner (iOS + Android)                   │
└───────┬───────────────────┬──────────────────────┬─────────────────┘
        │                   │                      │
┌───────▼──────┐  ┌─────────▼────────┐  ┌─────────▼────────┐
│ FLOW LAYER   │  │ CONFIG LAYER     │  │ DATA LAYER       │
│              │  │                  │  │                  │
│ login/       │  │ android.yaml     │  │ dev/users.yaml   │
│ onboarding/  │  │ ios.yaml         │  │ sit/users.yaml   │
│ payments/    │  │ environments.yaml│  │ uat/users.yaml   │
│ transfers/   │  │                  │  │ prod/users.yaml  │
│ accounts/    │  │                  │  │                  │
│ cards/       │  │                  │  │ env vars /       │
│ reusable/    │  │                  │  │ secrets store    │
└──────────────┘  └──────────────────┘  └──────────────────┘
        │
┌───────▼──────────────────────────────────────────────────────────────┐
│                    REPORTING LAYER                                   │
│   HTML Report   JUnit XML   Screenshots   Audit Log                 │
└──────────────────────────────────────────────────────────────────────┘
```

## Design Principles

### 1. Environment Isolation
Each environment (dev/sit/uat/prod) has its own test data file. Configuration switches are made in `environments.yaml` — no code changes required.

### 2. Zero Hardcoded Data
All sensitive values (usernames, passwords, account numbers, sort codes) are loaded from:
1. `.env.<environment>` files (local development)
2. CI/CD secret variables (pipeline execution)
3. HashiCorp Vault / AWS Secrets Manager (enterprise)

### 3. Modular Flow Composition
Flows are composed from reusable sub-flows. Example:
```
login_standard.yaml
  └── _setup.yaml
        ├── _dismiss_dialogs.yaml
        ├── _api_health_check.yaml
        └── _clear_state.yaml
```

### 4. Platform Abstraction
Element selectors use `anyOf` with both `id` (Android resource IDs / iOS accessibility IDs) and `text` fallbacks. This makes flows resilient to platform differences without duplicating files.

### 5. Fail Fast
Pre-flight checks run before Maestro starts:
- Security scan: no hardcoded credentials
- API health: backend reachable
- YAML validation: no syntax errors

## Cross-Platform Locator Strategy

| Priority | Android           | iOS                     | Notes                        |
|----------|-------------------|-------------------------|------------------------------|
| 1st      | `resource-id`     | `accessibilityIdentifier` | Most reliable, refactor-safe |
| 2nd      | `content-desc`    | `accessibilityLabel`    | For icon buttons              |
| 3rd      | `text`            | `label`                 | Fallback; locale-sensitive   |
| 4th      | `index`           | `index`                 | Last resort; avoid           |

Naming convention for accessibility IDs: `<screen>_<element_type>_<name>`
Example: `login_btn_submit`, `dashboard_label_balance`

## Data Flow

```
secrets store / .env file
        │
        ▼
data_loader.sh  ──exports──►  shell environment variables
        │
        ▼
security_scan.sh  ──validates──►  no hardcoded values in flows
        │
        ▼
maestro test ──reads ${VAR}──►  flow YAML files
        │
        ▼
report_generator.sh  ──calls──►  anonymize_data.sh  ──►  HTML report
```

## Compliance Architecture

| Standard   | Implementation                                          |
|------------|---------------------------------------------------------|
| PCI DSS 4.0 | No card data in logs; balance values never logged      |
| PSD2        | SCA (OTP/biometric) steps in all payment flows         |
| FCA         | Audit logs with timestamps on all financial actions    |
| GDPR UK     | Data anonymization before report sharing               |
| WCAG 2.1 AA | Accessibility ID on all interactive elements           |
