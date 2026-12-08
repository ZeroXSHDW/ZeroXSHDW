---
description: Run comprehensive project verification including tests, security, and codebase health
---

# Verify Command

## Purpose

Execute a complete project health verification that checks:
- README.md compliance with cyber-deck theme standards
- All 50 test suite tests passing
- Security scan for vulnerabilities and best practices
- Git history and commit hygiene
- Code consistency and structure

## Usage

```
/verify
```

## Workflow

This command performs the following verification steps:

1. **README Validation** - Validates README.md for:
   - Theme colors (dark background `050a08`, neon cyan `00f0ff`, neon green `00ff88`)
   - Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)
   - Internal markdown link integrity

2. **Test Suite** - Runs all 50 tests covering:
   - Theme color detection
   - Principle detection
   - Link validation
   - JSON output mode
   - NO_COLOR support
   - Timeout enforcement
   - File structure checks

3. **Security Scan** - Checks for:
   - Hardcoded secrets or API keys
   - .env file exposure
   - Git commit message hygiene
   - File permissions
   - Security principle compliance

4. **Git History Review** - Analyzes recent commits for:
   - Conventional commit format
   - No sensitive data in messages
   - Consistent commit patterns

## Output

The command returns a comprehensive verification report with:
- ✅ Pass/fail status for each verification category
- Detailed test results with pass/fail counts
- Security scan findings
- Summary with overall project health

## Examples

### Example: Full Verification
Input: `/verify`
Action: Runs all verification checks and reports overall health

### Example: Quick Test Run
Input: (same)
Action: Validates README, runs 50 tests, performs security scan, summarizes health

## Integration

This command integrates with the existing verification ecosystem:

- `validate-readme.sh` - README and link validation
- `test-validate-readme.sh` - Test suite execution  
- `security-scan.sh` - Security vulnerability scanning

All scripts are already integrated with hooks and CI/CD pipelines.

## Exit Codes

- `0` - All verification checks passed
- `1` - One or more verification checks failed (details provided in output)

## Related Commands

- `/tdd` - Test-Driven Development workflow
- `/security-scan` - Comprehensive security review