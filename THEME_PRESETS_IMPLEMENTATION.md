# Phase 1: Theme Color Presets - Implementation Plan

## Overview
Add support for alternate cyber-deck color schemes while maintaining backward compatibility.

## Features to Implement

### 1. Theme Presets
- **dark** (default): Current theme - `050a08` (bg), `00f0ff` (cyan), `00ff88` (green)
- **light**: Light background with dark accents
- **high-contrast**: Maximum contrast for accessibility
- **custom**: User-defined via config file

### 2. New CLI Flag
```
--theme <preset-name>    # Select theme preset (dark|light|high-contrast|custom)
```

### 3. Config File Support
- File: `.zeroxshdw.yml` or `.zeroxshdw.json`
- Allows custom color definitions
- Merges with selected preset

### 4. Backward Compatibility
- Default to `dark` theme if no flag provided
- Existing behavior unchanged

## Implementation Details

### Theme Definitions (in validate-readme.sh)

```bash
# Theme presets - each theme has colors and optional principle modifications
THEME_PRESETS=(
    # dark (default)
    "dark:050a08:Dark background (#050a08):00f0ff:Neon cyan (#00f0ff):00ff88:Neon green (#00ff88)"
    # light
    "light:ffffff:White background (#ffffff):0066cc:Blue accent (#0066cc):009933:Green accent (#009933)"
    # high-contrast
    "high-contrast:000000:Black background (#000000):ffff00:Yellow accent (#ffff00):00ff00:Bright green (#00ff00)"
)
```

### Config File Format (.zeroxshdw.yml)
```yaml
theme: "dark"              # or light, high-contrast, custom
colors:
  - pattern: "1a1a1a"
    description: "Custom dark background"
  - pattern: "00ffff"
    description: "Custom cyan"
  - pattern: "00ff00"
    description: "Custom green"
principles:
  - pattern: "MY-PROJECT ·"
    description: "Custom project tagline"
```

## Test Plan

### New Tests to Add (8-10 tests)
1. Test: `--theme dark` uses default colors
2. Test: `--theme light` uses light theme colors
3. Test: `--theme high-contrast` uses high-contrast colors
4. Test: Invalid theme name rejected with clear error
5. Test: Custom config file overrides preset colors
6. Test: Config file with custom principles works
7. Test: Config file merges with preset (not replaces)
8. Test: Missing config file falls back to preset
9. Test: `--theme custom` without config file fails gracefully
10. Test: Backward compatibility - no flag defaults to dark

## Risk Assessment
- **Low Risk**: Only adds new validation paths, doesn't modify existing ones
- **Backward Compatible**: Default behavior unchanged
- **Well Tested**: 10 new tests + existing 50 tests

## Implementation Order
1. Add theme preset arrays to validate-readme.sh
2. Add `--theme` argument parsing
3. Add config file loading (YAML/JSON)
4. Modify grep_check to use theme-specific patterns
5. Add comprehensive tests
6. Run full test suite to verify no regressions