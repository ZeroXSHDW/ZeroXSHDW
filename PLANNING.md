# Zeroxshdw - Development Plan

## Project Overview

**Zeroxshdw** is a ZeroDevLLC cyber-deck project managed and upgraded via OpenCode + FreeLLMAPI. It is a local-first, no-cloud, no-telemetry project that uses automated engineering upgrades to maintain README.md compliance with cyber-deck theme standards.

**Core Purpose**: Validate and maintain README.md compliance for cyber-deck projects, ensuring:
- Theme colors (dark background, neon cyan, neon green)
- Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)
- Markdown link integrity
- Proper project configuration (.env.example, .gitignore, .editorconfig)

---

## Current Status ✅

**All 44 tests pass.** The project is in a healthy state with complete test coverage.

### Completed Components

| Component | Status |
|-----------|--------|
| README.md with theme colors and principles | ✅ Complete |
| validate-readme.sh validation script | ✅ Complete (44 tests passing) |
| test-validate-readme.sh test suite | ✅ Complete (all tests passing) |
| CI workflow (.github/workflows/ci.yml) | ✅ Complete |
| .env.example (local-first pattern) | ✅ Complete |
| .gitignore (ignores .env, keeps .env.example) | ✅ Complete |
| .editorconfig (consistent formatting) | ✅ Complete |
| SVG banner with theme colors | ✅ Complete |

---

## Architecture

### Validation Script (`validate-readme.sh`)

The script performs checks in three categories:

1. **File presence** - Ensures README.md exists
2. **Theme checks** - Fixed-string grep for:
   - `050a08` (Dark background)
   - `00f0ff` (Neon cyan)
   - `00ff88` (Neon green)
3. **Principle checks** - Fixed-string grep for:
   - `CYBER-DECK ·` (CYBER-DECK tagline)
   - `LOCAL-FIRST ·` (LOCAL-FIRST principle)
   - `NO CLOUD ·` (NO CLOUD principle)
   - `NO TELEMETRY` (NO TELEMETRY principle)
4. **Link checks** - Uses `markdown-link-check@3.15.0` via `npx` with `timeout` guard

Key design decisions:
- **Fixed-string grep** (`grep -qF`) avoids regex metacharacter issues
- **`ALL_PASS` tracking** - script continues all checks even if some fail, then exits non-zero
- **`timeout -k 5`** - kills stuck link checks after 5s grace period
- **`LINK_CHECK_TIMEOUT`** - configurable max seconds (default: 180) before SIGTERM
- **`NO_COLOR`** support - disables ANSI when set
- **Graceful error handling** - never silent exits, always reports failures

### Test Suite (`test-validate-readme.sh`)

44 comprehensive tests covering:
- Script exit behavior (tests 1, 11, 10)
- Theme color detection (tests 2-4, 12-14, 25, 33)
- Principle detection (tests 5-8, 19-22, 24, 26-32)
- Link validation (tests 23, 28, 42)
- Error handling (tests 10, 29, 34, 39)
- YAML syntax (test 15)
- File structure (tests 36-38, 43)
- NO_COLOR support (test 39)
- Working directory independence (test 40)
- Timeout enforcement (test 42)
- Invalid timeout rejection (test 44)

---

## Plan & Roadmap

### Phase 1: Stability & Maintenance ✅ (Current)

- [x] Ensure all 44 tests pass continuously
- [x] Maintain CI workflow integrity
- [x] Keep dependency versions current (markdown-link-check@3.15.0)
- [x] Document all principles and color codes

**Success Criteria**: CI passes on every merge to main; all tests green.

---

### Phase 2: Enhancements (Planned)

| Priority | Enhancement | Description |
|----------|-------------|-------------|
| **P1** | **Timeout configurability** | Expose `--timeout` flag in validate-readme.sh CLI (already partially implemented, verify UX) |
| **P1** | **Additional theme color presets** | Add support for alternate color schemes while maintaining backward compatibility |
| **P2** | **JSON output mode** | Add `--json` flag for programmatic consumption of validation results |
| **P2** | **Custom principle patterns** | Allow users to define their own principle patterns in a config file |
| **P3** | **GitHub Action integration** | Publish the validation script as a reusable GitHub Action for other ZeroDevLLC projects |
| **P3** | **Auto-fix capability** | Add `--fix` flag to auto-correct detectable issues (e.g., normalize whitespace) |
| **P4** | **Dashboard/UI** | Simple web UI for viewing validation results history (leveraging OpenCode upgrade pipeline) |

---

### Phase 3: OpenCode Integration

Since this project is managed via OpenCode + FreeLLMAPI:

- [ ] **Automated upgrades** - Configure OpenCode to periodically run validation and suggest fixes
- [ ] **Model routing** - Test `auto:fast` vs `auto:smart` model routing for validation tasks
- [ ] **Self-upgrading** - Enable the project to automatically refactor its own validation logic
- [ ] **Change tracking** - Integrate with FreeLLMAPI to track what changes were made and why

---

### Phase 4: Long-term Vision

- **Zero-downtime refactoring** - OpenCode continuously upgrades the project without breaking changes
- **Multi-project consistency** - Share validation rules across all ZeroDevLLC projects
- **Community standards** - Publish the validation schema for broader cyber-deck adoption
- **Telemetry opt-in** - Anonymous, aggregated failure reporting (only if community desires)

---

## Project Principles (Enforced by Validation)

Every validated project must adhere to:

1. **CYBER-DECK** - Must contain the CYBER-DECK tagline
2. **LOCAL-FIRST** - Must contain the LOCAL-FIRST principle
3. **NO CLOUD** - Must contain the NO CLOUD principle
4. **NO TELEMETRY** - Must contain the NO TELEMETRY principle
5. **Theme colors** - Must use `050a08` (dark background), `00f0ff` (neon cyan), `00ff88` (neon green)
6. **Local-first config** - `.env` files gitignored, `.env.example` committed
7. **No cloud dependencies** - Validation runs locally without network requirements (links checked with timeout guard)

---

## Quick Reference

### Color Codes
| Name | Hex | Usage |
|------|-----|-------|
| Dark background | `050a08` | README background |
| Neon cyan | `00f0ff` | Accent color |
| Neon green | `00ff88` | Accent color |

### Principle Anchors
| Principle | Pattern |
|-----------|---------|
| CYBER-DECK | `CYBER-DECK ·` |
| LOCAL-FIRST | `LOCAL-FIRST ·` |
| NO CLOUD | `NO CLOUD ·` |
| NO TELEMETRY | `NO TELEMETRY` |

### CLI Usage
```bash
# Validate README (default)
./validate-readme.sh

# With timeout override
./validate-readme.sh --timeout 300

# Show help
./validate-readme.sh --help
```

### Environment
```bash
# Disable colors
NO_COLOR=1 ./validate-readme.sh

# Example .env.example
LINK_CHECK_TIMEOUT=180
NO_COLOR=1
```