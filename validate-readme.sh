#!/usr/bin/env bash
#
# ZeroDevLLC README Validation Script
# ====================================
# Validates README.md for cyber-deck theme compliance
#
# This script checks:
# 1. README.md file presence
# 2. Cyber-deck theme colors (dark background, neon cyan, neon green)
# 3. Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)
# 4. Markdown link integrity using markdown-link-check
#
# Usage: ./validate-readme.sh [--help] [--timeout SECONDS]
#   --help      Show this help message and exit
#   --timeout   Override the LINK_CHECK_TIMEOUT (default: 180)
# Exit codes: 0 = all checks passed, 1 = one or more checks failed
#
# ZeroDevLLC · cyber-deck · local-first · no cloud · no telemetry

# =============================================================================
# CLI arguments
# =============================================================================

# Parse --help/--timeout before `set -euo pipefail` so argument handling works
# without any other setup in place.
parse_args() {
    HELP_MODE=0
    TIMEOUT_OVERRIDE=""
    while [ $# -gt 0 ]; do
        case "$1" in
            --help|-h)
                HELP_MODE=1
                shift
                ;;
            --timeout)
                TIMEOUT_OVERRIDE="$2"
                shift 2
                ;;
            *)
                echo "❌ Unknown argument: $1" >&2
                exit 1
                ;;
        esac
    done
}

show_help() {
    cat <<'EOF'
ZeroDevLLC README Validation Script

Usage: ./validate-readme.sh [--help] [--timeout SECONDS]

Options:
  --help       Show this help message and exit
  --timeout    Override the LINK_CHECK_TIMEOUT (default: 180)

This script checks:
  1. README.md file presence
  2. Cyber-deck theme colors (dark background, neon cyan, neon green)
  3. Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)
  4. Markdown link integrity using markdown-link-check
EOF
}

parse_args "$@"

if [ "$HELP_MODE" -eq 1 ]; then
    show_help
    exit 0
fi

# Track overall success (check() flips this on the first failed check)
ALL_PASS=true

# Exit on error, undefined variable, or pipe failure
set -euo pipefail

# =============================================================================
# Configuration
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly README_PATH="${SCRIPT_DIR}/README.md"

# Max seconds for the link check before it is killed (guards against a hung
# network or npx install stalling CI). Override with LINK_CHECK_TIMEOUT or --timeout.
readonly DEFAULT_LINK_CHECK_TIMEOUT=180

# Theme color patterns and display descriptions, as PATTERN/DESCRIPTION pairs
# (checked with fixed-string grep).
THEME_COLORS=(
    "050a08" "Dark background (#050a08)"
    "00f0ff" "Neon cyan (#00f0ff)"
    "00ff88" "Neon green (#00ff88)"
)

# Principle patterns and display descriptions, as PATTERN/DESCRIPTION pairs
# (checked with fixed-string grep).
PRINCIPLES=(
    "CYBER-DECK ·" "'CYBER-DECK' tagline"
    "LOCAL-FIRST ·" "'LOCAL-FIRST' principle"
    "NO CLOUD ·" "'NO CLOUD' principle"
    "NO TELEMETRY" "'NO TELEMETRY' principle"
)

# A broken-link report line: ✖ followed by a URL. Matches both the real
# markdown-link-check format "[✖] URL" and the test-suite stub format "✖ URL".
readonly BROKEN_LINK_PATTERN='✖.*https?://'

# Exit with a clear error unless VALUE is a non-negative integer.
# LABEL names the setting in the message (e.g. "LINK_CHECK_TIMEOUT", "--timeout").
require_non_negative_int() {
    local value="$1"
    local label="$2"
    if ! [[ "$value" =~ ^[0-9]+$ ]]; then
        echo "❌ $label must be a non-negative integer (got: $value)" >&2
        exit 1
    fi
}

# Resolve the link-check timeout: --timeout overrides the LINK_CHECK_TIMEOUT
# env var, which falls back to DEFAULT_LINK_CHECK_TIMEOUT.
if [ -n "$TIMEOUT_OVERRIDE" ]; then
    require_non_negative_int "$TIMEOUT_OVERRIDE" "--timeout"
    LINK_CHECK_TIMEOUT="$TIMEOUT_OVERRIDE"
fi
LINK_CHECK_TIMEOUT="${LINK_CHECK_TIMEOUT:-$DEFAULT_LINK_CHECK_TIMEOUT}"
require_non_negative_int "$LINK_CHECK_TIMEOUT" "LINK_CHECK_TIMEOUT"

# =============================================================================
# Output helpers
# =============================================================================

# Terminal colors (plain when stdout is not a TTY or NO_COLOR is set)
setup_colors() {
    if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
        readonly GREEN=$'\033[32m'
        readonly RED=$'\033[31m'
        readonly RESET=$'\033[0m'
    else
        readonly GREEN=''
        readonly RED=''
        readonly RESET=''
    fi
}
setup_colors

# Print a colored check result; failed checks flip ALL_PASS
check() {
    local status="$1"
    local message="$2"
    if [ "$status" -eq 0 ]; then
        echo -e "  ${GREEN}✅${RESET} $message"
    else
        ALL_PASS=false
        echo -e "  ${RED}❌${RESET} $message"
    fi
}

# Print a section header
section() {
    echo ""
    echo "=== $1 ==="
}

# =============================================================================
# Content checks
# =============================================================================

# Check that PATTERN occurs in the README and report it. -F uses fixed-string
# matching (no regex metacharacter gotchas); -- guards leading dashes.
grep_check() {
    local message="$1"
    local pattern="$2"
    if grep -qF -- "$pattern" "$README_PATH"; then
        check 0 "$message found"
    else
        check 1 "$message not found"
    fi
}

# Run grep_check for each PATTERN/DESCRIPTION pair passed as arguments.
run_grep_checks() {
    while [ $# -gt 1 ]; do
        grep_check "$2" "$1"
        shift 2
    done
}

# =============================================================================
# Link checks
# =============================================================================

# Validate markdown links using markdown-link-check via npx. Broken links are
# counted and listed; failures are reported through check() (which sets
# ALL_PASS=false) rather than aborting, so every check still runs under
# `set -e`.
validate_links() {
    if ! command -v npx &> /dev/null; then
        echo "  ⚠️  npx not found, skipping link validation"
        return 0
    fi

    # Wrap in `timeout` when available so a hung network or npx install cannot
    # stall CI indefinitely (macOS lacks `timeout` unless coreutils is
    # installed). -k escalates to SIGKILL after a 5s grace period if the
    # command ignores SIGTERM at the deadline. Kept as a word-split string
    # (not an array) so an empty value expands to no words; expanding an empty
    # array would error under `set -u` on bash 3.2 (macOS).
    local timeout_cmd=""
    if command -v timeout &> /dev/null; then
        timeout_cmd="timeout -k 5 $LINK_CHECK_TIMEOUT"
    fi

    # markdown-link-check exits non-zero when links are broken; capture the
    # output and exit status without letting `set -e` abort the script first.
    local link_output link_exit_code
    # shellcheck disable=SC2086  # intentional: empty $timeout_cmd expands to no words
    if link_output="$($timeout_cmd npx markdown-link-check@3.15.0 "$README_PATH" 2>&1)"; then
        link_exit_code=0
    else
        link_exit_code=$?
    fi

    # Count broken links; `|| true` keeps a zero count from tripping `set -e`.
    local broken_links
    broken_links="$(printf '%s\n' "$link_output" | grep -cE "$BROKEN_LINK_PATTERN" || true)"

    # A non-zero exit means broken links (or a checker failure); a zero exit
    # with ✖ markers still counts as broken.
    if [ "$link_exit_code" -ne 0 ] || [ "$broken_links" -gt 0 ]; then
        if [ "$broken_links" -gt 0 ]; then
            local broken_list
            broken_list="$(printf '%s\n' "$link_output" | grep -E "$BROKEN_LINK_PATTERN" || true)"
            if [ -n "$broken_list" ]; then
                echo "  Broken links found:"
                printf '%s\n' "$broken_list" | sed 's/^/    /'
            fi
        fi
        check 1 "Link validation failed (exit code: $link_exit_code, $broken_links broken link(s) found)"
    else
        check 0 "All links are valid"
    fi
}

# =============================================================================
# Run
# =============================================================================

echo "=== ZeroDevLLC README Validation ==="

if [ ! -f "$README_PATH" ]; then
    echo "❌ README.md not found at $README_PATH"
    exit 1
fi
echo -e "${GREEN}✅${RESET} README.md present"

section "Theme checks:"
run_grep_checks "${THEME_COLORS[@]}"
run_grep_checks "${PRINCIPLES[@]}"

section "Link checks:"
validate_links

echo ""

if [ "$ALL_PASS" = true ]; then
    section "All checks passed"
    exit 0
else
    section "Validation failed"
    exit 1
fi