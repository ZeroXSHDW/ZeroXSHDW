---
description: Analyze test coverage and identify gaps
tools: check-coverage, run-tests
---

# Test Coverage Analysis

## Purpose

Analyze the test coverage of the ECC project, including unit tests, integration tests, and E2E tests. Provides a report on coverage percentages and identifies areas with insufficient test coverage. Uses the `check-coverage` tool to read coverage reports from common locations.

## Usage

```
/test-coverage [--threshold <percentage>] [--detail] [--format <json|detailed|summary>]
```

- `--threshold` — Minimum coverage percentage required (default: 80)
- `--detail` — Show detailed per-file coverage breakdown
- `--format` — Output format: json, detailed, or summary (default: summary)

## Workflow

### Step 1: Run Tests with Coverage

First, run the test suite with coverage collection enabled:

```bash
npm test -- --coverage
# or
pnpm test -- --coverage
# or
yarn test --coverage
```

### Step 2: Generate Coverage Report

The test runner will generate a coverage report in the `coverage/` directory:

- `coverage/coverage-summary.json` — JSON summary (used by check-coverage tool)
- `coverage/lcov-report/index.html` — HTML report with detailed breakdown
- `coverage/lcov.info` — LCOV format for CI integration

### Step 3: Analyze Coverage Results

Use the `check-coverage` tool to analyze the coverage:

```
/check-coverage --threshold 80 --detail --format summary
```

### Step 4: Review Low-Coverage Files

Identify files with coverage below the threshold and prioritize testing:

- Critical components: 100% coverage required
- Security-sensitive code: 100% coverage required
- Standard code: 80%+ coverage target
- New features: write tests before implementation (TDD)

## Output

A coverage report showing:

- **Overall coverage percentage** — Total percentage of code covered by tests
- **Coverage by test type** — Unit, integration, and E2E coverage breakdown
- **Low-coverage files** — Files with below-threshold coverage (<80%)
- **Coverage trend** — Comparison with previous runs
- **Recommendations** — Suggestions for improving test coverage

## Examples

### Basic coverage analysis

```
/test-coverage
Overall coverage: 72%
- Unit tests: 78%
- Integration tests: 65%
- E2E tests: 81%

Low-coverage files (below 80%):
- skills/security-scan/SKILL.md (45%)
- commands/ (30%)

Areas needing tests:
- API endpoint handlers
- Hook workflows
- Agent reasoning paths
```

### Detailed coverage breakdown

```
/test-coverage --detail
File                       | Coverage | Status
---------------------------|----------|----------
skills/delivery-gate/      |  92%     | ✅
skills/planning-skill/     |  88%     | ✅
skills/security-scan/      |  45%     | ❌
commands/                  |  30%     | ❌
agents/                    |  67%     | ❌

Uncovered files:
- src/utils/secrets.ts
- hooks/pre-commit-guard.ts
- tools/coverage-analyzer.ts
```

### JSON output for CI integration

```
/test-coverage --format json
{
  "success": false,
  "threshold": 80,
  "total": {
    "lines": 72.5,
    "covered": 15420,
    "percentage": 72.5
  },
  "passed": false,
  "uncoveredFiles": [
    {"file": "src/auth.ts", "percentage": 45},
    {"file": "src/utils.ts", "percentage": 30}
  ],
  "uncoveredCount": 12,
  "suggestion": "Focus on these files:\n- src/auth.ts: 45%\n- src/utils.ts: 30%"
}
```

## Coverage Targets

| Code Type | Minimum Coverage |
|-----------|-----------------|
| Standard code | 80% |
| Financial calculations | 100% |
| Authentication logic | 100% |
| Security-critical code | 100% |
| New features | 80% (write tests first) |

## Test Types to Include

- **Unit Tests** — Individual functions, utilities, helpers
- **Integration Tests** — API endpoints, database operations, tool interactions
- **E2E Tests** — Critical user flows, session workflows
- **Edge Cases** — Empty inputs, null values, max values, boundaries
- **Error Conditions** — Invalid inputs, network failures, permission denied

## Common Coverage Issues

1. **Missing edge case tests** — Add tests for boundary conditions
2. **Error paths not tested** — Add failure scenario tests
3. **Mocked dependencies** — Ensure mocks are exercised
4. **Conditional branches** — Test both true and false paths
5. **New code not covered** — Update test coverage immediately

## Related Skills

- `tdd-workflow` — Test-driven development process
- `e2e-testing` — Test automation strategies

## Related Commands

- `/tdd` — Start TDD workflow for new features
- `/run-tests` — Run specific tests or patterns
- `/quality-gate` — Comprehensive quality checks

## Notes

- The project aims for 80%+ test coverage as specified in the contributing guidelines
- Coverage is measured per file and per function
- Critical user flows and security-sensitive code should have higher coverage thresholds
- Always run the full test suite after adding new tests
- Remove console.log statements before finalizing tests (they will cause test failures)
- New features must include tests written BEFORE implementation (TDD)