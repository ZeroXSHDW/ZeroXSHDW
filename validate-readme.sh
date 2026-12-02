#!/usr/bin/env bash
# Validate README.md for ZeroDevLLC cyber-deck compliance
# Checks theme colors, required principles, and markdown link integrity
#
# Usage: ./validate-readme.sh
# Exit codes: 0 = all checks passed, 1 = one or more checks failed

# Exit on error, undefined variable, or pipe failure
set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
readonly README_PATH="${SCRIPT_DIR}/README.md"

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

echo "=== ZeroDevLLC README Validation ==="

# Check file exists
if [ ! -f "$README_PATH" ]; then
    echo "❌ README.md not found at $README_PATH"
    exit 1
fi
echo -e "${GREEN}✅${RESET} README.md present"

# Track overall success
ALL_PASS=true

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

# Helper: run one grep check against the README and report it
grep_check() {
    local message="$1"
    local pattern="$2"
    # Use -F for fixed-string matching (avoids regex metacharacter gotchas)
    if grep -qF -- "$pattern" "$README_PATH"; then
        check 0 "$message found"
    else
        check 1 "$message not found"
    fi
}

# Check cyber-deck theme compliance
echo ""
echo "Theme checks:"
grep_check "Dark background (#050a08)" "050a08"
grep_check "Neon cyan (#00f0ff)" "00f0ff"
grep_check "Neon green (#00ff88)" "00ff88"

# Check key requirements
echo ""
echo "Content checks:"
grep_check "'CYBER-DECK' tagline" "CYBER-DECK ·"
grep_check "'LOCAL-FIRST' principle" "LOCAL-FIRST ·"
grep_check "'NO CLOUD' principle" "NO CLOUD ·"
grep_check "'NO TELEMETRY' principle" "NO TELEMETRY"

# Check for broken links
echo ""
echo "Link checks:"

if ! command -v npx &> /dev/null; then
    echo "  ⚠️  npx not found, skipping link validation"
else
    # markdown-link-check exits non-zero when links are broken; capture the
    # output and exit status without letting `set -e` abort the script first.
    if LINK_OUTPUT="$(npx markdown-link-check "$README_PATH" 2>&1)"; then
        LINK_EXIT_CODE=0
    else
        LINK_EXIT_CODE=$?
    fi
    # Count broken links by matching ✖ followed by a URL (handles both
    # real markdown-link-check format [✖] URL and stub format ✖ URL)
    # || true prevents set -e from killing the script when grep -c finds 0 matches
    BROKEN_LINKS="$(printf '%s\n' "$LINK_OUTPUT" | grep -cE '✖.*https?://' || true)"

    # If exit code is non-zero there are broken links; if exit code is 0
    # but grep found ✖ markers (grep -c returns 1 with exit code when no match),
    # BROKEN_LINKS will still reflect the count correctly due to || true above.
    if [ "$LINK_EXIT_CODE" -ne 0 ] || [ "$BROKEN_LINKS" -gt 0 ]; then
        ALL_PASS=false
        # Show the broken links for debugging (useful when running manually)
        if [ "$BROKEN_LINKS" -gt 0 ]; then
            BROKEN_LIST="$(printf '%s\n' "$LINK_OUTPUT" | grep -E '✖.*https?://' || true)"
            if [ -n "$BROKEN_LIST" ]; then
                echo "  Broken links found:"
                echo "$BROKEN_LIST" | while IFS= read -r line; do
                    echo "    $line"
                done
            fi
        fi
        check 1 "Link validation failed (exit code: $LINK_EXIT_CODE, $BROKEN_LINKS broken link(s) found)"
    else
        check 0 "All links are valid"
    fi
fi

# Final result
echo ""
if [ "$ALL_PASS" = true ]; then
    echo "=== All checks passed ==="
    exit 0
else
    echo "=== Validation failed ==="
    exit 1
fi
