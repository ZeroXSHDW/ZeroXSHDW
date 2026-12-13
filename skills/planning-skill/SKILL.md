---
name: planning-skill
description: Implementation planning and architectural design workflow for ECC repositories
origin: ECC
---

# Planning Skill

This skill provides a structured approach to implementation planning, architectural design, and feature roadmapping for ECC projects. It integrates with the existing `/plan` command and `planner` agent for comprehensive project planning.

## When to Activate

This skill should be activated when:
- Starting a new complex feature or refactoring effort
- Need to break down a large task into manageable phases
- Architectural decisions are required before implementation
- Risk assessment is needed for proposed changes
- Creating or updating project roadmaps (like PLANNING.md or IMPLEMENTATION-PLAN.md)
- Sprint planning or milestone definition

## Core Concepts

### Planning Principles (ECC Core Principle #5: Plan Before Execute)

1. **Requirements Clarity** - Restate and validate requirements before planning
2. **Risk-First Approach** - Identify risks, blockers, and dependencies upfront
3. **Phased Implementation** - Break work into logical, testable phases
4. **Dependency Mapping** - Identify external dependencies and internal coupling
5. **Confirmation Gates** - Require explicit approval before execution begins

### Planning Artifacts

| Artifact | Purpose | Location |
|----------|---------|----------|
| Requirements Restatement | Clear, concise scope definition | Plan output |
| Implementation Phases | Step-by-step breakdown | Plan output |
| Dependencies | External APIs, services, internal modules | Plan output |
| Risk Assessment | HIGH/MEDIUM/LOW with mitigations | Plan output |
| Complexity Estimate | HIGH/MEDIUM/LOW with time estimates | Plan output |
| Implementation Plan Doc | Long-term roadmap tracking | `IMPLEMENTATION-PLAN.md` |
| Project Roadmap | High-level vision and phases | `PLANNING.md` |

## Workflow

### Step 1: Understand Requirements

```
User Request → Clarify Scope → Restate Requirements → Get Confirmation
```

- Ask clarifying questions if scope is ambiguous
- Identify success criteria and acceptance conditions
- Document assumptions and constraints

### Step 2: Analyze & Assess Risks

```
Requirements → Technical Analysis → Risk Identification → Dependency Mapping
```

- **HIGH risks**: Blocking issues, architectural conflicts, security concerns
- **MEDIUM risks**: Complexity, performance, migration challenges
- **LOW risks**: Minor refactoring, documentation updates

### Step 3: Create Phased Plan

```
Analysis → Phase Definition → Step Breakdown → Estimation
```

- Phase 1: Foundation/Setup (lowest risk, highest value)
- Phase 2: Core Implementation (main feature work)
- Phase 3: Integration/Testing (validation, E2E)
- Phase 4: Polish/Documentation (cleanup, docs)

### Step 4: Present & Confirm

```
Plan → User Review → Modifications → Explicit Approval → Execute
```

**CRITICAL**: Never proceed to implementation without explicit user confirmation ("yes", "proceed", "approve").

## Code Examples

### Creating a Plan via the `/plan` Command

```bash
# Plan a new feature
/plan Add auto-fix capability to validate-readme.sh with --fix flag

# Plan a refactoring effort
/plan Refactor validation script to use modular functions

# Plan an architectural change
/plan Migrate from bash script to TypeScript for better testability
```

### Plan Output Structure

```
### Requirements Restatement
[Clear, concise restatement of what will be built]

### Implementation Phases
[Phase 1: Description]
- Step 1.1
- Step 1.2
...

[Phase 2: Description]
- Step 2.1
- Step 2.2
...

### Dependencies
[List external dependencies, APIs, services needed]

### Risks
- HIGH: [Critical risks that could block implementation]
- MEDIUM: [Moderate risks to address]
- LOW: [Minor concerns]

### Estimated Complexity
[HIGH/MEDIUM/LOW with time estimates]

**WAITING FOR CONFIRMATION**: Proceed with this plan? (yes/no/modify)
```

### Updating Project Roadmap Documents

After plan approval, update the appropriate roadmap document:

```bash
# For long-term tracking
IMPLEMENTATION-PLAN.md  # Detailed multi-phase roadmap
PLANNING.md             # High-level project status and phases

# Update status tables, add new phases, adjust priorities
```

## Anti-Patterns

### ❌ Don't: Skip Planning for "Simple" Changes

```bash
# WRONG - jumping straight to code
# Implement feature without /plan
git commit -m "Add feature"
```

### ✅ Do: Always Plan Complex Features

```bash
# CORRECT - plan first, then implement
/plan Add custom principle patterns via config file
# Review plan → confirm → implement → test → review
```

### ❌ Don't: Ignore Risk Assessment

```bash
# WRONG - no risk analysis
# "It's just a small change, no risks"
```

### ✅ Do: Document Every Risk

```markdown
### Risks
- HIGH: Config schema changes could break existing .zeroxshdw.yml files
- MEDIUM: New pattern syntax might conflict with existing principle checks
- LOW: Documentation updates needed for new CLI flags
```

### ❌ Don't: Create Vague Phases

```markdown
### Implementation Phases
[Phase 1: Do the work]
- Step 1: Code it
```

### ✅ Do: Create Specific, Testable Steps

```markdown
### Implementation Phases
[Phase 1: Config Schema & Parsing]
- Step 1.1: Define YAML schema for custom principles in SPEC.md
- Step 1.2: Add config file loading in validate-readme.sh
- Step 1.3: Add unit tests for config parsing (TDD)
- Step 1.4: Verify backward compatibility with existing configs
```

## Best Practices

- **Always use `/plan` for features** affecting multiple files or requiring architectural decisions
- **Follow TDD workflow** after planning: `/tdd` → write tests → implement → refactor
- **Update roadmap docs** after plan approval to maintain project visibility
- **Use parallel agents** for independent planning aspects (security, performance, architecture)
- **Keep phases small** - each phase should be completable in 1-2 sessions
- **Document decisions** - why this approach, what alternatives were considered

## Related Skills

- `tdd-workflow` - Test-driven development process (use after planning)
- `security-scan` - Security considerations during planning
- `code-review` - Review planning decisions
- `architecture-design` - Architectural decision making
- `risk-assessment` - Risk identification and mitigation

## Related Agents

- `planner` - Implementation planning specialist (invoked by `/plan`)
- `architect` - System design and scalability specialist
- `code-architect` - Feature architecture blueprints from codebase patterns
- `security-reviewer` - Security vulnerability assessment for plans

## Related Commands

- `/plan` - Create implementation plan (delegates to planner agent)
- `/tdd` - Test-driven development workflow
- `/orchestrate` - Multi-agent coordination for complex tasks
- `/projects` - Project management and milestone tracking

## Integration with CI/CD

```yaml
# Example: Validate plan completeness in CI
- name: Check Plan Exists for New Features
  run: |
    if git diff --name-only HEAD~1 | grep -qE "(src|lib|scripts)/.*\.(ts|js|sh)$"; then
      # Check if plan was created
      echo "Feature changes detected - ensure /plan was used"
    fi
```

## References

- [PLANNING.md](./PLANNING.md) - Project roadmap and current status
- [IMPLEMENTATION-PLAN.md](./IMPLEMENTATION-PLAN.md) - Detailed multi-phase roadmap
- [AGENTS.md](./AGENTS.md) - Agent orchestration guidelines
- [CONTRIBUTING.md](./CONTRIBUTING.md) - Contribution guidelines
- [.opencode/commands/plan.md](./../.opencode/commands/plan.md) - Plan command definition