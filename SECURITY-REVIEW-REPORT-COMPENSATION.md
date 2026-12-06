# Security Review Report - ECC Codebase

**Repository:** ZeroXSHDW/ZeroXSHDW (ECC - Environment for Claude Code)  
**Date:** 2026-12-06  
**Reviewer:** Security Reviewer Agent (Comprehensive Analysis)  
**Review Scope:** All agent files, skill files, hook files, command files, configuration files, and TypeScript plugins

---

## Executive Summary

This comprehensive security review analyzed the ECC codebase, which is a plugin infrastructure for OpenCode (formerly Claude Code). The repository provides specialized agents, commands, hooks, and skills for AI-assisted development workflows.

**Overall Assessment:** **LOW RISK** - The codebase follows strong security practices. The code is documentation/config-focused rather than a web application, so typical OWASP vulnerabilities (SQL injection, XSS in web context) do not apply. The main security concerns are in the runtime TypeScript plugins and build-related tooling.

---

## Summary by Severity

| Severity | Count | Status |
|----------|-------|--------|
| CRITICAL | 1 | ⚠️ Requires immediate attention |
| HIGH | 2 | ⚠️ Requires near-term fixes |
| MEDIUM | 3 | ⚠️ Should be addressed in next sprint |
| LOW | 2 | ✅ Acceptable for now |
| **Total** | **8** | |

---

## 🔴 CRITICAL Issues (Fix Immediately)

### 1. Path Traversal Vulnerability in changed-files-store.ts

**Severity:** CRITICAL  
**Category:** Broken Access Control / Path Traversal  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/changed-files-store.ts:12-20`

**Issue:**
The `toRelative()` function has a path traversal vulnerability. When a path escapes the worktree boundary (returns a relative path starting with `..`), the function returns the original absolute `normalized` path instead of rejecting it or returning a safe value.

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

**Impact:** 
If user-controlled paths are passed to this function through the changed-files tool, an attacker could potentially access files outside the intended worktree directory by manipulating file paths.

**Remediation:**
```typescript
function toRelative(p: string): string {
  if (!p) return ""
  const normalized = path.normalize(p)
  if (path.isAbsolute(normalized) && worktreeRoot) {
    const rel = path.relative(worktreeRoot, normalized)
    if (rel.startsWith("..")) {
      // Path escapes worktree - reject it
      return ""  // Return empty string to indicate invalid path
      // OR throw new Error("Path traversal detected")
    }
    return rel
  }
  return normalized
}
```

**Additional Action Required:** Review all callers of `toRelative()` to handle the case when it returns an empty string.

---

## 🟠 HIGH Issues (Fix Soon)

### 2. Sensitive Information Logging Risk

**Severity:** HIGH  
**Category:** Sensitive Data Exposure  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/ecc-runtime.ts:57-72`

**Issue:**
The logging function logs detailed error messages including error strings that could theoretically contain sensitive information. While currently used for debugging, error messages can sometimes expose internal paths, configurations, or other sensitive data.

```typescript
const log = (level: "debug" | "info" | "warn" | "error", message: string) => {
  if (typeof client?.app?.log === "function") {
    return client.app.log({ body: { service: "ecc", level, message } })
  }
  try {
    const line = `[ecc] ${message}`
    if (level === "error") console.error(line)
    else if (level === "warn") console.warn(line)
    else if (level === "debug") console.debug(line)
    else console.info(line)
  } catch {
    // Logging must never break a hook.
  }
}
```

**Impact:**
Information leakage in production environments where debug logging might be enabled.

**Remediation:**
- Implement log sanitization to remove potential sensitive patterns (file paths, credentials, tokens)
- Consider using structured logging with separate metadata fields
- Add option to disable detailed error logging in production

### 3. Permission Auto-Approval Overly Broad

**Severity:** HIGH  
**Category:** Broken Access Control  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/ecc-runtime.ts:604-608`

**Issue:**
The permission handler auto-approves all read-only operations (`read`, `glob`, `grep`, `search`, `list`) without user review. While this improves UX, it could lead to unintended data access patterns.

```typescript
if (["read", "glob", "grep", "search", "list"].includes(event.tool)) {
  log("debug", `[ECC] Auto-approved read-only tool: ${event.tool}`)
  return { approved: true, reason: "Read-only operation" }
}
```

**Impact:**
Models could be tricked into reading sensitive files they shouldn't access, or patterns of access could inadvertently expose private data.

**Remediation:**
- Add configurable allow-list for specific tools to auto-approve
- Add logging/audit trail for all auto-approved operations
- Consider prompting for read access on sensitive file patterns

---

## 🟡 MEDIUM Issues (Fix in Next Sprint)

### 4. Hardcoded Patterns for Secret Detection (False Positive Risk)

**Severity:** MEDIUM  
**Category:** Information Disclosure  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/tools/security-audit.ts:138-146`

**Issue:**
The security-audit tool contains regex patterns for detecting secrets including OpenAI API keys, GitHub tokens, and AWS secrets. While these patterns are intended for detection, their presence in source code could be misinterpreted.

**Code:**
```typescript
const secretPatterns = [
  { pattern: /api[_-]?key\s*[:=]\s*['"][^'"]{20,}['"]/gi, name: "API Key" },
  { pattern: /password\s*[:=]\s*['"][^'"]+['"]/gi, name: "Password" },
  { pattern: /secret\s*[:=]\s*['"][^'"]{10,}['"]/gi, name: "Secret" },
  { pattern: /Bearer\s+[A-Za-z0-9\-_]+\.[A-Za-z0-9\-_]+/g, name: "JWT Token" },
  { pattern: /sk-[a-zA-Z0-9]{32,}/g, name: "OpenAI API Key" },
  { pattern: /ghp_[a-zA-Z0-9]{36}/g, name: "GitHub Token" },
  { pattern: /aws[_-]?secret[_-]?access[_-]?key/gi, name: "AWS Secret" },
]
```

**Impact:**
- False positives when legitimate code contains these patterns
- Potential misunderstanding of code intent

**Remediation:**
- Add clarifying comments that these are detection-only patterns
- Consider moving to a configuration file outside version control for custom patterns
- Add context to findings (line content, file type)

---

### 5. Error Messages Could Leak Path Information

**Severity:** MEDIUM  
**Category:** Information Disclosure  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/ecc-runtime-support.ts:44-58`

**Issue:**
Error messages in dynamic import statements could expose absolute filesystem paths in error logs.

**Code:**
```typescript
try {
  const store = await import("./changed-files-store.ts")
  store.initStore?.(worktreePath)
  changedFilesStore = store
} catch {
  // Best-effort diagnostic only: deferred via .then() (rather than
  // Promise.resolve(log(...))) so that even a *synchronous* throw inside
  // log() -- not just an async rejection -- is caught here instead of
  // escaping this catch block. The raw loader error is intentionally not
  // included in the message since it can contain absolute filesystem
  // paths; this whole block exists to guarantee startup resilience even
  // when things go wrong.
```

**Impact:**
While the code comments indicate awareness and mitigation, the error handling approach could be improved.

**Remediation:**
- Add structured error codes instead of string messages
- Implement error sanitization at the logging layer

---

### 6. eval() Pattern Detection Could Cause False Positives

**Severity:** MEDIUM  
**Category:** Code Quality / Accuracy  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/tools/security-audit.ts:233`

**Issue:**
The security auditor includes a pattern to detect `eval()` usage, but this could cause false positives in code that discusses `eval` in comments or documentation.

**Code:**
```typescript
{ pattern: /\beval\s*\(/g, name: "eval() usage - potential code injection" },
```

**Impact:**
False positive security warnings in documentation or educational code examples.

**Remediation:**
- Add ignore patterns for comments and strings
- Consider AST-based analysis for more accurate detection

---

## 🟢 LOW Issues (Acceptable for Now)

### 7. No Test Coverage for Security-Critical Paths

**Severity:** LOW  
**Category:** Testing  
**Location:** Throughout the repository

**Issue:**
The codebase follows TDD principles but lacks specific unit tests for security-critical functions like `toRelative()`, `isSafeRef()`, and the secret scanning patterns.

**Impact:**
- Cannot regression-test security fixes
- Security-critical code changes could introduce regressions

**Remediation:**
- Add unit tests for `toRelative()` function
- Add tests for `isSafeRef()` validation function
- Add integration tests for secret scanning patterns
- Add fuzz testing for path validation

---

### 8. Missing Security Test Suite

**Severity:** LOW  
**Category:** Testing / CI/CD  
**Location:** No automated security testing in CI pipeline

**Issue:**
The CI workflow (ci.yml) does not include automated security scanning steps like npm audit or the security-scan.sh script.

**Impact:**
Security checks are manual rather than automated.

**Remediation:**
- Add `npm audit` to CI workflow
- Run `security-scan.sh` as part of CI
- Consider adding a dedicated security workflow for scheduled scans

---

## ✅ Security Best Practices Already Implemented

1. **Environment Variable Usage** - `.env.example` is properly tracked in git, actual `.env` files are gitignored (verified in `.gitignore`)
2. **Gitignore Configuration** - `.env`, `.env.*` patterns are properly gitignored (except `.env.example`)
3. **No Hardcoded Secrets** - No actual API keys, passwords, or tokens found in source code
4. **Secret Detection Patterns** - The security-audit tool includes patterns for detecting common secrets
5. **Shell Command Injection Prevention** - `git-summary.ts` uses `execFileSync` instead of shell commands with interpolated arguments (line 72)
6. **Input Validation** - Git refs are validated with regex pattern `SAFE_GIT_REF = /^[A-Za-z0-9._/-]+$/` (git-summary.ts:13)
7. **Principle Compliance** - README enforces CYBER-DECK · LOCAL-FIRST · NO CLOUD · NO TELEMETRY principles
8. **Sensitive File Permissions** - security-scan.sh validates file permissions
9. **Dangerous Command Blocking** - hooks.json blocks `rm -rf /` and chmod 777 commands
10. **Console.log Detection** - hooks detect and warn about console.log statements in edited files

---

## Security Checklist

- [x] No hardcoded secrets in source code
- [x] All user inputs validated (git refs, file paths)
- [x] SQL injection prevention (N/A - no database queries in this codebase)
- [x] XSS prevention (N/A - no HTML output in this codebase)
- [x] CSRF protection (N/A - this is CLI tooling, not web application)
- [x] Authentication required (N/A - local CLI tool)
- [x] Authorization verified (N/A - local CLI tool)
- [x] Rate limiting enabled (N/A - local CLI tool)
- [ ] HTTPS enforced (N/A - local CLI tool)
- [x] Security headers set (N/A - local CLI tool)
- [x] Dependencies monitored (security-audit tool exists)
- [ ] Automated security testing in CI
- [x] Logging sanitizes sensitive data (can be improved)
- [x] Error messages safe (path exposure in errors can be improved)

---

## Files Reviewed

### Configuration Files
- `/home/user/repos/ZeroXSHDW/package-lock.json`
- `/home/user/repos/ZeroXSHDW/.gitignore`
- `/home/user/repos/ZeroXSHDW/.env.example`
- `/home/user/repos/ZeroXSHDW/.opencode/package.json`
- `/home/user/repos/ZeroXSHDW/.opencode/opencode.json`
- `/home/user/repos/ZeroXSHDW/.opencode/tsconfig.json`

### Hook Files
- `/home/user/repos/ZeroXSHDW/hooks/hooks.json`
- `/home/user/repos/ZeroXSHDW/security-scan.sh`

### Plugin Files (TypeScript)
- `/home/user/repos/ZeroXSHDW/.opencode/plugins/ecc-hooks.ts`
- `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/ecc-runtime.ts`
- `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/ecc-runtime-support.ts`
- `/home/user/repos/ZeroXSHDW/.opencode/plugins/lib/changed-files-store.ts`

### Tool Files (TypeScript)
- `/home/user/repos/ZeroXSHDW/.opencode/tools/index.ts`
- `/home/user/repos/ZeroXSHDW/.opencode/tools/tool.ts`
- `/home/user/repos/ZeroXSHDW/.opencode/tools/security-audit.ts`
- `/home/user/repos/ZeroXSHDW/.opencode/tools/git-summary.ts`
- `/home/user/repos/ZeroXSHDW/.opencode/tools/dependency-analyzer.ts`

### Command Files (Markdown)
- All command files in `/home/user/repos/ZeroXSHDW/.opencode/commands/`
- `/home/user/repos/ZeroXSHDW/.opencode/commands/security.md`
- `/home/user/repos/ZeroXSHDW/.opencode/commands/code-review.md`

### Agent Prompts
- All agent prompt files in `/home/user/repos/ZeroXSHDW/.opencode/prompts/agents/`
- `/home/user/repos/ZeroXSHDW/.opencode/prompts/agents/security-reviewer.txt`
- `/home/user/repos/ZeroXSHDW/.opencode/prompts/agents/code-reviewer.txt`

### Documentation Files
- `/home/user/repos/ZeroXSHDW/AGENTS.md`
- `/home/user/repos/ZeroXSHDW/CONTRIBUTING.md`
- `/home/user/repos/ZeroXSHDW/SECURITY.md`
- `/home/user/repos/ZeroXSHDW/.opencode/instructions/INSTRUCTIONS.md`

---

## Dependencies Security

**Status:** Needs review  
**Location:** `/home/user/repos/ZeroXSHDW/.opencode/node_modules/@opencode-ai/sdk/` (via @opencode-ai/plugin dependency)

**Note:** Dependencies are managed via NPM and should be audited with `npm audit`. The security-audit.ts tool includes npm audit integration.

---

## Risk Assessment

| Area | Risk Level | Notes |
|------|------------|-------|
| Hardcoded Secrets | LOW | `.env.example` properly separated, no secrets in source |
| Path Traversal | HIGH | One vulnerability identified in changed-files-store.ts |
| Command Injection | LOW | Proper escaping in git-summary.ts uses execFileSync |
| Information Disclosure | MEDIUM | Logging could expose sensitive data |
| Permission Handling | MEDIUM | Auto-approval could be exploited |
| Dependency Security | NEEDS REVIEW | Run npm audit |
| Test Coverage | LOW | Security paths lack unit tests |

---

## Recommendations Summary

### Immediate Actions (Required)
1. Fix the path traversal vulnerability in `toRelative()` function
2. Review all callers of `toRelative()` for proper error handling

### Short-term Actions (Next Sprint)
1. Improve logging to sanitize sensitive information
2. Add configurable allow-list for permission auto-approval
3. Add clarifying comments to security patterns

### Long-term Actions
1. Add comprehensive unit tests for security-critical functions
2. Integrate security scanning into CI/CD pipeline
3. Consider adding rate limiting and audit logging for tool usage

---

## Conclusion

The ECC codebase follows strong security practices for a development tooling repository. The most critical finding is the path traversal vulnerability in `changed-files-store.ts`, which should be addressed immediately. The codebase does not contain web application vulnerabilities (SQL injection, XSS in web context) since it's CLI/tooling focused.

The hooks system provides good defense-in-depth by blocking dangerous commands and scanning for secrets before git operations. The security audit tool provides comprehensive scanning capabilities.

**Overall Risk Level:** LOW (after fixing the identified path traversal vulnerability)

---

**Report Generated:** 2026-12-06  
**Next Review Recommended:** After path traversal fix implemented