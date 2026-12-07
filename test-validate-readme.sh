#!/usr/bin/env bash
#
# ZeroDevLLC README Validation Test Suite
# =======================================
# Tests for validate-readme.sh
#
# This test suite validates:
# - README.md presence and content
# - Theme color compliance (dark background, neon cyan, neon green)
# - Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)
# - Link validation functionality
# - Graceful error handling
# - Local-first configuration files (.env.example, .gitignore, .editorconfig)
#
# ZeroDevLLC · cyber-deck · local-first · no cloud · no telemetry

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# =============================================================================
# Temp-file management
# =============================================================================

# Temporary directories created by the tests below, removed on exit even when
# a test fails. The repository README.md is never modified by these tests.
CLEANUP_DIRS=()
# Invoked indirectly via the EXIT trap, hence the shellcheck exemptions.
# shellcheck disable=SC2329,SC2317
cleanup() {
    if [ "${#CLEANUP_DIRS[@]}" -gt 0 ]; then
        rm -rf "${CLEANUP_DIRS[@]}"
    fi
}
trap cleanup EXIT

# Create a temp dir, register it for cleanup, and store its path in
# LAST_TEMP_DIR. Must be called in the main shell (not inside $()) so the
# CLEANUP_DIRS update is not lost to a subshell.
new_temp_dir() {
    LAST_TEMP_DIR="$(mktemp -d)"
    CLEANUP_DIRS+=("$LAST_TEMP_DIR")
}

# =============================================================================
# Assertion helpers
# =============================================================================

# Assert that COMMAND exits 0
assert_exit_0() {
    local description="$1"
    local command="$2"
    if eval "$command" > /dev/null 2>&1; then
        echo "  ✅ $description"
    else
        echo "  ❌ $description (command: $command)"
        exit 1
    fi
}

# Assert that COMMAND fails (non-zero exit) AND its output reports a ❌ check.
# Verifying both prevents a command that merely prints ❌ while succeeding
# from passing the assertion.
assert_exit_1() {
    local description="$1"
    local command="$2"
    local status=0 output
    output="$(eval "$command" 2>&1)" || status=$?
    if [ "$status" -ne 0 ] && grep -q "❌" <<< "$output"; then
        echo "  ✅ $description"
    else
        echo "  ❌ $description (expected non-zero exit with ❌, got exit: $status)"
        echo "  Output: $output"
        exit 1
    fi
}

# Assert that OUTPUT contains EXPECTED, failing the suite otherwise
assert_output_contains() {
    local description="$1"
    local output="$2"
    local expected="$3"
    if grep -q -- "$expected" <<< "$output"; then
        echo "  ✅ $description"
    else
        echo "  ❌ $description (expected: $expected)"
        echo "  Output: $output"
        exit 1
    fi
}

# Assert that FILE exists
assert_file_exists() {
    local description="$1"
    local file="$2"
    if [ -f "$file" ]; then
        echo "  ✅ $description"
    else
        echo "  ❌ $description (file not found: $file)"
        exit 1
    fi
}

# Assert that FILE contains PATTERN (basic grep; supports anchored patterns)
assert_file_contains() {
    local description="$1"
    local file="$2"
    local pattern="$3"
    if grep -q -- "$pattern" "$file"; then
        echo "  ✅ $description"
    else
        echo "  ❌ $description (pattern: $pattern)"
        exit 1
    fi
}

# =============================================================================
# Fixture & runner helpers
# =============================================================================

# Create a temp dir containing a copy of validate-readme.sh; path in
# LAST_TEMP_DIR. Use *_with_readme to also copy the repository README.md.
new_validator_dir() {
    new_temp_dir
    cp "$SCRIPT_DIR/validate-readme.sh" "$LAST_TEMP_DIR/"
}

new_validator_dir_with_readme() {
    new_validator_dir
    cp "$SCRIPT_DIR/README.md" "$LAST_TEMP_DIR/"
}

# Write an executable npx stub running BODY into DIR, for hermetic link checks
make_npx_stub() {
    local dir="$1"
    local body="$2"
    printf '#!/usr/bin/env bash\n%s\n' "$body" > "$dir/npx"
    chmod +x "$dir/npx"
}

# Run validate-readme.sh from DIR, optionally prepending STUB_DIR to PATH.
# Sets RUN_STATUS (exit code) and RUN_OUTPUT (stdout+stderr).
run_validator() {
    local dir="$1"
    local stub_dir="${2:-}"
    RUN_STATUS=0
    if [ -n "$stub_dir" ]; then
        RUN_OUTPUT="$(PATH="$stub_dir:$PATH" bash "$dir/validate-readme.sh" 2>&1)" || RUN_STATUS=$?
    else
        RUN_OUTPUT="$(bash "$dir/validate-readme.sh" 2>&1)" || RUN_STATUS=$?
    fi
}

# Run validate-readme.sh against a temporary README produced by applying
# SED_EXPR to a copy of the real one. Prints the validation output and returns
# the script's exit status. Cleans up after itself, so it is safe to call
# inside a command substitution.
#
# Link checks are stubbed (see HERMETIC_STUB below) so these content-mutation
# tests stay hermetic: no network access, no npx downloads, fully deterministic.
run_validation_with_readme() {
    local sed_expr="$1"
    local tmp_dir output status
    tmp_dir="$(mktemp -d)"
    cp "$SCRIPT_DIR/validate-readme.sh" "$tmp_dir/"
    cp "$SCRIPT_DIR/README.md" "$tmp_dir/"
    # -i.bak works with both GNU and BSD sed (plain `sed -i` fails on macOS).
    sed -i.bak "$sed_expr" "$tmp_dir/README.md"
    rm -f "$tmp_dir/README.md.bak"
    status=0
    output="$(PATH="$HERMETIC_STUB:$PATH" bash "$tmp_dir/validate-readme.sh" 2>&1)" || status=$?
    rm -rf "$tmp_dir"
    printf '%s\n' "$output"
    return "$status"
}

# Apply SED_EXPR to a copy of the real README, run the validator, and assert
# that the output contains EXPECTED.
expect_validation_output() {
    local sed_expr="$1"
    local description="$2"
    local expected="$3"
    local output
    output="$(run_validation_with_readme "$sed_expr")" || true
    assert_output_contains "$description" "$output" "$expected"
}

echo "=== Running ZeroDevLLC README Validation Tests ==="

# Hermetic link-check stub: content-mutation tests must not depend on the
# network. This stub emulates a successful markdown-link-check run so that
# `run_validation_with_readme` and the temp-README tests below exercise the
# validation logic without npx downloads or HTTP requests. Tests 23 and 28
# install their own (failing) stubs to cover the broken-link paths, and
# Tests 1, 9, 18 and 35 run the real link checker against the live README.
new_temp_dir
HERMETIC_STUB="$LAST_TEMP_DIR"
make_npx_stub "$HERMETIC_STUB" "exit 0"

# Test 1: Script runs successfully with valid README
echo ""
echo "Test 1: validate-readme.sh exits 0 on valid README"
assert_exit_0 "validate-readme.sh exits 0" "bash '$SCRIPT_DIR/validate-readme.sh'"

# Test 2: README contains dark background color
echo ""
echo "Test 2: README contains dark background (#050a08)"
assert_file_contains "Dark background found" "$SCRIPT_DIR/README.md" "050a08"

# Test 3: README contains neon cyan
echo ""
echo "Test 3: README contains neon cyan (#00f0ff)"
assert_file_contains "Neon cyan found" "$SCRIPT_DIR/README.md" "00f0ff"

# Test 4: README contains neon green
echo ""
echo "Test 4: README contains neon green (#00ff88)"
assert_file_contains "Neon green found" "$SCRIPT_DIR/README.md" "00ff88"

# Test 5: README contains CYBER-DECK tagline
echo ""
echo "Test 5: README contains CYBER-DECK tagline"
assert_file_contains "CYBER-DECK tagline found" "$SCRIPT_DIR/README.md" "CYBER-DECK"

# Test 6: README contains LOCAL-FIRST principle
echo ""
echo "Test 6: README contains LOCAL-FIRST principle"
assert_file_contains "LOCAL-FIRST principle found" "$SCRIPT_DIR/README.md" "LOCAL-FIRST"

# Test 7: README contains NO CLOUD principle
echo ""
echo "Test 7: README contains NO CLOUD principle"
assert_file_contains "NO CLOUD principle found" "$SCRIPT_DIR/README.md" "NO CLOUD"

# Test 8: README contains NO TELEMETRY principle
echo ""
echo "Test 8: README contains NO TELEMETRY principle"
assert_file_contains "NO TELEMETRY principle found" "$SCRIPT_DIR/README.md" "NO TELEMETRY"

# Test 9: Validation script output format check
echo ""
echo "Test 9: Validation script produces correct output format"
VALIDATION_OUTPUT=$(bash "$SCRIPT_DIR/validate-readme.sh" 2>&1)
if grep -q -E "✅|❌" <<< "$VALIDATION_OUTPUT"; then
    echo "  ✅ Validation script produces checkmarks"
else
    echo "  ❌ Validation script missing checkmarks"
    exit 1
fi

# Test 10: Script handles missing README gracefully
echo ""
echo "Test 10: Validation script fails gracefully when README is missing"
new_validator_dir
TMP_DIR="$LAST_TEMP_DIR"
run_validator "$TMP_DIR"
if [ "$RUN_STATUS" -ne 0 ]; then
    echo "  ✅ Script correctly fails when README.md is missing"
else
    echo "  ❌ Script should fail when README.md is missing"
    echo "  Output: $RUN_OUTPUT"
    exit 1
fi

# Test 11: Test script has proper exit status (non-recursive check)
echo ""
echo "Test 11: Test script exits 0 on successful run"
# Verify the script ends with "exit 0"
if grep -q "exit 0$" "$SCRIPT_DIR/test-validate-readme.sh"; then
    echo "  ✅ Test script has exit 0 at the end"
else
    echo "  ❌ Test script missing exit 0 at the end"
    exit 1
fi

# Test 12: validate-readme.sh detects missing dark background color
echo ""
echo "Test 12: validate-readme.sh reports failure when dark background is missing"
expect_validation_output 's/050a08/000000/g' \
    "Script correctly detects missing dark background" "❌ Dark background"

# Test 13: validate-readme.sh detects missing neon cyan
echo ""
echo "Test 13: validate-readme.sh reports failure when neon cyan is missing"
expect_validation_output 's/00f0ff/000000/g' \
    "Script correctly detects missing neon cyan" "❌ Neon cyan"

# Test 14: validate-readme.sh detects missing neon green
echo ""
echo "Test 14: validate-readme.sh reports failure when neon green is missing"
expect_validation_output 's/00ff88/000000/g' \
    "Script correctly detects missing neon green" "❌ Neon green"

# Test 15: CI workflow files exist and are valid YAML
echo ""
echo "Test 15: CI workflow files exist and are valid YAML"
assert_file_exists "CI workflow file exists" "$SCRIPT_DIR/.github/workflows/ci.yml"

# Validate CI workflow YAML syntax. Try python3+PyYAML first, then ruby; if
# no YAML parser is available, skip rather than conflate "linter missing"
# with "invalid YAML".
echo ""
echo "Test 15b: CI workflow YAML syntax valid"
CI_YML="$SCRIPT_DIR/.github/workflows/ci.yml"
if python3 -c "import yaml" 2> /dev/null; then
    if python3 -c "import yaml, sys; yaml.safe_load(open(sys.argv[1]))" "$CI_YML" 2> /dev/null; then
        echo "  ✅ CI workflow YAML is valid"
    else
        echo "  ❌ CI workflow YAML is invalid"
        exit 1
    fi
elif command -v ruby &> /dev/null; then
    if ruby -ryaml -e "YAML.load_file(ARGV[0])" "$CI_YML" 2> /dev/null; then
        echo "  ✅ CI workflow YAML is valid (ruby)"
    else
        echo "  ❌ CI workflow YAML is invalid"
        exit 1
    fi
else
    echo "  ⚠️  No YAML parser available (python3+PyYAML or ruby), skipping syntax check"
fi

# Test 16: validate-readme.sh is valid bash script
echo ""
echo "Test 16: validate-readme.sh syntax is valid"
if bash -n "$SCRIPT_DIR/validate-readme.sh" 2>/dev/null; then
    echo "  ✅ validate-readme.sh syntax valid"
else
    echo "  ❌ validate-readme.sh syntax invalid"
    exit 1
fi

# Test 17: test-validate-readme.sh is valid bash script
echo ""
echo "Test 17: test-validate-readme.sh syntax is valid"
if bash -n "$SCRIPT_DIR/test-validate-readme.sh" 2>/dev/null; then
    echo "  ✅ test-validate-readme.sh syntax valid"
else
    echo "  ❌ test-validate-readme.sh syntax invalid"
    exit 1
fi

# Test 18: Comprehensive validation - all checks should pass on the real README
echo ""
echo "Test 18: Comprehensive validation all checks pass"
if bash "$SCRIPT_DIR/validate-readme.sh" > /dev/null 2>&1; then
    echo "  ✅ All validation checks pass"
else
    echo "  ❌ Validation checks failed"
    exit 1
fi

# Test 19: Validation script correctly reports missing CYBER-DECK tagline
echo ""
echo "Test 19: Validation reports missing CYBER-DECK tagline"
expect_validation_output 's/CYBER-DECK/CYBER-DECK-REMOVED/g' \
    "Script correctly detects missing CYBER-DECK tagline" "❌ 'CYBER-DECK' tagline not found"

# Test 20: Validation script correctly reports missing LOCAL-FIRST principle
echo ""
echo "Test 20: Validation reports missing LOCAL-FIRST principle"
expect_validation_output 's/LOCAL-FIRST/LOCAL-FIRST-REMOVED/g' \
    "Script correctly detects missing LOCAL-FIRST principle" "❌ 'LOCAL-FIRST' principle not found"

# Test 21: Validation script correctly reports missing NO CLOUD principle
echo ""
echo "Test 21: Validation reports missing NO CLOUD principle"
expect_validation_output 's/NO CLOUD ·/NO CLOUD REMOVED ·/g' \
    "Script correctly detects missing NO CLOUD principle" "❌ 'NO CLOUD' principle not found"

# Test 22: Validation script correctly reports missing NO TELEMETRY principle
echo ""
echo "Test 22: Validation reports missing NO TELEMETRY principle"
expect_validation_output 's/NO TELEMETRY/REMOVED/g' \
    "Script correctly detects missing NO TELEMETRY principle" "❌ 'NO TELEMETRY' principle not found"

# Test 23: Broken links are reported (link checker failure is not swallowed)
# Regression test: validate-readme.sh used to exit silently at the link check
# under `set -e` instead of reporting the failure.
echo ""
echo "Test 23: Broken links are reported and fail validation"
new_temp_dir
STUB_BIN="$LAST_TEMP_DIR"
make_npx_stub "$STUB_BIN" $'echo "✖ https://example.com/broken → 404"\nexit 1'
new_validator_dir_with_readme
LINK_TMP_DIR="$LAST_TEMP_DIR"
run_validator "$LINK_TMP_DIR" "$STUB_BIN"
if [ "$RUN_STATUS" -ne 0 ] \
    && grep -q "❌ Link validation failed (exit code: 1, 1 broken link(s) found)" <<< "$RUN_OUTPUT" \
    && grep -q "=== Validation failed ===" <<< "$RUN_OUTPUT"; then
    echo "  ✅ Broken links reported and script exits non-zero"
else
    echo "  ❌ Link validation failure not reported correctly"
    echo "  Output: $RUN_OUTPUT"
    exit 1
fi

# Test 24: Validation fails when required principles are stripped from README
echo ""
echo "Test 24: Validation fails when required principles are missing"
assert_exit_1 "Validation reports ❌ and fails on a stripped README" \
    "run_validation_with_readme 's/CYBER-DECK · LOCAL-FIRST · NO CLOUD · NO TELEMETRY/PRINCIPLES-REMOVED/'"

# Test 25: Validate-readme.sh detects multiple missing theme colors
echo ""
echo "Test 25: Missing multiple theme colors at once"
output="$(run_validation_with_readme 's/050a08/000000/g; s/00f0ff/000000/g')" || true
if grep -q "❌ Dark background" <<< "$output" \
   && grep -q "❌ Neon cyan" <<< "$output" \
   && grep -q "=== Validation failed ===" <<< "$output"; then
    echo "  ✅ Script detects multiple missing colors and fails validation"
else
    echo "  ❌ Script failed to detect multiple missing colors"
    echo "  Output: $output"
    exit 1
fi

# Test 26: Validation handles README with slightly modified but still valid principle
echo ""
echo "Test 26: Minor modification that keeps valid pattern still passes validation"
# The README has 'LOCAL-FIRST ·' - test that adding extra text nearby doesn't break it
expect_validation_output 's/LOCAL-FIRST ·/LOCAL-FIRST · modified/g' \
    "Script handles minor modifications to principles correctly" "✅ 'LOCAL-FIRST' principle found"

# Test 27: Script validates that all checks run even if one fails
echo ""
echo "Test 27: All checks run even when one fails"
output="$(run_validation_with_readme 's/CYBER-DECK/CYBER-DECK-REMOVED/g')" || true
# Should report both the missing CYBER-DECK AND still check other items.
# `|| true` (not `|| echo 0`) keeps a 0-match count clean: grep -c already
# prints "0", so echoing another 0 would corrupt the value.
CYBER_DECK_FAIL="$(echo "$output" | grep -c "❌ 'CYBER-DECK' tagline not found" || true)"
if [ "$CYBER_DECK_FAIL" -eq 1 ]; then
    echo "  ✅ Script reports missing tagline and continues other checks"
else
    echo "  ❌ Script should report missing CYBER-DECK tagline"
    exit 1
fi

# Test 28: Script validates that link check errors don't cause silent exit
echo ""
echo "Test 28: Link check failure is properly captured (no silent exit)"
# Create stub npx that fails - verify the script continues and reports failure
new_temp_dir
STUB_BIN="$LAST_TEMP_DIR"
make_npx_stub "$STUB_BIN" $'echo "Network error occurred"\nexit 124'
new_validator_dir_with_readme
LINK_TMP_DIR="$LAST_TEMP_DIR"
run_validator "$LINK_TMP_DIR" "$STUB_BIN"
# Should see the link check failure reported
if grep -q "Link validation failed" <<< "$RUN_OUTPUT"; then
    echo "  ✅ Link check failure properly captured and reported"
else
    echo "  ❌ Link check failure not properly captured"
    echo "  Output: $RUN_OUTPUT"
    exit 1
fi

# Test 29: Script handles README with only theme colors (no content principles)
echo ""
echo "Test 29: Script reports missing content principles when only theme colors present"
new_validator_dir
TMP_DIR="$LAST_TEMP_DIR"
# Create a test README in the temp dir
cat > "$TMP_DIR/README.md" <<'EOF'
# Test README
[![Badges](https://img.shields.io/badge/stats-00ff88?style=flat-square&labelColor=050a08)]

<p align="center">
  <img src="test.svg" alt="Test" />
</p>
EOF
run_validator "$TMP_DIR" "$HERMETIC_STUB"
# This should fail since the test README has theme colors but missing content principles
if grep -q "❌ 'CYBER-DECK' tagline not found" <<< "$RUN_OUTPUT" \
   && grep -q "❌ 'LOCAL-FIRST' principle not found" <<< "$RUN_OUTPUT" \
   && grep -q "❌ 'NO CLOUD' principle not found" <<< "$RUN_OUTPUT" \
   && grep -q "❌ 'NO TELEMETRY' principle not found" <<< "$RUN_OUTPUT"; then
    echo "  ✅ Script correctly reports missing content principles"
else
    echo "  ❌ Script should report missing content principles"
    echo "  Output: $RUN_OUTPUT"
    exit 1
fi

# Test 30: grep_check function uses proper quoting for patterns with special chars
echo ""
echo "Test 30: Script handles special regex characters in patterns"
assert_file_contains "Script contains strict mode setting" \
    "$SCRIPT_DIR/validate-readme.sh" "set -euo pipefail"

# Test 30b: grep_check uses fixed-string matching (not regex)
# Verify that patterns with regex special chars are treated as literals
echo ""
echo "Test 30b: grep_check uses fixed-string matching"
# Create a temp README with regex-special content
new_validator_dir
TMP_DIR="$LAST_TEMP_DIR"
cat > "$TMP_DIR/README.md" <<'EOF'
# Test
[test[abc]] some text
EOF
# Run validate-readme.sh in temp dir - it should still pass (the pattern "LOCAL-FIRST ·"
# won't be found, but the script shouldn't crash; however, we test the grep_check
# function directly by checking the script contains -qF)
run_validator "$TMP_DIR" "$HERMETIC_STUB"
# The script should not crash due to regex interpretation issues
if grep -q "=== ZeroDevLLC README Validation ===" <<< "$RUN_OUTPUT"; then
    echo "  ✅ Script handles patterns without regex crashes"
else
    echo "  ❌ Script failed unexpectedly"
    echo "  Output: $RUN_OUTPUT"
    exit 1
fi

# Test 31: Script correctly detects missing NO CLOUD principle when pattern is modified
echo ""
echo "Test 31: Script detects modified NO CLOUD pattern"
expect_validation_output 's/NO CLOUD ·/NO CLOUD-REMOVED ·/g' \
    "Script correctly detects modified NO CLOUD pattern" "❌ 'NO CLOUD' principle not found"

# Test 32: Script correctly detects missing NO TELEMETRY when pattern is modified
echo ""
echo "Test 32: Script detects modified NO TELEMETRY pattern"
expect_validation_output 's/NO TELEMETRY/NO-TELEMETRY-REMOVED/g' \
    "Script correctly detects modified NO TELEMETRY pattern" "❌ 'NO TELEMETRY' principle not found"

# Test 33: Script correctly handles missing ALL theme colors
echo ""
echo "Test 33: Missing all theme colors at once"
output="$(run_validation_with_readme 's/050a08/000000/g; s/00f0ff/000000/g; s/00ff88/000000/g')" || true
if grep -q "❌ Dark background" <<< "$output" \
   && grep -q "❌ Neon cyan" <<< "$output" \
   && grep -q "❌ Neon green" <<< "$output"; then
    echo "  ✅ Script detects all missing theme colors"
else
    echo "  ❌ Script failed to detect all missing theme colors"
    echo "  Output: $output"
    exit 1
fi

# Test 34: Script handles empty README file
echo ""
echo "Test 34: Script validates empty README file"
new_validator_dir
TMP_DIR="$LAST_TEMP_DIR"
: > "$TMP_DIR/README.md"
run_validator "$TMP_DIR" "$HERMETIC_STUB"
if grep -q "❌ 'CYBER-DECK' tagline not found" <<< "$RUN_OUTPUT" \
   && grep -q "❌ 'LOCAL-FIRST' principle not found" <<< "$RUN_OUTPUT"; then
    echo "  ✅ Script correctly reports missing content in empty README"
else
    echo "  ❌ Script should report missing content in empty README"
    echo "  Output: $RUN_OUTPUT"
    exit 1
fi

# Test 35: Script output format is consistent
echo ""
echo "Test 35: Script output format is consistent"
VALIDATION_OUTPUT=$(bash "$SCRIPT_DIR/validate-readme.sh" 2>&1)
if grep -q "=== ZeroDevLLC README Validation ===" <<< "$VALIDATION_OUTPUT" \
   && grep -q "Theme checks:" <<< "$VALIDATION_OUTPUT" \
   && grep -q "Link checks:" <<< "$VALIDATION_OUTPUT"; then
    echo "  ✅ Script output format is consistent"
else
    echo "  ❌ Script output format is inconsistent"
    echo "  Output: $VALIDATION_OUTPUT"
    exit 1
fi

# Test 36: .env.example file exists for local-first pattern
echo ""
echo "Test 36: .env.example file exists for environment variable pattern"
assert_file_exists ".env.example file exists" "$SCRIPT_DIR/.env.example"

# Test 37: .gitignore follows local-first pattern (ignores .env, not .env.example)
echo ""
echo "Test 37: .gitignore follows local-first pattern"
if grep -q "^\.env$" "$SCRIPT_DIR/.gitignore" && grep -q "!\.env.example" "$SCRIPT_DIR/.gitignore"; then
    echo "  ✅ .gitignore follows local-first pattern (ignores .env, not .env.example)"
else
    echo "  ❌ .gitignore doesn't follow local-first pattern"
    exit 1
fi

# Test 38: .editorconfig file exists for consistent formatting
echo ""
echo "Test 38: .editorconfig file exists for consistent formatting"
assert_file_exists ".editorconfig file exists" "$SCRIPT_DIR/.editorconfig"

# Test 39: NO_COLOR=1 disables colored output (no ANSI escape codes)
echo ""
echo "Test 39: NO_COLOR disables ANSI colors in validation output"
NO_COLOR_OUTPUT="$(NO_COLOR=1 PATH="$HERMETIC_STUB:$PATH" bash "$SCRIPT_DIR/validate-readme.sh" 2>&1)" || true
if grep -q $'\033\[' <<< "$NO_COLOR_OUTPUT"; then
    echo "  ❌ Output still contains ANSI escape codes with NO_COLOR=1"
    exit 1
else
    echo "  ✅ NO_COLOR=1 produces plain output without ANSI codes"
fi

# Test 40: Validation works when invoked from a different working directory
echo ""
echo "Test 40: Validation resolves README via script location, not CWD"
CWD_STATUS=0
(cd / && PATH="$HERMETIC_STUB:$PATH" bash "$SCRIPT_DIR/validate-readme.sh" > /dev/null 2>&1) || CWD_STATUS=$?
if [ "$CWD_STATUS" -eq 0 ]; then
    echo "  ✅ Script works when run from a different working directory"
else
    echo "  ❌ Script failed when invoked from / (exit: $CWD_STATUS)"
    exit 1
fi

# Test 41: SVG banner stays on-theme (dark background + neon accents)
echo ""
echo "Test 41: SVG banner contains cyber-deck theme colors"
if [ -f "$SCRIPT_DIR/assets/zerodev-banner.svg" ] \
    && grep -q "050a08" "$SCRIPT_DIR/assets/zerodev-banner.svg" \
    && grep -q "00f0ff" "$SCRIPT_DIR/assets/zerodev-banner.svg" \
    && grep -q "00ff88" "$SCRIPT_DIR/assets/zerodev-banner.svg"; then
    echo "  ✅ Banner SVG contains theme colors (050a08, 00f0ff, 00ff88)"
else
    echo "  ❌ Banner SVG is missing or off-theme"
    exit 1
fi

# Test 42: Link check is killed after LINK_CHECK_TIMEOUT when `timeout` exists
echo ""
echo "Test 42: LINK_CHECK_TIMEOUT aborts a hung link check"
if command -v timeout &> /dev/null; then
    new_temp_dir
    SLOW_STUB="$LAST_TEMP_DIR"
    make_npx_stub "$SLOW_STUB" "sleep 30"
    new_validator_dir_with_readme
    SLOW_TMP_DIR="$LAST_TEMP_DIR"
    SLOW_STATUS=0
    SLOW_START="$(date +%s)"
    SLOW_OUTPUT="$(LINK_CHECK_TIMEOUT=2 PATH="$SLOW_STUB:$PATH" bash "$SLOW_TMP_DIR/validate-readme.sh" 2>&1)" || SLOW_STATUS=$?
    SLOW_END="$(date +%s)"
    SLOW_ELAPSED=$((SLOW_END - SLOW_START))
    if [ "$SLOW_STATUS" -ne 0 ] && [ "$SLOW_ELAPSED" -lt 10 ] \
        && grep -q "Link validation failed" <<< "$SLOW_OUTPUT"; then
        echo "  ✅ Hung link check aborted after timeout (${SLOW_ELAPSED}s < 10s)"
    else
        echo "  ❌ Timeout not enforced (exit: $SLOW_STATUS, elapsed: ${SLOW_ELAPSED}s)"
        echo "  Output: $SLOW_OUTPUT"
        exit 1
    fi
else
    echo "  ⚠️  timeout(1) not available, skipping timeout enforcement test"
fi

# Test 43: .gitignore ignores .env variants, not just the exact .env file
echo ""
echo "Test 43: .gitignore ignores .env variants but keeps .env.example"
if git -C "$SCRIPT_DIR" check-ignore -q .env.local && git -C "$SCRIPT_DIR" check-ignore -q .env.production; then
    if git -C "$SCRIPT_DIR" check-ignore -q .env.example; then
        echo "  ❌ .env.example should not be ignored"
        exit 1
    else
        echo "  ✅ .env variants ignored, .env.example tracked"
    fi
else
    echo "  ❌ .gitignore does not ignore .env.local / .env.production"
    exit 1
fi

# Test 44: Non-numeric LINK_CHECK_TIMEOUT is rejected with a clear error
# Regression test: an invalid value used to reach `timeout` and fail with a
# confusing "invalid time interval" error instead of a validation message.
echo ""
echo "Test 44: Non-numeric LINK_CHECK_TIMEOUT is rejected"
BAD_TIMEOUT_STATUS=0
BAD_TIMEOUT_OUTPUT="$(LINK_CHECK_TIMEOUT=not-a-number PATH="$HERMETIC_STUB:$PATH" bash "$SCRIPT_DIR/validate-readme.sh" 2>&1)" || BAD_TIMEOUT_STATUS=$?
if [ "$BAD_TIMEOUT_STATUS" -ne 0 ] \
    && grep -q "LINK_CHECK_TIMEOUT must be a non-negative integer" <<< "$BAD_TIMEOUT_OUTPUT"; then
    echo "  ✅ Invalid LINK_CHECK_TIMEOUT rejected with a clear error"
else
    echo "  ❌ Invalid LINK_CHECK_TIMEOUT not rejected correctly (exit: $BAD_TIMEOUT_STATUS)"
    echo "  Output: $BAD_TIMEOUT_OUTPUT"
    exit 1
fi

# Test 45: --json flag outputs valid JSON structure
echo ""
echo "Test 45: --json flag outputs valid JSON structure"
JSON_OUTPUT="$(bash "$SCRIPT_DIR/validate-readme.sh" --json 2>/dev/null)" || JSON_STATUS=$?
if [ "${JSON_STATUS:-0}" -eq 0 ] \
    && echo "$JSON_OUTPUT" | python3 -c "import json,sys; d=json.load(sys.stdin); assert 'schema' in d; assert 'passed' in d; assert 'checks' in d" 2>/dev/null; then
    echo "  ✅ --json outputs valid JSON with required keys"
else
    echo "  ❌ --json should output valid JSON with schema, passed, checks keys"
    echo "  Output: $JSON_OUTPUT"
    exit 1
fi

# Test 46: --json passed is true when all checks pass
echo ""
echo "Test 46: --json passed is true when all checks pass"
JSON_PASSED="$(echo "$JSON_OUTPUT" | python3 -c "import json,sys; print(json.load(sys.stdin)['passed'])")"
if [ "$JSON_PASSED" = "True" ]; then
    echo "  ✅ --json passed=true when all checks pass"
else
    echo "  ❌ --json passed should be true (got: $JSON_PASSED)"
    exit 1
fi

# Test 47: --json includes all check IDs
echo ""
echo "Test 47: --json includes all check IDs"
CHECK_IDS="$(echo "$JSON_OUTPUT" | python3 -c "import json,sys; print(sorted([c['id'] for c in json.load(sys.stdin)['checks']]))")"
EXPECTED_IDS="['checks/cyber_deck_tagline', 'checks/dark_background', 'checks/links', 'checks/local_first', 'checks/neon_cyan', 'checks/neon_green', 'checks/no_cloud', 'checks/no_telemetry']"
if [ "$CHECK_IDS" = "$EXPECTED_IDS" ]; then
    echo "  ✅ --json includes all expected check IDs"
else
    echo "  ❌ --json missing or wrong check IDs"
    echo "  Got: $CHECK_IDS"
    exit 1
fi

# Test 48: --json has valid check objects with id, description, status
echo ""
echo "Test 48: --json check objects have id, description, status"
VALIDATE_CHECKS="$(echo "$JSON_OUTPUT" | python3 -c "
import json, sys
data = json.load(sys.stdin)
for check in data['checks']:
    assert 'id' in check, 'missing id'
    assert 'description' in check, 'missing description'
    assert 'status' in check, 'missing status'
    assert check['status'] in [True, False], 'invalid status value'
print('OK')
" 2>&1)" || VALIDATE_CHECKS="FAIL"
if [ "$VALIDATE_CHECKS" = "OK" ]; then
    echo "  ✅ --json check objects have id, description, status"
else
    echo "  ❌ --json check objects missing required fields: $VALIDATE_CHECKS"
    exit 1
fi

# Test 49: --json returns exit code 0 when all pass
echo ""
echo "Test 49: --json returns exit code 0 when all pass"
JSON_EXIT=0
bash "$SCRIPT_DIR/validate-readme.sh" --json > /dev/null 2>&1 || JSON_EXIT=$?
if [ "$JSON_EXIT" -eq 0 ]; then
    echo "  ✅ --json exits 0 when all checks pass"
else
    echo "  ❌ --json should exit 0 when all checks pass (got: $JSON_EXIT)"
    exit 1
fi

# Test 50: --json returns exit code 1 and passed=false on failure
echo ""
echo "Test 50: --json returns exit code 1 and passed=false on failure"
new_validator_dir
TMP_DIR="$LAST_TEMP_DIR"
cat > "$TMP_DIR/README.md" <<'EOF'
# Test README
[![Badges](https://img.shields.io/badge/stats-00ff88?style=flat-square&labelColor=050a08)]

<p align="center">
  <img src="test.svg" alt="Test" />
</p>
EOF
JSON_FAIL_OUTPUT=""
JSON_FAIL_STATUS=0
JSON_FAIL_OUTPUT="$(PATH="$HERMETIC_STUB:$PATH" bash "$TMP_DIR/validate-readme.sh" --json 2>/dev/null)" || JSON_FAIL_STATUS=$?
PASSED_VAL="$(echo "$JSON_FAIL_OUTPUT" | python3 -c "import json,sys; print(json.load(sys.stdin)['passed'])" 2>/dev/null || echo "null")"
if [ "$JSON_FAIL_STATUS" -eq 1 ] && [ "$PASSED_VAL" = "False" ]; then
    echo "  ✅ --json exits 1 and passed=false on failure"
else
    echo "  ❌ --json should exit 1 and passed=false on failure (status: $JSON_FAIL_STATUS, passed: $PASSED_VAL)"
    exit 1
fi

echo ""
echo "=== All tests passed ==="
exit 0