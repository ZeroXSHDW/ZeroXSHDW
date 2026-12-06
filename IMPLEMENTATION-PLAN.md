# Implementation Plan: Zeroxshdw Enhancement Roadmap

## Document Control

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 2.0.0 | 2026-12-06 | Planner | Updated plan with phased implementation approach |

---

## 1. Current State Analysis

### 1.1 Project Overview
**Zeroxshdw** is a ZeroDevLLC cyber-deck project managed via OpenCode + FreeLLMAPI. It validates README.md compliance with cyber-deck theme standards, ensuring:
- Theme colors (dark background `050a08`, neon cyan `00f0ff`, neon green `00ff88`)
- Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)
- Markdown link integrity
- Proper project configuration (.env.example, .gitignore, .editorconfig)

### 1.2 Architecture
The validation script (`validate-readme.sh`) performs checks in three categories:

1. **File presence** - Ensures README.md exists
2. **Theme checks** - Fixed-string grep for color codes and principles
3. **Link checks** - Uses `markdown-link-check@3.15.0` via `npx` with timeout guard

**Key design decisions:**
- Fixed-string grep (`grep -qF`) avoids regex metacharacter issues
- `ALL_PASS` tracking - script continues all checks even if some fail, then exits non-zero
- `timeout -k 5` - kills stuck link checks after 5s grace period
- `LINK_CHECK_TIMEOUT` env var - configurable max seconds (default: 180)
- `NO_COLOR` support - disables ANSI when set
- Graceful error handling - never silent exits, always reports failures

### 1.3 Test Suite
- **44 comprehensive tests** covering:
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

### 1.4 Success Criteria (Current)
- All 44 tests pass continuously
- CI workflow passes on every merge to main
- All tests green
- Script exits 0 on valid README, 1 on failures

### 1.5 Gap Analysis vs Roadmap
| Phase | Item | Status | Priority |
|-------|------|--------|----------|
| Phase 1 | Stability & Maintenance | ✅ Complete | P0 - Done |
| Phase 2 | Timeout configurability | ✅ Complete | P1 - Done |
| Phase 2 | Additional theme color presets | ❌ Not started | P1 |
| Phase 2 | JSON output mode | ❌ Not started | P2 |
| Phase 2 | Custom principle patterns | ❌ Not started | P2 |
| Phase 2 | GitHub Action integration | ❌ Not started | P3 |
| Phase 2 | Auto-fix capability | ❌ Not started | P3 |
| Phase 3 | OpenCode Integration | ❌ Not started | P3 |
| Phase 4 | Long-term Vision | ❌ Not started | P4 |

---

## 2. Implementation Strategy

### 2.1 Phased Approach

This implementation plan follows a **staged rollout** strategy:
- **Phase 1 (Weeks 1-2)**: Core enhancements (JSON output, theme presets)
- **Phase 2 (Weeks 3-4)**: Configuration and auto-fix capabilities  
- **Phase 3 (Weeks 5-6)**: OpenCode integration and automation
- **Phase 4 (Weeks 7-8)**: Long-term vision components

### 2.2 Priority Matrix

| Priority | Feature | Effort | Risk | Recommendation |
|----------|---------|--------|------|----------------|
| P1 | JSON Output Mode | Medium | Low | Start here - enables CI/CD integration |
| P2 | Theme Presets | Medium | Low | Easy win for developer experience |
| P2 | Custom Config Patterns | High | Medium | Increases flexibility |
| P3 | GitHub Action | Medium | Medium | External distribution |
| P3 | Auto-fix Capability | High | High | Powerful but requires careful testing |
| P3 | OpenCode Integration | Medium | Medium | Leverages existing harness |
| P4 | Long-term Vision | High | Low | Strategic, future-focused |

### 2.3 Key Decisions

1. **JSON Output First**: This provides immediate value for CI/CD pipelines and external tooling
2. **Theme Presets Second**: Low-risk, high-visibility enhancement
3. **Config Patterns Third**: Requires careful design for backward compatibility
4. **Auto-fix Last**: Highest risk due to potential for data modification

## 3. Phase 1: Core Enhancements (Weeks 1-2)

### 3.1 P1: JSON Output Mode

**Objective**: Enable programmatic consumption of validation results for CI/CD pipelines.

**Tasks:**
1. Add `--json` flag to argument parsing
2. Implement `output_json()` function
3. Add JSON output to help text
4. Ensure backward compatibility (all existing tests pass)

**Acceptance Criteria:**
- [ ] `--json` flag produces valid JSON output
- [ ] JSON output parses with `jq`
- [ ] Exit codes correct (0 = passed, 1 = failed)
- [ ] All 44 existing tests pass

### 3.2 P1: Additional Theme Color Presets

**Objective**: Support alternate color schemes while maintaining backward compatibility.

**Tasks:**
1. Add theme preset selection logic
2. Implement `cyber` preset (default, current behavior)
3. Implement `retro` preset (1a1a1a, 00aaff, 00ff00)
4. Implement `solarized` preset
5. Add `--theme-preset` flag handling
6. Add preset documentation to help text

**Acceptance Criteria:**
- [ ] `--theme-preset cyber` checks for 050a08, 00f0ff, 00ff88
- [ ] `--theme-preset retro` checks for 1a1a1a, 00aaff, 00ff00
- [ ] Default behavior unchanged (backward compatible)
- [ ] All 44 existing tests pass

## 4. Phase 2: Configuration & Automation (Weeks 3-4)

### 4.1 P2: Custom Principle Patterns

**Objective**: Allow users to define custom principle patterns via config file.

**Tasks:**
1. Design config file schema
2. Implement config file loading
3. Add `--config` flag
4. Merge custom patterns with defaults
5. Add config file example

**Acceptance Criteria:**
- [ ] `.validate-config.json` schema defined
- [ ] `--config` flag loads custom patterns
- [ ] Custom patterns work alongside defaults
- [ ] Graceful fallback when config missing

### 4.2 P3: Auto-fix Capability

**Objective**: Add `--fix` flag to auto-correct detectable issues.

**Tasks:**
1. Add `--fix` and `--fix-dry-run` flags
2. Add `--force` flag for CI mode
3. Implement backup creation
4. Implement auto-correction logic
5. Add dry-run mode
6. Update help text

**Acceptance Criteria:**
- [ ] `--fix-dry-run` shows proposed fixes
- [ ] `--fix` creates backup before modifying
- [ ] `--fix` applies safe corrections
- [ ] `--force` bypasses user confirmation
- [ ] Rollback works from backup

## 5. Phase 3: OpenCode Integration (Weeks 5-6)

### 5.1 Automated Validation

**Objective**: Configure OpenCode to periodically run validation.

**Tasks:**
1. Create automation cron job
2. Configure failure notification
3. Integrate with FreeLLMAPI for suggestions
4. Test model routing (auto:fast vs auto:smart)

### 5.2 Self-upgrading Capabilities

**Objective**: Enable project to automatically refactor validation logic.

**Tasks:**
1. Create upgrade pipeline
2. Implement validation rule versioning
3. Add feature flags
4. Test backward compatibility

## 6. Phase 4: Long-term Vision (Weeks 7-8)

### 6.1 Multi-project Consistency

**Objective**: Share validation rules across ZeroDevLLC projects.

**Tasks:**
1. Create validation schema package
2. Version validation rules
3. Publish to npm

### 6.2 Community Standards

**Objective**: Publish validation schema for broader adoption.

**Tasks:**
1. Document cyber-deck standards
2. Create open-source repo
3. Maintain compatibility

---

## 7. Technical Implementation Details

### 7.1 CLI Argument Structure

**Current arguments:**
```bash
./validate-readme.sh [--help] [--timeout SECONDS]
```

**Enhanced arguments:**
```bash
./validate-readme.sh [--help] [--timeout SECONDS] [--json] 
                     [--theme-preset PRESET] [--config CONFIG] 
                     [--fix] [--fix-dry-run] [--force]
```

### 7.2 JSON Output Schema

```json
{
  "status": "passed" | "failed",
  "timestamp": "ISO8601",
  "theme_checks": {
    "background": {"present": true, "code": "050a08"},
    "neon_cyan": {"present": true, "code": "00f0ff"},
    "neon_green": {"present": true, "code": "00ff88"}
  },
  "principle_checks": {
    "cyber_deck": {"present": true},
    "local_first": {"present": true},
    "no_cloud": {"present": true},
    "no_telemetry": {"present": true}
  },
  "link_check": {
    "valid": true,
    "broken_links": 0,
    "exit_code": 0
  },
  "errors": []
}
```

### 7.3 Config File Schema

```json
{
  "principles": {
    "CUSTOM-PRINCIPLE": "Custom principle tagline"
  },
  "theme_colors": {
    "CUSTOM-BG": "123456"
  }
}
```

## 8. Risk Assessment and Mitigation

### 8.1 Risk Matrix

| Risk | Likelihood | Impact | Mitigation |
|------|------------|--------|------------|
| Breaking existing tests | High | High | Run all 44 tests after each change |
| JSON output format errors | Medium | Medium | Test with `jq`, provide schema docs |
| Auto-fix damaging README | Medium | High | Create backups, use `--fix-dry-run` |
| Theme preset conflicts | Low | Medium | Default to "cyber" preset, document clearly |
| Config file parsing errors | Low | Low | Graceful fallback, validate JSON |

### 8.2 Rollback Strategies

1. **Git tags** before each major change
2. **`--fix-dry-run`** to preview changes
3. **Backup files** (`.validate-backup-<timestamp>`)
4. **Revert to previous version**: `git checkout <tag>`

## 9. Success Metrics and Validation

### 9.1 Quantitative Metrics

| Metric | Target | Measurement |
|--------|--------|-------------|
| Test pass rate | 100% | All 44 tests pass |
| New test coverage | ≥80% | New features tested |
| JSON output validity | 100% | Parses with `jq` |
| CLI argument parsing | 100% | All flags work |

### 9.2 Acceptance Tests

```bash
# Core acceptance tests
./validate-readme.sh                    # Should exit 0
./validate-readme.sh --timeout 300     # Should exit 0 with 300s timeout
./validate-readme.sh --json            # Should exit 0 with JSON output
./validate-readme.sh --theme-preset retro  # Should check retro colors
./validate-readme.sh --config myconfig.json  # Should check custom patterns
./validate-readme.sh --fix-dry-run     # Should show fixes without applying
./validate-readme.sh --help            # Should show all new flags
```

## 10. Quick Reference

### Current CLI Usage
```bash
# Validate README (default)
./validate-readme.sh

# With timeout override
./validate-readme.sh --timeout 300

# Show help
./validate-readme.sh --help
```

### Enhanced CLI Usage (Post-Implementation)
```bash
# Validate README (default)
./validate-readme.sh

# With timeout override
./validate-readme.sh --timeout 300

# JSON output for CI integration
./validate-readme.sh --json

# Validate with alternate theme preset
./validate-readme.sh --theme-preset retro

# Use custom config file
./validate-readme.sh --config .validate-config.json

# Auto-fix detectable issues (creates backup)
./validate-readme.sh --fix

# Dry-run auto-fix (shows what would be fixed)
./validate-readme.sh --fix-dry-run

# Force mode for CI
./validate-readme.sh --fix --force

# Show help (includes all new flags)
./validate-readme.sh --help
```

### Theme Presets

| Preset | Background | Cyan | Green |
|--------|------------|------|-------|
| cyber | 050a08 | 00f0ff | 00ff88 |
| retro | 1a1a1a | 00aaff | 00ff00 |
| solarized | 003838 | 00a0d0 | 85b747 |

---

## 11. Next Steps

1. **Week 1**: Implement JSON output mode
2. **Run tests**: `bash test-validate-readme.sh`
3. **Verify**: All 44 tests pass
4. **Proceed**: To theme presets implementation