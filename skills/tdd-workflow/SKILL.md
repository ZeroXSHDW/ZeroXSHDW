---
name: tdd-workflow
description: Test-driven development process - write tests first, implement minimum code to pass, and refactor
origin: ECC
---

# Test-Driven Development Workflow

## When to Activate

- Use `/tdd` command to start a TDD cycle
- After planning a new feature or bug fix
- When test coverage is below 80%
- Before refactoring existing code

## Core Concepts

The TDD cycle follows three steps:

### 1. RED - Write a failing test
- Write a test that defines the desired behavior before implementing any code
- The test should be specific, isolated, and cover one logical concern
- Run the test suite to confirm the test fails (RED bar)

### 2. GREEN - Implement minimum code to pass
- Write the minimum amount of production code required to make the test pass
- Do not over-engineer; focus only on what's needed to pass the test
- Run the test suite to confirm the test passes (GREEN bar)

### 3. REFACTOR - Improve code structure
- With the test passing, refactor the implementation for clarity, readability, and maintainability
- Ensure all tests still pass after refactoring
- Aim to improve code structure without changing external behavior

## The /tdd Command

```
$ /tdd [--feature <name>] [--path <directory>
```

### Parameters

| Parameter | Description |
|-----------|-------------|
| `--feature` | Feature name or description (optional) |
| `--path` | Target directory or file path for TDD (optional) |

## Typical TDD Session Output

```
$ /tdd --feature "user authentication"
Starting TDD cycle for: user authentication

Step 1: Write test - Created tests/authentication.test.ts
Test result: Failing (RED) - Expected behavior not yet implemented

Step 2: Implement minimum code - Created src/auth/auth.service.ts
Test result: Passing (GREEN) - Authentication functionality works

Step 3: Refactor - Improved auth service structure
Test result: Passing (GREEN) - All tests still pass after refactoring

TDD cycle complete. Coverage: 85%
```

## Detailed Breakdown

```
$ /tdd --detail --feature "payment processing"

TDD Cycle Report:
-----------------

Feature: payment processing

Step 1: Write test
- File: tests/payment/payment.test.ts
- Status: Failing (RED)
- Message: "Payment not implemented"

Step 2: Implement minimum code
- File: src/payment/payment.service.ts
- Status: Passing (GREEN)
- Message: Payment processing works

Step 3: Refactor
- File: src/payment/payment.service.ts
- Status: Passing (GREEN)
- Improvements: Extracted interfaces, improved error handling

Coverage Impact:
- Unit tests: 82%
- Integration tests: 76%
- E2E tests: 88%

Areas needing tests:
- Payment failure scenarios
- Refund functionality
- Edge cases for amount validation
```

## Best Practices

- [ ] Always write the test BEFORE the implementation code
- [ ] Keep tests focused on one logical concern each
- [ ] Aim for 80%+ test coverage as per contributing guidelines
- [ ] Never skip the refactor step - it ensures code quality
- [ ] Run full test suite after each step
- [ ] Add tests for edge cases and error conditions
- [ ] Critical user flows and security-sensitive code should have higher coverage thresholds

## Related Skills

- `tdd-guide` - Test-driven development agent guidance
- `security-review` - Security-sensitive code should have higher coverage