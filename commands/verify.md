---
description: Comprehensive verification and quality checks for code changes
---

# Verify - Code Verification and Quality Checks

## Purpose

Run comprehensive verification checks on code changes before committing. This command performs quality gate checks including lint errors, type errors, test results, and security scanning. Ensures production-ready code before it's committed to the repository.

## Usage

```
/verify [--strict] [--security] [--detailed] [--fix]
```

- `--strict` — Enable strict mode with additional checks (type checking, unused vars, etc.)
- `--security` — Run security scan on changed files
- `--detailed` — Show detailed output for each verification step
- `--fix` — Attempt to auto-fix fixable issues (lint errors, formatting)

## Workflow

### Step 1: Run Linter

Execute the linter to check for code style and potential issues:

```bash
npm run lint
# or
pnpm lint
# or
yarn lint
```

The linter checks for:
- Code style violations
- Unused variables and imports
- Incorrect imports and missing exports
- Formatting issues

### Step 2: Type Check

Run TypeScript type checking to catch type errors:

```bash
npx tsc --noEmit
```

This validates:
- Type correctness
- Interface compliance
- Generic type constraints

### Step 3: Security Scan

Run security checks to identify vulnerabilities:

```bash
npm audit
# or for security-focused linting
npm run security-scan
```

Checks for:
- Dependencies with known vulnerabilities
- Hardcoded secrets (API keys, tokens, passwords)
- Injection vulnerabilities
- Unsafe patterns

### Step 4: Run Tests

Execute the test suite to verify functionality:

```bash
npm test
# or with coverage
npm test -- --coverage
```

### Step 5: Verify Coverage Threshold

Ensure coverage meets the 80% minimum requirement:

```bash
npm run coverage
```

## Output

### Basic verification output

```
$ /verify
🔍 Running verification checks...

✅ Linting passed (no issues)
✅ Type checking passed
✅ Security scan passed (no vulnerabilities)
✅ Tests passed (45 test suites)
✅ Coverage: 92% (above 80% threshold)

Verification complete. Code is ready to commit.
```

### Detailed verification output

```
$ /verify --detailed --security
🔍 Running verification checks...

📋 Step 1: Linting
   Running ESLint...
   Files scanned: 127
   Issues: 0 errors, 0 warnings
   ✅ Passed

📋 Step 2: Type Checking
   Running TypeScript compiler...
   Files checked: 89 source files
   Errors: 0
   ✅ Passed

📋 Step 3: Security Scan
   Running security checks...
   - Dependency audit: 0 vulnerabilities
   - Secret detection: 0 hardcoded secrets found
   - Pattern analysis: No unsafe patterns detected
   ✅ Passed

📋 Step 4: Testing
   Running test suite...
   - Unit tests: 82% coverage
   - Integration tests: 78% coverage
   - E2E tests: 91% coverage
   Tests: 45 passed, 0 failed
   ✅ Passed

📋 Step 5: Coverage Report
   Overall coverage: 92%
   Threshold: 80%
   ✅ Passed

Verification complete. All checks passed.
```

### Failed verification output

```
$ /verify
🔍 Running verification checks...

❌ Linting failed
   Found 3 errors in src/utils.ts:
   - Line 42: Unused variable 'temp'
   - Line 105: Missing semicolon
   - Line 203: Import 'fs' is unused

⚠️  Type checking failed
   Found 2 errors:
   - src/auth.ts:15: Type 'string | undefined' is not assignable to type 'string'
   - src/types.ts:8: Property 'id' is missing in type

❌ Security scan failed
   Found 1 potential issue:
   - Hardcoded API key pattern detected in src/config.ts:22

❌ Tests failed
   - 3 tests failed
   - Coverage: 65% (below 80% threshold)

❌ Verification failed. Please fix the issues above before committing.
Run with --fix to auto-fix lint errors.
```

## Fix Mode

The `--fix` flag automatically fixes fixable issues:

```bash
$ /verify --fix
🔧 Auto-fixing fixable issues...

Fixed:
- src/utils.ts:42 - Removed unused variable
- src/components/Button.tsx - Added missing semicolon
- src/styles.css - Applied Prettier formatting

Re-running verification...
✅ All checks passed
```

## Strict Mode

The `--strict` flag enables additional checks:

- Unused variables and imports
- Implicit any types
- Strict null checks
- Unused exports
- Dead code detection

## Security Checks

The `--security` flag performs enhanced security scanning:

- Dependency vulnerability audit
- Secret detection (API keys, tokens, passwords, private keys)
- Injection vulnerability patterns
- Unsafe coding patterns
- Permission checks

## Exit Codes

- `0` — All verification checks passed
- `1` — One or more verification checks failed

## Related Commands

- `/tdd` — Test-driven development workflow
- `/test-coverage` — Test coverage analysis
- `/quality-gate` — Comprehensive quality checks

## Best Practices

- Run `/verify` before every commit
- Never commit code that fails verification
- Use `--fix` to auto-fix lint errors
- Address all security issues immediately
- Maintain 80%+ test coverage
- Write tests before implementation (TDD)

## Notes

- Verification should pass on every commit
- Security issues should be fixed immediately
- Never suppress lint errors in production code
- Always investigate failed tests before committing