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

# Parse CLI arguments (before set -euo pipefail so --help works even with bad exit)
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

# Show help and exit early
if [ "$HELP_MODE" -eq 1 ]; then
    echo "ZeroDevLLC README Validation Script"
    echo ""
    echo "Usage: ./validate-readme.sh [--help] [--timeout SECONDS]"
    echo ""
    echo "Options:"
    echo "  --help       Show this help message and exit"
    echo "  --timeout    Override the LINK_CHECK_TIMEOUT (default: 180)"
    echo ""
    echo "This script checks:"
    echo "  1. README.md file presence"
    echo "  2. Cyber-deck theme colors (dark background, neon cyan, neon green)"
    echo "  3. Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)"
    echo "  4. Markdown link integrity using markdown-link-check"
    exit 0
fi

# Track overall success (initialized here so check() can set ALL_PASS=false early)
ALL_PASS=true

# Exit on error, undefined variable, or pipe failure
set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly README_PATH="${SCRIPT_DIR}/README.md"

# Override timeout if requested
if [ -n "$TIMEOUT_OVERRIDE" ]; then
    if ! [[ "$TIMEOUT_OVERRIDE" =~ ^[0-9]+$ ]]; then
        echo "❌ --timeout must be a non-negative integer (got: $TIMEOUT_OVERRIDE)" >&2
        exit 1
    fi
    LINK_CHECK_TIMEOUT="$TIMEOUT_OVERRIDE"
fi

# Max seconds for the link check before it is killed (guards against a hung
# network or npx install stalling CI). Override with LINK_CHECK_TIMEOUT.
LINK_CHECK_TIMEOUT="${LINK_CHECK_TIMEOUT:-180}"
if ! [[ "$LINK_CHECK_TIMEOUT" =~ ^[0-9]+$ ]]; then
    echo "❌ LINK_CHECK_TIMEOUT must be a non-negative integer (got: $LINK_CHECK_TIMEOUT)" >&2
    exit 1
fi

# Colors for terminal output (fallback if not supported or NO_COLOR is set)
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
    readonly GREEN=$'\033[32m'
    readonly RED=$'\033[31m'
    readonly RESET=$'\033[0m'
else
    readonly GREEN=''
    readonly RED=''
    readonly RESET=''
fi

# Helper: print a colored check result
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

# Helper: section header
section() {
    local title="$1"
    echo ""
    echo "=== $title ==="
}

echo "=== ZeroDevLLC README Validation ==="

# Check file exists
if [ ! -f "$README_PATH" ]; then
    echo "❌ README.md not found at $README_PATH"
    exit 1
fi
echo -e "${GREEN}✅${RESET} README.md present"

# Helper: run one grep check against the README and report it
grep_check() {
    local message="$1"
    local pattern="$2"
    # Use -F for fixed-string matching (avoids regex metacharacter gotchas)
    # -- ensures pattern is not treated as an option
    if grep -qF -- "$pattern" "$README_PATH"; then
        check 0 "$message found"
    else
        check 1 "$message not found"
    fi
}

# Check cyber-deck theme compliance
section "Theme checks:"

# Theme color patterns and display descriptions (fixed-string greps)
THEME_COLORS=(
    "050a08" "Dark background (#050a08)"
    "00f0ff" "Neon cyan (#00f0ff)"
    "00ff88" "Neon green (#00ff88)"
)

# Principle patterns and display descriptions
PRINCIPLES=(
    "CYBER-DECK ·" "'CYBER-DECK' tagline"
    "LOCAL-FIRST ·" "'LOCAL-FIRST' principle"
    "NO CLOUD ·" "'NO CLOUD' principle"
    "NO TELEMETRY" "'NO TELEMETRY' principle"
)

# Check theme colors using fixed-string grep
for ((i=0; i<${#THEME_COLORS[@]}; i+=2)); do
    pattern="${THEME_COLORS[$i]}"
    description="${THEME_COLORS[$i+1]}"
    grep_check "$description" "$pattern"
done

# Check required principles using fixed-string grep
for ((i=0; i<${#PRINCIPLES[@]}; i+=2)); do
    pattern="${PRINCIPLES[$i]}"
    description="${PRINCIPLES[$i+1]}"
    grep_check "$description" "$pattern"
done

# Check for broken links
section "Link checks:"

# Validate markdown links using markdown-link-check via npx
validate_links() {
    if ! command -v npx &> /dev/null; then
        echo "  ⚠️  npx not found, skipping link validation"
        return 0
    fi

    # markdown-link-check exits non-zero when links are broken; capture the
    # output and exit status without letting `set -e` abort the script first.
    # Wrap in `timeout` when available so a hung network or npx install cannot
    # stall CI indefinitely (macOS lacks `timeout` unless coreutils is
    # installed, hence the guard).
    local link_output link_exit_code broken_links
    local timeout_cmd=""
    if command -v timeout &> /dev/null; then
        # -k: if the command ignores SIGTERM at the deadline, SIGKILL it after
        # a 5s grace period instead of hanging forever.
        timeout_cmd="timeout -k 5 $LINK_CHECK_TIMEOUT"
    fi
    # shellcheck disable=SC2086  # intentional: empty $timeout_cmd expands to no words
    if link_output="$($timeout_cmd npx markdown-link-check@3.15.0 "$README_PATH" 2>&1)"; then
        link_exit_code=0
    else
        link_exit_code=$?
    fi

    # Count broken links by matching ✖ followed by a URL (handles both
    # real markdown-link-check format [✖] URL and stub format ✖ URL)
    # || true prevents set -e from killing the script when grep -c finds 0 matches
    broken_links="$(printf '%s\n' "$link_output" | grep -cE '✖.*https?://' || true)"

    # If exit code is non-zero there are broken links; if exit code is 0
    # but grep found ✖ markers, BROKEN_LINKS will still reflect the count correctly
    if [ "$link_exit_code" -ne 0 ] || [ "$broken_links" -gt 0 ]; then
        # Show the broken links for debugging (useful when running manually)
        if [ "$broken_links" -gt 0 ]; then
            local broken_list
            broken_list="$(printf '%s\n' "$link_output" | grep -E '✖.*https?://' || true)"
            if [ -n "$broken_list" ]; then
                echo "  Broken links found:"
                printf '%s\n' "$broken_list" | while IFS= read -r line; do
                    echo "    $line"
                done
            fi
        fi
        check 1 "Link validation failed (exit code: $link_exit_code, $broken_links broken link(s) found)"
    else
        check 0 "All links are valid"
    fi
}

# Run link validation (errors are captured and reported via check() function)
# Note: validate_links doesn't use 'return' for failures, it sets ALL_PASS=false
validate_links

echo ""

if [ "$ALL_PASS" = true ]; then
    section "All checks passed"
    exit 0
else
    section "Validation failed"
    exit 1
fi