---
description: Run verification loop to validate implementation
agent: build
---

# Verify Command

Run verification loop to validate the ECC plugin implementation.

## Your Task

Execute comprehensive verification:

1. **Type Check**: `npx tsc --noEmit` - Ensure no TypeScript errors
2. **Build**: `npm run build` - Compile TypeScript to JavaScript
3. **Plugin Validation**: Verify plugin loads correctly with OpenCode

## Verification Checklist

### Code Quality
- [ ] No TypeScript errors (`npx tsc --noEmit`)
- [ ] No console.log statements in production code
- [ ] Functions < 50 lines
- [ ] Files < 800 lines

### Build
- [ ] Build succeeds (`npm run build`)
- [ ] Type definitions generated in `dist/`
- [ ] Plugin entry points compile correctly

### Plugin Structure
- [ ] `.opencode/plugins/ecc-hooks.ts` exists and compiles
- [ ] `.opencode/plugins/lib/ecc-runtime.ts` exists and compiles
- [ ] `.opencode/plugins/lib/ecc-runtime-support.ts` exists and compiles
- [ ] Custom tools (`changed-files`, `dependency-analyzer`) compile correctly

### Commands
- [ ] Command files exist in `.opencode/commands/`
- [ ] All 37 commands reference valid files
- [ ] Agent prompts in `.opencode/prompts/agents/` are present

### Skills
- [ ] Existing skills have valid SKILL.md files
- [ ] `skills/security-scan/SKILL.md` is properly formatted

### Security
- [ ] No hardcoded secrets in codebase
- [ ] Hooks.json has security hooks configured
- [ ] Environment files properly protected

## Verification Report

### Summary
- **Status**: [PASS: PASS / FAIL: FAIL]
- **Score**: X/Y checks passed

### Details
| Check | Status | Notes |
|-------|--------|-------|
| TypeScript | PASS:/FAIL: | No type errors |
| Build | PASS:/FAIL: | Build output in dist/ |
| Plugin | PASS:/FAIL: | Hooks plugin loads |
| Commands | PASS:/FAIL: | 37 commands available |
| Skills | PASS:/FAIL: | Valid skill files |

### Action Items
[If FAIL, list what needs to be fixed]

---

**NOTE**: Verification loop should be run before every commit and PR.
