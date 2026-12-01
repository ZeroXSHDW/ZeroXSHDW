#!/usr/bin/env bash
# Validate README.md for ZeroDevLLC cyber-deck compliance

set -e

echo "=== ZeroDevLLC README Validation ==="

# Check file exists
if [ ! -f README.md ]; then
    echo "❌ README.md not found"
    exit 1
fi
echo "✅ README.md present"

# Check cyber-deck theme compliance
echo ""
echo "Theme checks:"

if grep -q "050a08" README.md 2>/dev/null; then
    echo "  ✅ Dark background (#050a08) found"
else
    echo "  ❌ Dark background (#050a08) not found"
    exit 1
fi

if grep -q "00f0ff" README.md 2>/dev/null; then
    echo "  ✅ Neon cyan (#00f0ff) found"
else
    echo "  ❌ Neon cyan (#00f0ff) not found"
    exit 1
fi

if grep -q "00ff88" README.md 2>/dev/null; then
    echo "  ✅ Neon green (#00ff88) found"
else
    echo "  ❌ Neon green (#00ff88) not found"
    exit 1
fi

# Check key requirements
echo ""
echo "Content checks:"

if grep -q "CYBER-DECK" README.md 2>/dev/null; then
    echo "  ✅ 'CYBER-DECK' tagline found"
else
    echo "  ❌ 'CYBER-DECK' tagline not found"
    exit 1
fi

if grep -q "LOCAL-FIRST" README.md 2>/dev/null; then
    echo "  ✅ 'LOCAL-FIRST' principle found"
else
    echo "  ❌ 'LOCAL-FIRST' principle not found"
    exit 1
fi

if grep -q "NO CLOUD" README.md 2>/dev/null; then
    echo "  ✅ 'NO CLOUD' principle found"
else
    echo "  ❌ 'NO CLOUD' principle not found"
    exit 1
fi

if grep -q "NO TELEMETRY" README.md 2>/dev/null; then
    echo "  ✅ 'NO TELEMETRY' principle found"
else
    echo "  ❌ 'NO TELEMETRY' principle not found"
    exit 1
fi

# Check markdown link integrity
echo ""
echo "Link checks:"

BROKEN_LINKS=$(npx markdown-link-check README.md 2>&1 | grep -c "✖" || true)
if [ "$BROKEN_LINKS" -eq 0 ]; then
    echo "  ✅ All links are valid"
else
    echo "  ❌ $BROKEN_LINKS broken link(s) found"
    exit 1
fi

echo ""
echo "=== All checks passed ==="
