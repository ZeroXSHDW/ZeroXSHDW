# Security Review Report

**Repository:** /home/user/repos/ZeroXSHDW  
**Date:** 2026-12-05  
**Reviewer:** Security Reviewer Agent

## Executive Summary

This security review identified several issues ranging from **critical dependency vulnerabilities** to **potential path traversal risks**. The codebase follows good security practices overall, but requires attention to dependency management and one specific code path.

---

## 🔴 Critical Issues (Fix Immediately)

### 1. Insecure Dependencies - npm audit vulnerabilities

**Severity:** CRITICAL  
**Location:** /home/user/repos/ZeroXSHDW/.opencode/package.json  
**Tool:** npm audit

```
# npm audit report

cross-spawn  7.0.0 - 7.1.0
Severity: critical
cross-spawn: Command injection on Windows when spawning batch files - GHSA-ghv9-86vm-4v8m
cross-spawn: Argument injection on Windows via backslashes before a double quote - GHSA-m6qr-m48x-3xhh
cross-spawn: Command injection on Windows when the command is not a plain program name or path - GHSA-w3gc-668g-rf8f
fix available via `npm audit fix --force`
3 critical severity vulnerabilities
```

**Impact:** These vulnerabilities affect `cross-spawn` which is a dependency of `@opencode-ai/sdk` → `@opencode-ai/plugin`. They could allow command injection attacks on Windows platforms.

**Remediation:**
```bash
npm audit fix --force
# Or upgrade to remove vulnerable versions
```

---

## 🟠 High Issues (Fix Soon)

### 2. Potential Path Traversal in changed-files-store.ts

**Severity:** HIGH  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/changed-files-store.ts`, lines 12-17

**Code:**
```typescript
function toRelative(p: string): string {
  if (!p) return ""
  const normalized = path.normalize(p)
  if (path.isAbsolute(normalized) && worktreeRoot) {
    const rel = path.relative(worktreeRoot, normalized)
    return rel.startsWith("..") ? normalized : rel  // ← VULNERABILITY
  }
  return normalized
}
```

**Issue:** When an absolute path with `..` components is provided that resolves outside the worktree, the function returns the original absolute path (`normalized`) instead of the relative path. This could allow path traversal attacks if user-supplied paths are processed without proper validation.

**Impact:** Potential access to files outside the intended worktree directory.

**Remediation:**
```typescript
function toRelative(p: string): string {
  if (!p) return ""
  const normalized = path.normalize(p)
  if (path.isAbsolute(normalized) && worktreeRoot) {
    const rel = path.relative(worktreeRoot, normalized)
    // Ensure the relative path doesn't escape the worktree
    if (rel.startsWith("..")) {
      // Path escapes worktree - reject or sanitize
      return ""  // or throw error
    }
    return rel
  }
  return normalized
}
```

---

## 🟡 Medium Issues (Fix in Next Sprint)

### 3. Hardcoded Secret Patterns in security-audit.ts

**Severity:** MEDIUM  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/tools/security-audit.ts`, lines 138-146

**Code:**
The security-audit tool contains regex patterns for detecting secrets, including:
- `sk-[a-zA-Z0-9]{32,}` - OpenAI API Key pattern
- `ghp_[a-zA-Z0-9]{36}` - GitHub Token pattern  
- `aws[_-]?secret[_-]?access[_-]?key` - AWS Secret pattern

**Issue:** While these patterns are intended for *scanning* (detecting) secrets, their presence in source code could mistakenly be viewed as hardcoded secrets. Additionally, the patterns themselves could have false positives.

**Impact:** False positives in security scanning; potential misunderstanding of code intent.

**Remediation:**
- Add comments clarifying these are detection patterns only
- Consider moving to a separate scanning utility file
- Add `.env` to ignore patterns already present in the code

---

### 4. eval() Detection Pattern in security-audit.ts

**Severity:** MEDIUM  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/tools/security-audit.ts`, line 233

**Code:**
```typescript
{ pattern: /\beval\s*\(/g, name: "eval() usage - potential code injection" },
```

**Issue:** The pattern detects `eval()` usage but the security-audit tool itself doesn't introduce this vulnerability - it's a detection mechanism.

**Impact:** False positives; `eval()` may be legitimately used in controlled contexts.

**Remediation:**
- Add context to the finding message
- Distinguish between dangerous and legitimate eval usage

---

## 🟢 Low Issues (Future Enhancement)

### 5. No Test Coverage for Security Critical Paths

**Severity:** LOW  
**Location:** Throughout the repository

**Issue:** No test files exist for security-critical functionality. The codebase follows TDD with 80%+ coverage requirement, but security-specific tests are absent.

**Impact:** Inability to regression-test security fixes.

**Remediation:**
- Add unit tests for `toRelative()` function
- Add integration tests for secret scanning
- Ensure 80%+ coverage includes security-critical code paths

---

### 6. Missing Security Headers Configuration

**Severity:** LOW  
**Location:** No web application code found (this is a plugin infrastructure)

**Issue:** No CSP, HSTS, or other security headers configured since this is not a web server.

**Impact:** N/A - not applicable to this codebase type.

**Remediation:** N/A

---

## ✅ Security Best Practices Already Implemented

1. **Environment Variable Usage** - `.env.example` is properly tracked in git, actual `.env` files are gitignored
2. **Gitignore Configuration** - `.env`, `.env.*` patterns are properly gitignored (except `.env.example`)
3. **No Hardcoded Secrets** - No actual API keys, passwords, or tokens found in source code
4. **Principle Compliance** - README enforces CYBER-DECK · LOCAL-FIRST · NO CLOUD · NO TELEMETRY
5. **Sensitive File Permissions** - security-scan.sh validates file permissions
6. **CI Workflow Security** - GitHub Actions workflow has proper branch restrictions
7. **Command Input Sanitization** - `git-summary.ts` validates git ref names to prevent shell injection
8. **Proper Process Spawning** - `ecc-runtime-support.ts` uses `spawn` with separated arguments (not `shell: true`)

---

## 📊 Risk Assessment Summary

| Severity | Count | Status |
|----------|-------|--------|
| CRITICAL | 1 | ✅ Fix: npm audit fix |
| HIGH | 1 | ✅ Fix: path traversal validation |
| MEDIUM | 2 | ⚠️ Fix: add comments/documentation |
| LOW | 2 | ⚠️ Fix: add security tests |
| **Total** | **6** | |

---

## 🛠️ Recommended Action Items

1. **Immediate (Critical):**
   - Run `npm audit fix --force` to resolve cross-spawn vulnerabilities
   - Verify no breaking changes from the fix

2. **Short-term (High):**
   - Fix the `toRelative()` function in `changed-files-store.ts` to prevent path traversal
   - Add validation to ensure relative paths stay within worktree boundaries

3. **Medium-term (Medium):**
   - Add clarifying comments to security-audit.ts patterns
   - Document that patterns are for detection only, not actual secrets
   - Add security-focused unit tests

4. **Long-term (Low):**
   - Implement automated security testing in CI pipeline
   - Add dependency monitoring (regular npm audit runs)
   - Consider adding a security lint rule similar to eslint-plugin-security

---

## 📝 Remediation Notes

**Important:** After fixing the path traversal vulnerability in `changed-files-store.ts`, review all code that calls `toRelative()` to ensure proper error handling for the case when a path escapes the worktree boundary.

**Dependency Update:** Running `npm audit fix --force` may update `@opencode-ai/plugin` to v1.3.13 which is a breaking change. Review the changelog and test thoroughly.

**Testing:** After all fixes, run the existing test suite to ensure no regressions:
```bash
bash test-validate-readme.sh
```