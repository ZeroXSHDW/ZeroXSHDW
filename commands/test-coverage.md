---
description: Analyze test coverage
---

# Test Coverage

## Purpose

Analyze the test coverage of the ECC project, including unit tests, integration tests, and E2E tests. Provides a report on coverage percentages and identifies areas with insufficient test coverage.

## Usage

```
/test-coverage [--detail]
```

- `--detail` — Show detailed per-file coverage breakdown (optional)

## Workflow

1. **Run the test suite** — Execute all tests with coverage collection enabled
2. **Generate coverage report** — Collect and format coverage data
3. **Analyze results** — Summarize overall coverage and highlight low-coverage areas
4. **Output report** — Display coverage summary to the user

## Output

A coverage report showing:

- **Overall coverage percentage** — Total percentage of code covered by tests
- **Coverage by test type** — Unit, integration, and E2E coverage breakdown
- **Low-coverage files** — Files with below-threshold coverage (<80%)
- **Missing test areas** — Key functionality without tests
- **Recommendations** — Suggestions for improving test coverage

## Examples

### Basic coverage analysis

```
$ /test-coverage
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
$ /test-coverage --detail
File                       | Coverage | Status
---------------------------|----------|----------
skills/delivery-gate/      |  92%     | ✅
skills/planning-skill/     |  88%     | ✅
skills/security-scan/      |  45%     | ❌
commands/                  |  30%     | ❌
agents/                    |  67%     | ❌
```

## Notes

- The project aims for 80%+ test coverage as specified in the contributing guidelines
- Coverage is measured using the project's test runner
- Critical user flows and security-sensitive code should have higher coverage thresholds