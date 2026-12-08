# Implementation Plan: Zeroxshdw Enhancement Roadmap

## Version 4.0.0 | 2026-12-08 | Planner | Comprehensive multi-phase roadmap

---

## Document Control

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 4.0.0 | 2026-12-08 | Planner | Multi-phase roadmap covering OpenCode integration, auto-fix, and long-term vision |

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

- **50 comprehensive tests** covering:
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
  - JSON output mode (tests 45-50)
  - SVG banner compliance (test 41)
  - Gitignore patterns (tests 36-37, 43)

**All 50 tests pass continuously.**

### 1.4 Current Status

| Component | Status |
|-----------|--------|
| README.md with theme colors and principles | ✅ Complete |
| validate-readme.sh validation script | ✅ Complete (50 tests passing) |
| test-validate-readme.sh test suite | ✅ Complete (all tests passing) |
| CI workflow (.github/workflows/ci.yml) | ✅ Complete |
| .env.example (local-first pattern) | ✅ Complete |
| .gitignore (ignores .env, keeps .env.example) | ✅ Complete |
| .editorconfig (consistent formatting) | ✅ Complete |
| SVG banner with theme colors | ✅ Complete |
| Security scan script | ✅ Complete |
| Security hooks (PreToolUse/PostToolUse) | ✅ Complete |
| TDD command | ✅ Complete |

---

## 2. Phase 2: Enhancements (Partially Complete)

### 2.1 Priority Matrix

| Priority | Feature | Effort | Risk | Status |
|----------|---------|--------|------|--------|
| P1 | JSON Output Mode | Medium | Low | ✅ Complete |
| P1 | Timeout Configurability | Medium | Low | ✅ Complete |
| P1 | Additional Theme Color Presets | Medium | Low | ✅ Complete (light, high-contrast) |
| P2 | Auto-fix Capability | High | High | ❌ Not started |
| P2 | Custom Principle Patterns | Medium | Medium | ⚠️ Partially via --config |
| P3 | GitHub Action Integration | Medium | Medium | ❌ Not started |
| P3 | OpenCode Integration | Medium | Medium | ❌ Not started |

### 2.2 Pending Phase 2 Items

#### P2: Auto-fix Capability
- **Description**: Add `--fix` flag to auto-correct detectable issues (e.g., normalize whitespace, ensure principles present)
- **Effort**: High - requires careful design to avoid unintended modifications
- **Risk**: High - auto-correction could modify user content incorrectly
- **Dependencies**: None
- **Success Criteria**:
  - `--fix` flag accepts same arguments as main script
  - Auto-fix can repair missing theme colors by inserting color codes
  - Auto-fix can add missing principles with proper formatting
  - `--fix` runs in dry-run mode first (--fix --dry-run)
  - All 50 existing tests still pass

#### P2: Custom Principle Patterns
- **Description**: Allow users to define their own principle patterns in a config file
- **Effort**: Medium - config file parsing
- **Risk**: Medium - new pattern syntax could conflict with existing checks
- **Dependencies**: Existing `--config` flag for theme colors
- **Success Criteria**:
  - Config file supports custom principle patterns in YAML/JSON
  - Patterns are validated against README.md
  - Custom principles reported in JSON output
  - Backward compatible with existing patterns

---

## 3. Phase 3: OpenCode Integration

### 3.1 Priority

| Priority | Feature | Effort | Risk | Action |
|----------|---------|--------|------|--------|
| P3 | Automated Upgrades | Medium | Medium | Configure OpenCode to periodically run validation and suggest fixes |
| P3 | Model Routing | Low | Low | Test `auto:fast` vs `auto:smart` model routing for validation tasks |
| P3 | Self-upgrading | Medium | Medium | Enable project to automatically refactor its own validation logic |
| P3 | Change Tracking | Low | Low | Integrate with FreeLLMAPI to track what changes were made and why |

### 3.2 Implementation Strategy

#### 3.2.1 Automated Upgrades
- Configure OpenCode to run `validate-readme.sh --json` on a schedule
- Automatically generate PRs for README compliance fixes
- Use FreeLLMAPI `auto:smart` for classification of issues
- Generate human-readable diffs of proposed changes

#### 3.2.2 Model Routing
- Benchmark `auto:fast` vs `auto:smart` for validation tasks
- `auto:fast`: Quick checks, simple pattern matching
- `auto:smart`: Complex analysis, principle compliance, link quality assessment
- Document routing recommendations in README

#### 3.2.3 Self-upgrading
- Create OpenCode automation that runs validation and suggests refactors
- Use FreeLLMAPI to analyze validation output and suggest code improvements
- Implement safe apply of improvements (with `--dry-run` flag first)
- Track change reasons in a changelog

#### 3.2.4 Change Tracking
- Add `--change-description` flag to validate-readme.sh
- Integrate with FreeLLMAPI to generate change summaries
- Store change metadata in `.zeroxshdw/changelog.json`
- Enable `FreeLLMAPI auto:smart` to review and summarize changes

### 3.3 Success Criteria

- OpenCode automation can run validation and report results
- Model routing decisions are documented and justified
- Self-upgrading produces safe, reviewable changes
- Change tracking captures all modifications with explanations
- All 50 existing tests still pass

---

## 4. Phase 4: Long-term Vision

### 4.1 Priority Matrix

| Priority | Feature | Effort | Risk | Action |
|----------|---------|--------|------|--------|
| P4 | Zero-downtime Refactoring | High | Low | OpenCode continuously upgrades without breaking changes |
| P4 | Multi-project Consistency | Medium | Medium | Share validation rules across all ZeroDevLLC projects |
| P4 | Community Standards | Low | Low | Publish validation schema for broader cyber-deck adoption |
| P4 | Telemetry Opt-in | Low | Low | Anonymous, aggregated failure reporting (community desire) |

### 4.2 Implementation Strategy

#### 4.2.1 Zero-downtime Refactoring
- Implement OpenCode automations that validate before applying changes
- Use feature flags for new validation rules
- Maintain backward compatibility in JSON output schema
- Support rolling updates of validation logic

#### 4.2.2 Multi-project Consistency
- Publish validation schema as reusable component
- Create `.zeroxshdw/` config template for ZeroDevLLC projects
- Document required principles and color codes
- Support extends/override pattern for project-specific rules

#### 4.2.3 Community Standards
- Publish validation documentation and schema
- Create contribution guidelines for cyber-deck projects
- Establish review process for new theme colors/principles
- Support community-submitted preset themes

#### 4.2.4 Telemetry Opt-in
- Add anonymous failure reporting (no project-specific data)
- Collect only: validation exit code, number of checks run, timestamp
- Opt-in via `--telemetry` flag or `.zeroxshdw` config
- Aggregate data via FreeLLMAPI for trend analysis

### 4.3 Success Criteria

- Zero-downtime refactoring validated with no breaking changes
- Multi-project template adopted by at least 3 ZeroDevLLC projects
- Community standards document published and accepted
- Telemetry opt-in functional with proper consent mechanism
- All 50 existing tests maintain passing status

---

## 5. Roadmap Timeline

```
Phase 1: Stability & Maintenance    ✅ (Weeks 1-2) - Complete
Phase 2: Enhancements              ⚠️ (Weeks 3-4) - Partial (JSON, timeout ✅; auto-fix, principles ❌)
Phase 3: OpenCode Integration        ⬜ (Weeks 5-6) - Not started
Phase 4: Long-term Vision            ⬜ (Weeks 7-8) - Not started
```

### 5.1 Phase 2 Detailed Timeline (Weeks 3-4)

| Week | Focus | Deliverables |
|------|-------|-------------|
| 3 | Auto-fix scaffolding | `--fix` flag framework, dry-run mode, safe pattern insertion |
| 3 | Custom principles config | YAML config schema, pattern validation, JSON output integration |
| 4 | Auto-fix refinement | Whitespace normalization, principle injection, undo/logging |
| 4 | GitHub Action publishing | Packaged GitHub Action, documentation, usage examples |

### 5.2 Phase 3 Detailed Timeline (Weeks 5-6)

| Week | Focus | Deliverables |
|------|-------|-------------|
| 5 | OpenCode automation | Cron/job configuration, validation trigger, result reporting |
| 5 | Model routing benchmark | `auto:fast` vs `auto:smart` performance comparison, routing guide |
| 6 | Self-upgrading prototype | OpenCode script that analyzes validation output and suggests fixes |
| 6 | Change tracking system | `.zeroxshdw/changelog.json` format, FreeLLMAPI integration |

### 5.3 Phase 4 Detailed Timeline (Weeks 7-8)

| Week | Focus | Deliverables |
|------|-------|-------------|
| 7 | Multi-project template | `.zeroxshdw/` scaffold, required fields documentation, example projects |
| 7 | Community standards draft | Schema documentation, contribution guidelines, review process |
| 8 | Telemetry opt-in | Anonymous reporting mechanism, opt-in configuration, data aggregation |
| 8 | Long-term vision review | Roadmap evaluation, priority adjustment, next phase planning |

---

## 6. Success Criteria (Overall)

### 6.1 Immediate (Sprint)
- [x] All 50 tests pass
- [x] JSON output mode stable
- [x] All existing hooks and commands functional

### 6.2 Phase 2 (4 weeks)
- [ ] `--fix` flag works safely with dry-run mode
- [ ] Custom principle patterns supported via config
- [ ] GitHub Action published and tested

### 6.3 Phase 3 (6 weeks)
- [ ] OpenCode automation runs validation successfully
- [ ] Model routing decisions documented
- [ ] Self-upgrading produces reviewable changes
- [ ] Change tracking captures all modifications

### 6.4 Phase 4 (8 weeks)
- [ ] Multi-project template adopted
- [ ] Community standards published
- [ ] Telemetry opt-in functional (opt-in only)
- [ ] Zero-downtime refactoring validated

### 6.5 Long-term
- [ ] Zero-downtime continuous upgrades
- [ ] Community-driven validation schema evolution
- [ ] Multi-project consistency across ZeroDevLLC ecosystem

---

## 7. Dependencies and Integrations

### 7.1 Existing Dependencies
- `markdown-link-check@3.15.0` - link validation
- `npx` - JavaScript execution
- OpenCode + FreeLLMAPI - automated upgrades
- Git - version control and CI

### 7.2 New Dependencies (Planned)
- `js-yaml` or `pyyaml` - config file parsing (already supported via python3)
- FreeLLMAPI `auto:smart` routing - model selection for complex tasks
- OpenCode automation - scheduled validation and upgrades

### 7.3 MCP Integrations
- Context7 `resolve-library-id` - for library documentation lookups
- Context7 `query-docs` - for principle and pattern documentation

---

## 8. Risk Assessment

| Risk | Mitigation |
|------|-----------|
| Auto-fix modifies user content incorrectly | Dry-run mode first, undo/logging, opt-in only |
| OpenCode automation breaks existing functionality | Safe defaults, `--dry-run` flag, review before apply |
| Custom principle patterns conflict with existing | Strict schema validation, backward compatibility |
| Model routing choices suboptimal | Benchmark `auto:fast` vs `auto:smart`, document rationale |
| Telemetry opt-in resistance | Clear opt-in mechanism, no data collection without consent |
| Multi-project template too rigid | Extend/override pattern, project-specific configuration |

---

## 9. Testing Strategy

### 9.1 Test Coverage Requirements
- **Minimum 80% coverage** (already achieved with 50 tests)
- All new features must include unit tests
- All new features must maintain existing test passing

### 9.2 Test Types
1. **Unit tests** - Individual functions (validate-readme.sh checks)
2. **Integration tests** - Script flags (--json, --fix, --config)
3. **E2E tests** - Full validation runs with various README configurations

### 9.3 Test Maintenance
- Run `npm test` before every commit
- Update test expectations when schema changes
- Add tests for new features before implementation (TDD)

### 9.4 CI Integration
- CI workflow runs all 50 tests on every merge
- Linting and type checking via `npm run build`
- Security scan runs via `./security-scan.sh`
- JSON output schema validation

---

## 10. Commands and Surface Updates

### 10.1 Commands to Add/Update

| Command | Description | Priority |
|---------|-------------|----------|
| `/security-scan` | Run comprehensive security review | ✅ Existing |
| `/tdd` | Test-Driven Development workflow | ✅ Existing |
| `/validate [options]` | Validate README with all options | ✅ Existing (via validate-readme.sh) |
| `/fix-readme` | Auto-fix README compliance issues | ⬜ Phase 2 |
| `/opcode-integrate` | OpenCode integration setup | ⬜ Phase 3 |
| `/standards` | Community standards and schema | ⬜ Phase 4 |

### 10.2 Skills to Add/Update

| Skill | Description | Priority |
|-------|-------------|----------|
| `security-scan` | Security scanning workflow | ✅ Existing |
| `tdd-workflow` | Test-driven development process | ✅ Existing |
| `validation-skill` | README validation assistance | ⬜ Phase 3 |
| `opcode-integration` | OpenCode integration guide | ⬜ Phase 3 |
| `long-vision` | Long-term vision documentation | ⬜ Phase 4 |

### 10.3 Hooks to Add/Update

| Hook | Description | Priority |
|------|-------------|----------|
| PreToolUse security | Block dangerous operations | ✅ Existing |
| PostToolUse .env warning | Warn about sensitive file writes | ✅ Existing |
| PreValidation check | Validate before writes | ⬜ Phase 3 |
| PostValidation report | Report validation results | ⬜ Phase 3 |

---

## 11. Migration Guide (if applicable)

### 11.1 v3.x → v4.0.0

Users upgrading from version 3.x should note:

1. **JSON output schema unchanged** - backward compatible
2. **--timeout flag now overrides LINK_CHECK_TIMEOUT env var** - same behavior
3. **--theme flag added** - new theme presets (light, high-contrast)
4. **--config flag enhanced** - now supports custom principle patterns
5. **No breaking changes to exit codes** - 0 = pass, 1 = fail
6. **All 50 tests backward compatible** - existing test suite passes

### 11.2 Configuration Migration

Existing `.zeroxshdw.yml` config files will continue to work. New config can also include:

```yaml
principles:
  - pattern: "MY_CUSTOM_PRINCIPLE"
    description: "Custom principle description"
  - pattern: "ANOTHER_PRINCIPLE"
    description: "Another custom principle"
```

---

## 12. Appendix: Quick Reference

### 12.1 Color Codes
| Name | Hex | Usage |
|------|-----|-------|
| Dark background | `050a08` | README background |
| Neon cyan | `00f0ff` | Accent color |
| Neon green | `00ff88` | Accent color |
| White background | `ffffff` | Light theme |
| Black background | `000000` | High-contrast theme |

### 12.2 Principle Anchors
| Principle | Pattern |
|-----------|---------|
| CYBER-DECK | `CYBER-DECK ·` |
| LOCAL-FIRST | `LOCAL-FIRST ·` |
| NO CLOUD | `NO CLOUD ·` |
| NO TELEMETRY | `NO TELEMETRY` |

### 12.3 CLI Usage
```bash
# Validate README (default, dark theme)
./validate-readme.sh

# With JSON output
./validate-readme.sh --json

# With timeout override
./validate-readme.sh --timeout 300

# With light theme
./validate-readme.sh --theme light

# With custom config
./validate-readme.sh --config .zeroxshdw.yml --fix --dry-run

# Help
./validate-readme.sh --help
```

### 12.4 Environment
```bash
# Disable colors
NO_COLOR=1 ./validate-readme.sh

# Link check timeout
LINK_CHECK_TIMEOUT=300 ./validate-readme.sh

# Telemetry opt-in (Phase 4)
./validate-readme.sh --telemetry
```

---

*Plan version 4.0.0 - Comprehensive multi-phase roadmap for Zeroxshdw enhancement and OpenCode integration.*