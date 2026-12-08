---
description: Run automated security scan checks
---

# Security Scan Command

## Purpose

Execute the automated security scan script (`security-scan.sh`) that checks for:
- Environment file exposure (.env files in git)
- Hardcoded secrets and API keys
- CI/CD workflow security
- Security principle compliance
- File permissions on sensitive files
- Git commit message hygiene

## Usage

```
/security-scan [--verbose]
```

## Workflow

This command runs the `./security-scan.sh` script which performs the following checks:

1. **Environment File Protection** - Verifies `.env` is gitignored, `.env.example` is tracked
2. **Secret Detection** - Scans for AWS keys, passwords, tokens in codebase
3. **CI/CD Security** - Reviews GitHub Actions for security best practices
4. **Principle Compliance** - Checks CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY in README
5. **File Permissions** - Ensures sensitive files aren't world-writable
6. **Git Commit Hygiene** - Validates no secrets in commit messages

## Examples

### Example: Standard Scan
Input: `/security-scan`
Action: Runs all security checks with standard output

### Example: Verbose Scan
Input: `/security-scan --verbose`
Action: Runs all checks with detailed output

## Output

The command returns a summary with:
- ✅ Pass/fail for each check category
- Detailed findings for any failures
- Overall pass/fail status (exit code 0 = all pass, 1 = failures)

## Integration

- **Hooks**: Automatically runs before `git commit` and `git push` via `hooks/hooks.json`
- **CI/CD**: Can be added to GitHub Actions workflows
- **Verification**: Part of `/verify` command

## Related Commands

- `/security` - Deep security review using security-reviewer agent
- `/verify` - Full project verification including security scan
- `/code-review` - General code quality review