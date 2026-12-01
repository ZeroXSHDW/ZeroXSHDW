#!/usr/bin/env bash
# Validate README.md for ZeroDevLLC cyber-deck compliance
# Checks theme colors, required principles, and link integrity

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
README_PATH="${SCRIPT_DIR}/README.md"

echo "=== ZeroDevLLC README Validation ==="

# Check file exists
if [ ! -f "$README_PATH" ]; then
    echo "❌ README.md not found at $README_PATH"
    exit 1
fi
echo "✅ README.md present"

# Helper: print check result
check() {
    local status="$1"
    local message="$2"
    if [ "$status" -eq 0 ]; then
        echo "  ✅ $message"
    else
        echo "  ❌ $message"
    fi
}

# Track overall success
ALL_PASS=true

# Check cyber-deck theme compliance
echo ""
echo "Theme checks:"

# Dark background (#050a08)
if grep -q "050a08" "$README_PATH" 2>/dev/null; then
    check 0 "Dark background (#050a08) found"
else
    ALL_PASS=false
    check 1 "Dark background (#050a08) not found"
fi

# Neon cyan (#00f0ff)
if grep -q "00f0ff" "$README_PATH" 2>/dev/null; then
    check 0 "Neon cyan (#00f0ff) found"
else
    ALL_PASS=false
    check 1 "Neon cyan (#00f0ff) not found"
fi

# Neon green (#00ff88)
if grep -q "00ff88" "$README_PATH" 2>/dev/null; then
    check 0 "Neon green (#00ff88) found"
else
    ALL_PASS=false
    check 1 "Neon green (#00ff88) not found"
fi

# Check key requirements
echo ""
echo "Content checks:"

# CYBER-DECK tagline
if grep -q "CYBER-DECK ·" "$README_PATH" 2>/dev/null; then
    check 0 "'CYBER-DECK' tagline found"
else
    ALL_PASS=false
    check 1 "'CYBER-DECK' tagline not found"
fi

# LOCAL-FIRST principle
if grep -q "LOCAL-FIRST ·" "$README_PATH" 2>/dev/null; then
    check 0 "'LOCAL-FIRST' principle found"
else
    ALL_PASS=false
    check 1 "'LOCAL-FIRST' principle not found"
fi

# NO CLOUD principle
if grep -q "NO CLOUD ·" "$README_PATH" 2>/dev/null; then
    check 0 "'NO CLOUD' principle found"
else
    ALL_PASS=false
    check 1 "'NO CLOUD' principle not found"
fi

# NO TELEMETRY principle
if grep -q "NO TELEMETRY" "$README_PATH" 2>/dev/null; then
    check 0 "'NO TELEMETRY' principle found"
else
    ALL_PASS=false
    check 1 "'NO TELEMETRY' principle not found"
fi

# Check for broken links
echo ""
echo "Link checks:"

# Run markdown-link-check and count broken links
if ! command -v npx &> /dev/null; then
    echo "  ⚠️  npx not found, skipping link validation"
else
    LINK_OUTPUT=$(npx markdown-link-check "$README_PATH" 2>&1)
    LINK_EXIT_CODE=$?
    BROKEN_LINKS=$(echo "$LINK_OUTPUT" | grep -c "✖" || true)
    
    if [ $LINK_EXIT_CODE -ne 0 ]; then
        check 1 "Link validation failed (exit code: $LINK_EXIT_CODE, $BROKEN_LINKS broken link(s) found)"
        ALL_PASS=false
    else
        check 0 "All links are valid ($BROKEN_LINKS broken link(s) found)"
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
