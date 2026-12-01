#!/usr/bin/env bash
# Tests for validate-readme.sh

set -e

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

assert_exit_1() {
    local description="$1"
    local command="$2"
    local output
    output=$(eval "$command" 2>&1) || true
    if echo "$output" | grep -q "❌"; then
        echo "  ✅ $description"
    else
        echo "  ❌ $description (expected failure but got success)"
        echo "  Output: $output"
        exit 1
    fi
}

echo "=== Running ZeroDevLLC README Validation Tests ==="

# Test 1: Script runs successfully with valid README
echo ""
echo "Test 1: validate-readme.sh exits 0 on valid README"
assert_exit_0 "validate-readme.sh exits 0" "bash /home/user/repos/ZeroXSHDW/validate-readme.sh"

# Test 2: README contains dark background color
echo ""
echo "Test 2: README contains dark background (#050a08)"
assert_exit_0 "Dark background found" "grep -q '050a08' /home/user/repos/ZeroXSHDW/README.md"

# Test 3: README contains neon cyan
echo ""
echo "Test 3: README contains neon cyan (#00f0ff)"
assert_exit_0 "Neon cyan found" "grep -q '00f0ff' /home/user/repos/ZeroXSHDW/README.md"

# Test 4: README contains neon green
echo ""
echo "Test 4: README contains neon green (#00ff88)"
assert_exit_0 "Neon green found" "grep -q '00ff88' /home/user/repos/ZeroXSHDW/README.md"

# Test 5: README contains CYBER-DECK tagline
echo ""
echo "Test 5: README contains CYBER-DECK tagline"
assert_exit_0 "CYBER-DECK tagline found" "grep -q 'CYBER-DECK' /home/user/repos/ZeroXSHDW/README.md"

# Test 6: README contains LOCAL-FIRST principle
echo ""
echo "Test 6: README contains LOCAL-FIRST principle"
assert_exit_0 "LOCAL-FIRST principle found" "grep -q 'LOCAL-FIRST' /home/user/repos/ZeroXSHDW/README.md"

# Test 7: README contains NO CLOUD principle
echo ""
echo "Test 7: README contains NO CLOUD principle"
assert_exit_0 "NO CLOUD principle found" "grep -q 'NO CLOUD' /home/user/repos/ZeroXSHDW/README.md"

# Test 8: README contains NO TELEMETRY principle
echo ""
echo "Test 8: README contains NO TELEMETRY principle"
assert_exit_0 "NO TELEMETRY principle found" "grep -q 'NO TELEMETRY' /home/user/repos/ZeroXSHDW/README.md"

# Test 9: markdown-link-check finds no broken links (with fixed links)
echo ""
echo "Test 9: markdown-link-check reports no broken links"
assert_exit_0 "No broken links" "npx markdown-link-check /home/user/repos/ZeroXSHDW/README.md 2>&1 | grep -q '✖' && exit 1 || true"

echo ""
echo "=== All tests passed ==="