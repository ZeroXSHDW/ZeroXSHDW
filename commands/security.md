---
description: Run comprehensive security review
---

# Security Command

## Purpose

Execute a complete security review of the codebase using the security-reviewer agent. This checks for vulnerabilities, hardcoded secrets, authentication issues, API endpoint security, and sensitive data handling.

## Usage

```
/security [target-path]
```

## Workflow

This command invokes the `security-reviewer` agent which will:

1. **Scan for vulnerabilities** - Detect OWASP Top 10 issues, injection flaws, XSS, CSRF
2. **Check secret handling** - Find hardcoded API keys, passwords, tokens
3. **Review authentication/authorization** - Verify auth flows, session management
4. **Validate input sanitization** - Check all user input boundaries
5. **Audit sensitive data** - Ensure PHI/PII protection, encryption at rest/in transit
6. **Review API security** - Rate limiting, CORS, security headers

## Examples

### Example: Full Project Security Review
Input: `/security`
Action: Reviews entire codebase for security issues

### Example: Targeted Review
Input: `/security src/auth`
Action: Focuses on authentication module

### Example: Pre-commit Check
Input: `/security --staged`
Action: Reviews only staged changes for security issues

## Output

The command returns a security review report with:
- **CRITICAL** - Must fix before merge (exposed secrets, SQL injection)
- **HIGH** - Should fix soon (weak auth, missing rate limiting)
- **MEDIUM** - Should fix (missing security headers, weak crypto)
- **LOW** - Nice to fix (info disclosure, minor config issues)

Each finding includes:
- File location and line number
- Vulnerability description
- Recommended fix
- Reference to security standard (OWASP, CWE)

## Integration

This command works with the existing security infrastructure:

- `security-scan.sh` - Automated security checks (run via hooks)
- `security-reviewer` agent - Deep security analysis
- `hooks/hooks.json` - Automatic scans on git operations

## Related Commands

- `/verify` - Full project verification (includes security scan)
- `/code-review` - General code quality review
- `/tdd` - Test-Driven Development workflow