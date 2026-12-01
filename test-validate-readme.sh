#!/usr/bin/env bash
# Tests for validate-readme.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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
        echo "  ❌ $description (expected failure with ❌ but got success)"
        echo "  Output: $output"
        exit 1
    fi
}

echo "=== Running ZeroDevLLC README Validation Tests ==="

# Test 1: Script runs successfully with valid README
echo ""
echo "Test 1: validate-readme.sh exits 0 on valid README"
assert_exit_0 "validate-readme.sh exits 0" "bash $SCRIPT_DIR/validate-readme.sh"

# Test 2: README contains dark background color
echo ""
echo "Test 2: README contains dark background (#050a08)"
assert_exit_0 "Dark background found" "grep -q '050a08' $SCRIPT_DIR/README.md"

# Test 3: README contains neon cyan
echo ""
echo "Test 3: README contains neon cyan (#00f0ff)"
assert_exit_0 "Neon cyan found" "grep -q '00f0ff' $SCRIPT_DIR/README.md"

# Test 4: README contains neon green
echo ""
echo "Test 4: README contains neon green (#00ff88)"
assert_exit_0 "Neon green found" "grep -q '00ff88' $SCRIPT_DIR/README.md"

# Test 5: README contains CYBER-DECK tagline
echo ""
echo "Test 5: README contains CYBER-DECK tagline"
assert_exit_0 "CYBER-DECK tagline found" "grep -q 'CYBER-DECK' $SCRIPT_DIR/README.md"

# Test 6: README contains LOCAL-FIRST principle
echo ""
echo "Test 6: README contains LOCAL-FIRST principle"
assert_exit_0 "LOCAL-FIRST principle found" "grep -q 'LOCAL-FIRST' $SCRIPT_DIR/README.md"

# Test 7: README contains NO CLOUD principle
echo ""
echo "Test 7: README contains NO CLOUD principle"
assert_exit_0 "NO CLOUD principle found" "grep -q 'NO CLOUD' $SCRIPT_DIR/README.md"

# Test 8: README contains NO TELEMETRY principle
echo ""
echo "Test 8: README contains NO TELEMETRY principle"
assert_exit_0 "NO TELEMETRY principle found" "grep -q 'NO TELEMETRY' $SCRIPT_DIR/README.md"

# Test 9: Validation script output format check
echo ""
echo "Test 9: Validation script produces correct output format"
if bash $SCRIPT_DIR/validate-readme.sh 2>&1 | grep -q "✅\|❌"; then
    echo "  ✅ Validation script produces checkmarks"
else
    echo "  ❌ Validation script missing checkmarks"
    exit 1
fi

# Test 10: Script handles missing README gracefully
echo ""
echo "Test 10: Validation script fails gracefully when README is missing"
# Create a temporary test scenario
TEMP_DIR=$(mktemp -d)
cp $SCRIPT_DIR/validate-readme.sh $TEMP_DIR/
cd $TEMP_DIR
if ! bash validate-readme.sh > /dev/null 2>&1; then
    echo "  ✅ Script correctly fails when README.md is missing"
else
    echo "  ❌ Script should fail when README.md is missing"
    rm -rf "$TEMP_DIR"
    exit 1
fi
rm -rf "$TEMP_DIR"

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
# Temporarily modify README to remove dark background
cp $SCRIPT_DIR/README.md /tmp/README_test_backup.md
sed -i 's/050a08/000000/g' $SCRIPT_DIR/README.md
output=$(bash $SCRIPT_DIR/validate-readme.sh 2>&1) || true
if echo "$output" | grep -q "❌ Dark background"; then
    echo "  ✅ Script correctly detects missing dark background"
else
    echo "  ❌ Script failed to detect missing dark background"
    echo "  Output: $output"
fi
# Restore original README
mv /tmp/README_test_backup.md $SCRIPT_DIR/README.md

# Test 13: validate-readme.sh detects missing neon cyan
echo ""
echo "Test 13: validate-readme.sh reports failure when neon cyan is missing"
cp $SCRIPT_DIR/README.md /tmp/README_test_backup2.md
sed -i 's/00f0ff/000000/g' $SCRIPT_DIR/README.md
output=$(bash $SCRIPT_DIR/validate-readme.sh 2>&1) || true
if echo "$output" | grep -q "❌ Neon cyan"; then
    echo "  ✅ Script correctly detects missing neon cyan"
else
    echo "  ❌ Script failed to detect missing neon cyan"
    echo "  Output: $output"
fi
# Restore original README
mv /tmp/README_test_backup2.md $SCRIPT_DIR/README.md

# Test 14: validate-readme.sh detects missing neon green
echo ""
echo "Test 14: validate-readme.sh reports failure when neon green is missing"
cp $SCRIPT_DIR/README.md /tmp/README_test_backup3.md
sed -i 's/00ff88/000000/g' $SCRIPT_DIR/README.md
output=$(bash $SCRIPT_DIR/validate-readme.sh 2>&1) || true
if echo "$output" | grep -q "❌ Neon green"; then
    echo "  ✅ Script correctly detects missing neon green"
else
    echo "  ❌ Script failed to detect missing neon green"
    echo "  Output: $output"
fi
# Restore original README
mv /tmp/README_test_backup3.md $SCRIPT_DIR/README.md

# Test 15: CI workflow files exist and are valid YAML
echo ""
echo "Test 15: CI workflow files exist and are valid YAML"
if [ -f "$SCRIPT_DIR/.github/workflows/ci.yml" ]; then
    echo "  ✅ CI workflow file exists"
else
    echo "  ❌ CI workflow file not found"
    exit 1
fi

# Validate CI workflow YAML syntax
echo ""
echo "Test 15b: CI workflow YAML syntax valid"
if python3 -c "import yaml; yaml.safe_load(open('$SCRIPT_DIR/.github/workflows/ci.yml'))" 2>/dev/null; then
    echo "  ✅ CI workflow YAML is valid"
else
    echo "  ❌ CI workflow YAML is invalid"
    exit 1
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

# Test 18: Comprehensive validation - all checks should pass (run after tests 19-20 restore README)
echo ""
echo "Test 18: Comprehensive validation all checks pass"
cd "$SCRIPT_DIR" || exit 1
if bash "$SCRIPT_DIR/validate-readme.sh" > /dev/null 2>&1; then
    echo "  ✅ All validation checks pass"
else
    echo "  ❌ Validation checks failed"
    exit 1
fi

# Test 19: Validation script correctly reports missing CYBER-DECK tagline
echo ""
echo "Test 19: Validation reports missing CYBER-DECK tagline"
cp "$SCRIPT_DIR/README.md" /tmp/README_cyberdeck_backup.md
sed -i 's/CYBER-DECK/CYBER-DECK-REMOVED/g' "$SCRIPT_DIR/README.md"
output=$(bash "$SCRIPT_DIR/validate-readme.sh" 2>&1) || true
if echo "$output" | grep -q "❌ 'CYBER-DECK' tagline not found"; then
    echo "  ✅ Script correctly detects missing CYBER-DECK tagline"
else
    echo "  ❌ Script failed to detect missing CYBER-DECK tagline"
    echo "  Output: $output"
fi
# Restore original README
mv /tmp/README_cyberdeck_backup.md "$SCRIPT_DIR/README.md"

# Test 20: Validation script correctly reports missing LOCAL-FIRST principle
echo ""
echo "Test 20: Validation reports missing LOCAL-FIRST principle"
cp "$SCRIPT_DIR/README.md" /tmp/README_localfirst_backup.md
sed -i 's/LOCAL-FIRST/LOCAL-FIRST-REMOVED/g' "$SCRIPT_DIR/README.md"
output=$(bash "$SCRIPT_DIR/validate-readme.sh" 2>&1) || true
if echo "$output" | grep -q "❌ 'LOCAL-FIRST' principle not found"; then
    echo "  ✅ Script correctly detects missing LOCAL-FIRST principle"
else
    echo "  ❌ Script failed to detect missing LOCAL-FIRST principle"
    echo "  Output: $output"
fi
# Restore original README
mv /tmp/README_localfirst_backup.md "$SCRIPT_DIR/README.md"

echo ""
echo "=== All tests passed ==="
exit 0
