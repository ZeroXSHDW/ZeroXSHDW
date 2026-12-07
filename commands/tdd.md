---
description: Run Test-Driven Development workflow
---

# TDD Command

## Purpose

Execute a complete Test-Driven Development workflow for new features or bug fixes. This command ensures you write tests first, implement minimally to pass tests, and refactor with confidence.

## Usage

```
/tdd [feature-description]
```

## Workflow

This command invokes the tdd-guide agent which will:

1. **Write tests first (RED)** - Create failing tests that define expected behavior
2. **Implement minimally (GREEN)** - Write the smallest code to make tests pass
3. **Refactor (IMPROVE)** - Clean up code while maintaining test coverage
4. **Verify** - Ensure 80%+ test coverage and all tests pass

## Examples

### Example: New Feature
Input: "Create a user authentication service with login and logout"
Action: Guides through creating auth tests, implementing the service, and refactoring

### Example: Bug Fix
Input: "Fix memory leak in data processing pipeline"
Action: Helps write regression tests, identify root cause, fix, and verify

## Output

The command returns a complete TDD workflow with:
- Failing test files ready to run
- Implementation plan with minimal code
- Refactoring suggestions
- Coverage verification

## Testing

All TDD workflows must achieve 80%+ test coverage. Run `npm test` to verify.