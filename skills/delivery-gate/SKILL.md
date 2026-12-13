---
name: delivery-gate
description: Pre-merge quality gate validating build, tests, security, and documentation before delivery
origin: ECC
---

# Delivery Gate Skill

This skill enforces a quality gate before code is committed, merged, or released. It validates that all ECC delivery requirements are met: builds pass, tests pass with coverage, security checks are clean, and documentation is updated.

## When to Activate

This skill should be activated when:
- Preparing to commit or merge a feature branch
- Before opening a pull request
- Cutting a release or tagging a version
- After resolving build or test failures to confirm a clean state
- When CI fails and you need to reproduce the checks locally

## Core Concepts

### Gate Checks

The delivery gate runs a series of checks in order, failing fast on critical blocks:

| # | Check | Requirement | Blocking |
|---|-------|-------------|----------|
| 1 | Build | Compiles without errors | Yes |
| 2 | Tests | All tests pass, 80%+ coverage | Yes |
| 3 | Security | No hardcoded secrets, vulnerabilities | Yes |
| 4 | Type Check | No type errors | Yes |
| 5 | Lint/Format | Passes linting rules | No |
| 6 | Documentation | Updated for public API changes | No |

### Gate Results

Each check produces one of three outcomes:

- **PASS** — Check succeeded, proceed to next
- **WARN** — Non-blocking issue, report but continue
- **FAIL** — Blocking issue, stop and remediate

## Code Examples

### Running the Gate

```bash
# Run all delivery gate checks
npm run build && npm test

# Type check
npx tsc --noEmit

# Security scan before commit
/security-scan
```

### Gate Check Script

```bash
#!/bin/bash
# Pre-delivery validation
set -e

echo "Running delivery gate checks..."

# Check 1: Build
npm run build || { echo "FAIL: Build errors"; exit 1; }

# Check 2: Tests with coverage
npm test -- --coverage || { echo "FAIL: Tests failing"; exit 1; }

# Check 3: Type check
npx tsc --noEmit || { echo "FAIL: Type errors"; exit 1; }

# Check 4: Secrets scan
if grep -rE "(api[_-]?key|secret|token).*['\"]\w{20,}" src/ 2>/dev/null; then
  echo "FAIL: Potential secrets found"
  exit 1
fi

echo "All delivery gate checks passed ✅"
```

### GitHub Actions Integration

```yaml
- name: Delivery Gate
  run: |
    npm ci
    npm run build
    npm test -- --coverage --coverage.thresholds.global=80
    npx tsc --noEmit
```

## Anti-Patterns

### ❌ Don't: Skip the Gate for Small Changes

```bash
# WRONG - "it's just a typo fix"
git commit -m "fix: typo"  # without running tests
```

### ✅ Do: Run the Gate on Every Change

```bash
# CORRECT - always validate
npm test && git commit -m "fix: typo"
```

### ❌ Don't: Mark Failing Tests as Skipped

```typescript
// WRONG - hiding failures
it.skip('should validate input', () => { ... });
```

### ✅ Do: Fix or Explicitly Ticket Failures

```typescript
// CORRECT - tracked with a linked issue
it.skip('should validate input', () => { ... }); // TODO(ECC-123): flaky on CI
```

### ❌ Don't: Lower Thresholds to Pass

```json
// WRONG - gaming the metrics
{ "coverageThreshold": { "global": { "lines": 40 } } }
```

### ✅ Do: Improve Coverage

```json
// CORRECT - maintain the standard
{ "coverageThreshold": { "global": { "lines": 80 } } }
```

## Best Practices

- **Fail fast locally**: Run the gate before every push, not just in CI
- **Keep the gate fast**: Unit tests under 2 minutes; long tests run in CI only
- **Block on security**: Security checks are never bypassed, regardless of deadline
- **Document exceptions**: Any waiver needs a linked issue and an expiry date
- **Re-run after fixes**: Never assume a fix works — verify with the full gate

## Related Skills

- `security-scan` - Security validation checks
- `continuous-learning-v2` - Learning from gate failures over time
- `planning-skill` - Planning work to reduce gate failures
- `test-coverage` - Analyzing and improving test coverage

## Related Agents

- `build-error-resolver` - Fixes build and type errors found by the gate
- `tdd-guide` - Improves test coverage before delivery
- `security-reviewer` - Resolves security findings
- `code-reviewer` - Final quality review at the gate

## Related Commands

- `/verify` - Run verification checks
- `/test-coverage` - Analyze test coverage percentages
- `/security-scan` - Run security validation
- `/commit` - Commit only after the gate passes

## Integration with CI/CD

```yaml
# Gate workflow runs on every PR
name: Delivery Gate
on: [pull_request]
jobs:
  gate:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '22'
          cache: 'npm'
      - run: npm ci
      - run: npm run build
      - run: npm test -- --coverage
      - run: npx tsc --noEmit
```

## References

- [CONTRIBUTING.md](../../CONTRIBUTING.md) - PR process and guidelines
- [AGENTS.md](../../AGENTS.md) - Agent orchestration guidelines
- [VERIFICATION_REPORT.md](../../VERIFICATION_REPORT.md) - Latest verification results