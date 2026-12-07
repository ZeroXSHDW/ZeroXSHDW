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
# Usage: ./validate-readme.sh [--help] [--json] [--timeout SECONDS]
#   --help      Show this help message and exit
#   --json      Output results as machine-readable JSON
#   --timeout   Override the LINK_CHECK_TIMEOUT (default: 180)
# Exit codes: 0 = all checks passed, 1 = one or more checks failed
#
# ZeroDevLLC · cyber-deck · local-first · no cloud · no telemetry

# =============================================================================
# CLI arguments
# =============================================================================

# Parse --help/--json/--timeout before `set -euo pipefail` so argument handling works
# without any other setup in place.
parse_args() {
    HELP_MODE=0
    JSON_MODE=0
    TIMEOUT_OVERRIDE=""
    while [ $# -gt 0 ]; do
        case "$1" in
            --help|-h)
                HELP_MODE=1
                shift
                ;;
            --json)
                JSON_MODE=1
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

Usage: ./validate-readme.sh [--help] [--json] [--timeout SECONDS]

Options:
  --help       Show this help message and exit
  --json       Output results as machine-readable JSON
  --timeout    Override the LINK_CHECK_TIMEOUT (default: 180)

This script checks:
  1. README.md file presence
  2. Cyber-deck theme colors (dark background, neon cyan, neon green)
  3. Required principles (CYBER-DECK, LOCAL-FIRST, NO CLOUD, NO TELEMETRY)
  4. Markdown link integrity using markdown-link-check

Exit codes: 0 = all checks passed, 1 = one or more checks failed
EOF
}

parse_args "$@"

if [ "$HELP_MODE" -eq 1 ]; then
    show_help
    exit 0
fi

# Track overall success (check() flips this on the first failed check)
ALL_PASS=true

# When in JSON mode, accumulate check results via a temp JSON file
# This avoids quote-escaping issues when passing strings to Python
JSON_CHECKS_FILE=""
PASSED_COUNT=0
FAILED_COUNT=0

# Cleanup JSON temp file on exit
cleanup_json() {
    if [ -n "$JSON_CHECKS_FILE" ] && [ -f "$JSON_CHECKS_FILE" ]; then
        rm -f "$JSON_CHECKS_FILE"
    fi
}
trap cleanup_json EXIT

# Prepare JSON storage for this run
init_json_storage() {
    if [ "$JSON_MODE" -eq 1 ]; then
        JSON_CHECKS_FILE=$(mktemp)
        echo '[]' > "$JSON_CHECKS_FILE"
    fi
}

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
# In JSON mode, append JSON record instead of printing status line.
check() {
    local status="$1"
    local message="$2"
    local check_id="$3"
    local extra_json="$4"
    if [ "$status" -eq 0 ]; then
        if [ "$JSON_MODE" -eq 1 ]; then
            python3 << PYEOF
import json
with open('$JSON_CHECKS_FILE', 'r+') as f:
    data = json.load(f)
    data.append({'id': '$check_id', 'description': '''$message''', 'status': True$extra_json})
    f.seek(0)
    json.dump(data, f)
PYEOF
            ((PASSED_COUNT++)) || true
        else
            echo -e "  ${GREEN}✅${RESET} $message"
        fi
    else
        ALL_PASS=false
        if [ "$JSON_MODE" -eq 1 ]; then
            python3 << PYEOF
import json
with open('$JSON_CHECKS_FILE', 'r+') as f:
    data = json.load(f)
    data.append({'id': '$check_id', 'description': '''$message''', 'status': False$extra_json})
    f.seek(0)
    json.dump(data, f)
PYEOF
            ((FAILED_COUNT++)) || true
        else
            echo -e "  ${RED}❌${RESET} $message"
        fi
    fi
}

# Print a section header (only in non-JSON mode)
section() {
    if [ "$JSON_MODE" -eq 1 ]; then
        return
    fi
    echo ""
    echo "=== $1 ==="
}

# =============================================================================
# Check implementations
# =============================================================================

# Check that PATTERN occurs in the README and report it. -F uses fixed-string
# matching (no regex metacharacter gotchas); -- guards leading dashes.
grep_check() {
    local message="$1"
    local pattern="$2"
    local check_id="$3"
    if grep -qF -- "$pattern" "$README_PATH"; then
        check 0 "$message found" "$check_id" ""
    else
        check 1 "$message not found" "$check_id" ""
    fi
}

# Run grep_check for each PATTERN/DESCRIPTION/ID triple passed as arguments.
run_grep_checks() {
    while [ $# -gt 2 ]; do
        grep_check "$2" "$3" "$1"
        shift 3
    done
}

# Validate markdown links using markdown-link-check via npx. Broken links are
# counted and listed; failures are reported through check() (which sets
# ALL_PASS=false) rather than aborting, so every check still runs under
# `set -e`.
validate_links() {
    local link_output link_exit_code broken_links
    local timeout_cmd=""

    if ! command -v npx &> /dev/null; then
        if [ "$JSON_MODE" -eq 1 ]; then
            python3 << PYEOF
import json
with open('$JSON_CHECKS_FILE', 'w') as f:
    data = json.load(f)
    data.append({'id': 'checks/links', 'description': 'npm check skipped - npx not found', 'status': True})
    json.dump(data, f)
PYEOF
            ((PASSED_COUNT++)) || true
        else
            echo "  ⚠️  npx not found, skipping link validation"
        fi
        return 0
    fi

    if command -v timeout &> /dev/null; then
        timeout_cmd="timeout -k 5 $LINK_CHECK_TIMEOUT"
    fi

    # Capture exit status without letting `set -e` abort the script first.
    if link_output="$($timeout_cmd npx markdown-link-check@3.15.0 "$README_PATH" 2>&1)"; then
        link_exit_code=0
    else
        link_exit_code=$?
    fi

    broken_links="$(printf '%s\n' "$link_output" | grep -cE "$BROKEN_LINK_PATTERN" || true)"

    if [ "$link_exit_code" -ne 0 ] || [ "$broken_links" -gt 0 ]; then
        if [ "$broken_links" -gt 0 ]; then
            local broken_list
            broken_list="$(printf '%s\n' "$link_output" | grep -E "$BROKEN_LINK_PATTERN" || true)"
            if [ "$JSON_MODE" -eq 0 ]; then
                echo "  Broken links found:"
                printf '%s\n' "$broken_list" | sed 's/^/    /'
            fi
        fi
        # Build JSON for broken links
        local link_json=""
        if [ "$broken_links" -gt 0 ]; then
            link_json=", \"broken_links\": $((broken_links)), \"broken_urls\": ["
            local first=1
            while IFS= read -r line; do
                url="$(echo "$line" | sed -E 's/.*([a-z]+:[^ ]+>).*/\1/')"
                if [ -n "$url" ]; then
                    if [ $first -eq 1 ]; then
                        link_json="${link_json}\"$url\""
                        first=0
                    else
                        link_json="${link_json}, \"$url\""
                    fi
                fi
            done <<< "$broken_list"
            link_json="${link_json}]"
        fi
        check 1 "Link validation failed (exit code: $link_exit_code, $broken_links broken link(s) found)" "checks/links" "$link_json"
    else
        check 0 "All links are valid" "checks/links" ""
    fi
}

# =============================================================================
# JSON output helper
# =============================================================================

output_json() {
    python3 <<EOF
import json
with open('$JSON_CHECKS_FILE', 'r') as f:
    checks = json.load(f)
passed_bool = True if '$ALL_PASS' == 'true' else False
data = {
    "schema": "https://example.com/validation/v1",
    "passed": passed_bool,
    "checks": checks,
    "summary": {
        "total": $((PASSED_COUNT + FAILED_COUNT)),
        "passed": $PASSED_COUNT,
        "failed": $FAILED_COUNT
    }
}
print(json.dumps(data, indent=2))
EOF
}

# =============================================================================
# Run
# =============================================================================

echo "=== ZeroDevLLC README Validation ===" >&2

if [ ! -f "$README_PATH" ]; then
    if [ "$JSON_MODE" -eq 1 ]; then
        echo '{"schema":"https://example.com/validation/v1","passed":false,"checks":[],"summary":{"total":0,"passed":0,"failed":1}}'
        echo "❌ README.md not found at $README_PATH" >&2
        exit 1
    fi
    echo "❌ README.md not found at $README_PATH"
    exit 1
fi

# Initialize JSON storage (must happen before checks start)
init_json_storage

if [ "$JSON_MODE" -eq 0 ]; then
    echo -e "${GREEN}✅${RESET} README.md present"
fi

section "Theme checks:"
run_grep_checks "checks/dark_background" "Dark background" "050a08"
run_grep_checks "checks/neon_cyan" "Neon cyan" "00f0ff"
run_grep_checks "checks/neon_green" "Neon green" "00ff88"

section "Theme principles:"
run_grep_checks "checks/cyber_deck_tagline" "'CYBER-DECK' tagline" "CYBER-DECK ·"
run_grep_checks "checks/local_first" "'LOCAL-FIRST' principle" "LOCAL-FIRST ·"
run_grep_checks "checks/no_cloud" "'NO CLOUD' principle" "NO CLOUD ·"
run_grep_checks "checks/no_telemetry" "'NO TELEMETRY' principle" "NO TELEMETRY"

section "Link checks:"
validate_links

echo ""

if [ "$ALL_PASS" = true ]; then
    if [ "$JSON_MODE" -eq 1 ]; then
        output_json
    fi
    section "All checks passed"
    exit 0
else
    if [ "$JSON_MODE" -eq 1 ]; then
        output_json
    fi
    section "Validation failed"
    exit 1
fi