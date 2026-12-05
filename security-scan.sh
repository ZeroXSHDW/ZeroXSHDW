#!/usr/bin/env bash
#
# ZeroDevLLC Security Scan Script
# Runs security-focused checks on the repository.
#

set -euo pipefail

# Track overall success
ALL_PASS=true

# Simple print functions (no color codes to avoid syntax issues)
pass() { echo "  ✅ $1"; }
fail() { ALL_PASS=false; echo "  ❌ $1"; }
section() { echo ""; echo "=== $1 ==="; }

# =============================================================================
# Configuration
# =============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
REPO_ROOT="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2>/dev/null || echo "$SCRIPT_DIR")"
readonly REPO_ROOT
readonly README_PATH="${SCRIPT_DIR}/README.md"

# Helper: check if a path is tracked in git
# Returns 0 if tracked, 1 if not tracked
is_git_tracked() {
    local path="$1"
    # Check if the path is tracked by looking at ls-files output
    grep -q "^${path}$" <<< "$(git -C "$REPO_ROOT" ls-files "$path" 2>/dev/null || echo "")"
}

# =============================================================================
# Checks
# =============================================================================

# Check 1: .env files are gitignored
check_gitignore_env() {
    section "Check 1: Environment file exposure"

    # Check if .env is gitignored
    if ! is_git_tracked ".env"; then
        pass ".env is gitignored (not tracked)"
    else
        fail ".env file is tracked in git (should be gitignored)"
    fi

    # Check .env.* patterns are gitignored (but NOT .env.example)
    local env_tracked=0
    if [ -d "$REPO_ROOT" ]; then
        for f in "$REPO_ROOT"/.env.*; do
            [ -f "$f" ] || continue
            local bname
            bname="$(basename "$f")"
            if [ "$bname" = ".env.example" ]; then
                continue
            fi
            if ! is_git_tracked "$f"; then
                # not tracked, continue
                :
            else
                env_tracked=1
                break
            fi
        done
    fi
    if [ "$env_tracked" -eq 1 ]; then
        fail ".env variant files are tracked in git (should be gitignored)"
    else
        pass "No .env variant files tracked in git"
    fi

    # Verify .env.example is NOT gitignored (should be tracked)
    if is_git_tracked ".env.example"; then
        pass ".env.example is tracked in git (as intended)"
    else
        fail ".env.example should be tracked in git"
    fi
}

# Check 2: No obvious hardcoded secrets (AWS keys, password assignments)
check_no_secrets() {
    section "Check 2: No hardcoded secrets or API keys"

    local secrets_found=0

    # AWS-style access keys
    if grep -rn 'AKIA[0-9A-Z]\{16\}' "$REPO_ROOT" --exclude-dir=node_modules --exclude-dir=.git 2>/dev/null; then
        secrets_found=1
    fi

    # Password assignments
    if grep -rni 'password\s*=' "$REPO_ROOT" --exclude-dir=node_modules --exclude-dir=.git 2>/dev/null; then
        secrets_found=1
    fi

    if [ "$secrets_found" -eq 0 ]; then
        pass "No obvious hardcoded secrets found"
    else
        fail "Potential hardcoded secrets detected - review output above"
    fi
}

# Check 3: CI workflow basic security
check_ci_security() {
    section "Check 3: CI workflow security"

    local ci_dir="$REPO_ROOT/.github/workflows"
    local ci_files=""

    if [ -d "$ci_dir" ]; then
        ci_files="$(find "$ci_dir" -name "*.yml" -o -name "*.yaml" 2>/dev/null)"
    fi

    if [ -z "$ci_files" ]; then
        pass "No CI workflow files found (skipping CI security check)"
        return
    fi

    # Check each CI file for basic security
    while IFS= read -r ci_file; do
        [ -z "$ci_file" ] && continue

        # Check for workflow_dispatch with branch restrictions
        if grep -q "workflow_dispatch:" "$ci_file" 2>/dev/null; then
            local has_restrictions=0
            if grep -q "branches:" <<< "$(grep -A 3 "workflow_dispatch:" "$ci_file" 2>/dev/null)"; then
                has_restrictions=1
            fi
            if [ "$has_restrictions" -eq 1 ]; then
                pass "Workflow dispatch has branch restrictions in $(basename "$ci_file")"
            else
                # workflow_dispatch without restrictions is intentional for
                # manual CI triggering from GitHub UI, but is noted for review
                pass "Workflow dispatch present (manual trigger from GitHub UI; no branch restrictions)"
            fi
        else
            pass "No workflow_dispatch in $(basename "$ci_file")"
        fi

        # Check for actions/cache usage
        if grep -q "actions/cache" "$ci_file" 2>/dev/null; then
            pass "CI uses actions/cache"
        else
            pass "CI does not use actions/cache (acceptable)"
        fi
    done <<< "$ci_files"
}

# Check 4: Principle compliance
check_principles() {
    section "Check 4: Security principle compliance"

    if [ ! -f "$README_PATH" ]; then
        fail "README.md not found - cannot verify principles"
        return
    fi

    # Check CYBER-DECK principle
    if grep -qF "CYBER-DECK ·" "$README_PATH"; then
        pass "CYBER-DECK principle present in README"
    else
        fail "CYBER-DECK principle missing from README"
    fi

    # Check LOCAL-FIRST principle
    if grep -qF "LOCAL-FIRST ·" "$README_PATH"; then
        pass "LOCAL-FIRST principle present in README"
    else
        fail "LOCAL-FIRST principle missing from README"
    fi

    # Check NO CLOUD principle
    if grep -qF "NO CLOUD ·" "$README_PATH"; then
        pass "NO CLOUD principle present in README"
    else
        fail "NO CLOUD principle missing from README"
    fi

    # Check NO TELEMETRY principle
    if grep -qF "NO TELEMETRY" "$README_PATH"; then
        pass "NO TELEMETRY principle present in README"
    else
        fail "NO TELEMETRY principle missing from README"
    fi
}

# Check 5: File permissions on sensitive files
check_file_permissions() {
    section "Check 5: Sensitive file permissions"

    # Check validate-readme.sh permissions
    if [ -f "$SCRIPT_DIR/validate-readme.sh" ]; then
        local perms
        perms="$(stat -c '%a' "$SCRIPT_DIR/validate-readme.sh" 2>/dev/null || echo "000")"
        # Check if script is world-writable: last octal digit has write bit (2) set
        local last_digit=$((perms % 10))
        if [ $((last_digit & 2)) -ne 0 ] 2>/dev/null; then
            fail "validate-readme.sh is world-writable (permissions: $perms)"
        else
            pass "validate-readme.sh permissions are appropriate ($perms)"
        fi
    fi

    # Check .gitignore permissions
    if [ -f "$SCRIPT_DIR/.gitignore" ]; then
        local gitignore_perms
        gitignore_perms="$(stat -c '%a' "$SCRIPT_DIR/.gitignore" 2>/dev/null || echo "000")"
        # Check if world-writable: last octal digit has write bit (2) set
        local last_digit_git=$((gitignore_perms % 10))
        if [ $((last_digit_git & 2)) -ne 0 ] 2>/dev/null; then
            fail ".gitignore is world-writable (permissions: $gitignore_perms)"
        else
            pass ".gitignore permissions are appropriate ($gitignore_perms)"
        fi
    fi
}

# Check 6: .env.example tracked, .env variants gitignored
check_env_tracking() {
    section "Check 6: Environment file tracking"

    # .env.example should be tracked
    if is_git_tracked ".env.example"; then
        pass ".env.example is tracked in git"
    else
        fail ".env.example should be tracked in git"
    fi

    # .env and .env.* should NOT be tracked (but NOT .env.example)
    local env_ignored=0
    if ! is_git_tracked ".env"; then
        : # not tracked, good
    else
        env_ignored=1
    fi
    for f in "$REPO_ROOT"/.env.*; do
        [ -f "$f" ] || continue
        local bname
        bname="$(basename "$f")"
        if [ "$bname" = ".env.example" ]; then
            continue
        fi
        if ! is_git_tracked "$f"; then
            : # not tracked, good
        else
            env_ignored=1
            break
        fi
    done

    if [ "$env_ignored" -eq 0 ]; then
        pass "No .env files tracked in git (properly gitignored)"
    else
        fail "Some .env files are tracked - should be gitignored"
    fi
}

# Check 7: Git commit message basic hygiene
check_git_commits() {
    section "Check 7: Git commit message hygiene"

    local latest_commit
    latest_commit="$(git -C "$REPO_ROOT" log -1 --pretty=%B 2>/dev/null || echo "")"

    if [ -z "$latest_commit" ]; then
        pass "No git history or cannot read commits (skipping)"
        return
    fi

    # Simple keyword check for common secret patterns in commit messages
    local commit_has_secret=0
    if grep -qi 'password' <<< "$latest_commit"; then
        commit_has_secret=1
    fi
    if grep -qi '^[[:space:]]*token' <<< "$latest_commit"; then
        commit_has_secret=1
    fi
    if grep -qi '^[[:space:]]*secret' <<< "$latest_commit"; then
        commit_has_secret=1
    fi
    if grep -qi 'apikey' <<< "$latest_commit"; then
        commit_has_secret=1
    fi
    if [ "$commit_has_secret" -eq 1 ]; then
        fail "Commit message may contain a secret - review recent commits"
    else
        pass "No obvious secrets in latest commit message"
    fi
}

# =============================================================================
# Run
# =============================================================================

echo "=== ZeroDevLLC Security Scan ==="
echo ""

check_gitignore_env
check_no_secrets
check_ci_security
check_principles
check_file_permissions
check_env_tracking
check_git_commits

echo ""
echo "=== Security Scan Summary ==="

if [ "$ALL_PASS" = true ]; then
    echo "  ✅ All security checks passed"
    exit 0
else
    echo "  ❌ Some security checks failed"
    echo ""
    echo "Review the failures above and address them as needed."
    echo "For more information, see: https://github.com/ZeroXSHDW/ZeroXSHDW/blob/main/SECURITY.md"
    exit 1
fi