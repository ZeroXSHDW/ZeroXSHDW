---
name: security-scan
description: Comprehensive security scanning workflow for ECC repositories
origin: ECC
---

# Security Scan Skill

This skill provides automated security scanning capabilities using the existing `security-scan.sh` script and integrates with Claude Code hooks for automatic security reviews.

## When to Activate

This skill should be activated when:
- Git commit or push operations are about to happen
- Sensitive files (.env, configuration files) are created or modified
- New code handles authentication, API keys, or credentials
- CI/CD workflows are being configured
- Any code review involves security-sensitive functionality

## Core Concepts

### Security Scan Categories

1. **Environment File Protection** - Ensures `.env` files are gitignored and `.env.example` is properly tracked
2. **Secret Detection** - Scans for hardcoded secrets, API keys, passwords, and tokens
3. **CI/CD Security** - Reviews GitHub Actions workflows for security best practices
4. **Principle Compliance** - Verifies CYBER-DECK, LOCAL-FIRST, NO CLOUD, and NO TELEMETRY principles
5. **File Permissions** - Checks permissions on sensitive files
6. **Git Commit Hygiene** - Validates commit messages don't contain secrets

### Integration Points

- **Hooks**: Automatic security scanning on git operations
- **Commands**: Manual `/security-scan` command invocation
- **Agents**: `security-reviewer` agent for detailed analysis

## Usage

### Automatic Security Scan (via Hooks)

The `hooks/hooks.json` file is automatically loaded by Claude Code. When you run:

```bash
git commit -m "your message"
git push
```

The security scan runs automatically before and after these operations.

### Manual Security Scan

Run the security scan manually:

```bash
./security-scan.sh
```

Or use the Claude Code command:

```
/security-scan
```

### Command Line Options

The security-scan.sh script supports:

```bash
./security-scan.sh                    # Run all checks
./security-scan.sh --verbose          # Verbose output
```

## Code Examples

### Running Security Scan in a Script

```bash
#!/bin/bash
# Run security scan before deployment

echo "Running pre-deployment security checks..."
if ! ./security-scan.sh; then
  echo "❌ Security scan failed - aborting deployment"
  exit 1
fi

echo "✅ Security checks passed - proceeding with deployment"
```

### Custom Security Hook

Add to `.claude/hooks/hooks.json`:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "tool == \"Bash\" && tool_input.command matches \"git push\"",
        "description": "Run security scan before git push",
        "hooks": [
          {
            "type": "command",
            "command": "bash ./security-scan.sh"
          }
        ]
      }
    ]
  }
}
```

## Security Checklist

When the `/security-scan` command runs, it checks:

- [ ] No `.env` files tracked in git (should be gitignored)
- [ ] No hardcoded secrets (AWS keys, passwords, tokens)
- [ ] CI workflows have proper security configurations
- [ ] Security principles are present in README
- [ ] File permissions are appropriate (not world-writable)
- [ ] `.env.example` is tracked, `.env` variants are gitignored
- [ ] No secrets in recent commit messages

## Anti-Patterns

### ❌ Don't: Commit `.env` files

```bash
# WRONG - this will be caught by security scan
echo "DATABASE_URL=postgres://user:pass@localhost/db" > .env
git add .env
git commit -m "Add database config"  # Will be blocked
```

### ✅ Do: Use `.env.example` for documentation

```bash
# CORRECT - template for users
echo "DATABASE_URL=your_database_url_here" > .env.example
echo ".env" >> .gitignore
git add .env.example .gitignore
git commit -m "Add database config template"
```

### ❌ Don't: Hardcode secrets in code

```javascript
// WRONG - will be caught by security scan
// ❌ ANTI-PATTERN EXAMPLE: Never hardcode API keys
// const API_KEY = "sk-proj-1234567890abcdef";  // ❌ Never do this
// Instead, ALWAYS use environment variables:
const API_KEY = process.env.OPENAI_API_KEY;
if (!API_KEY) {
  throw new Error("OPENAI_API_KEY not configured. Set it in your environment.");
}
```

### ✅ Do: Use environment variables

```javascript
// CORRECT - follows 12-factor app methodology
const API_KEY = process.env.OPENAI_API_KEY;
if (!API_KEY) {
  throw new Error("OPENAI_API_KEY not configured. Set it in your environment.");
}
```

## Related Skills

- `coding-standards` - General coding best practices
- `tdd-workflow` - Test-driven development workflow
- `security-review` - Detailed security review process

## Related Agents

- `security-reviewer` - Detailed security vulnerability detection and remediation
- `code-reviewer` - General code quality and maintainability reviews

## Related Commands

- `/security` - Run comprehensive security review
- `/tdd` - Test-driven development workflow
- `/code-review` - Review code changes

## Integration with CI/CD

Add to your GitHub Actions workflow:

```yaml
- name: Run Security Scan
  run: ./security-scan.sh
  env:
    CI: true
```

## References

- [SECURITY.md](./SECURITY.md) - Security policy and reporting
- [security-scan.sh](security-scan.sh) - Security scan script
- [Contributing Guide](CONTRIBUTING.md) - How to contribute securely