---
description: Test-Driven Development workflow guide
---

# Test-Driven Development

## Purpose

Guide for implementing features using Test-Driven Development (TDD) methodology. Ensures 80%+ test coverage as specified in the contributing guidelines. Provides a structured approach to writing tests first, implementing minimum code to pass tests, and refactoring.

## Usage

```
$ /tdd [--feature <name>] [--path <directory>]
```

- `--feature` — Feature name or description (optional)
- `--path` — Target directory or file path for TDD (optional)

## Workflow

### Step 1: Write the Test (RED)

1. Write a failing test for the desired functionality before implementing any code
2. The test should define the expected behavior and edge cases
3. Run the test suite to confirm the test fails (RED bar)
4. Ensure the test is specific, isolated, and covers one logical concern

### Step 2: Implement Minimum Code (GREEN)

1. Write the minimum amount of production code required to make the test pass
2. Do not over-engineer; focus only on what's needed to pass the test
3. Run the test suite to confirm the test passes (GREEN bar)
4. Commit the implementation with a clear message

### Step 3: Refactor (IMPROVE)

1. With the test passing, refactor the implementation for clarity, readability, and maintainability
2. Ensure all tests still pass after refactoring
3. Aim to improve code structure without changing external behavior
4. Verify coverage remains at 80%+ after refactoring

### Step 4: Repeat

1. For each new feature or bug fix, repeat the RED-GREEN-REFACTOR cycle
2. Add tests for edge cases and error conditions
3. Maintain comprehensive test coverage across all test types (unit, integration, E2E)

## Output

### Basic TDD session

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

### Detailed TDD breakdown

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

## Notes

- The project aims for 80%+ test coverage as specified in the contributing guidelines
- Critical user flows and security-sensitive code should have higher coverage thresholds
- Always run the full test suite after each TDD cycle step
- Never skip the refactor step; it ensures code quality and maintainability
- TDD is especially important for new features, bug fixes, and refactoring tasks