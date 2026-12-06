# Implementation Plan: Zeroxshdw Enhancement Roadmap

## Document Control

| Version | Date | Author | Description |
|---------|------|--------|-------------|
| 3.0.0 | 2026-12-06 | Planner | Detailed task-level plan for P1: JSON output mode and theme presets |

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

