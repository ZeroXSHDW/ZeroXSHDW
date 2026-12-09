---
description: Create implementation plan with risk assessment
agent: planner
subtask: true
---

# Plan Command

Create a detailed implementation plan for: $ARGUMENTS

## Usage

```
/plan <feature description>
/plan <refactoring description>
/plan <architectural change description>
```

## Examples

```
/plan Add auto-fix capability to validate-readme.sh with --fix flag
/plan Refactor validation script to use modular TypeScript modules
/plan Migrate from bash script to TypeScript for better testability
/plan Add custom principle patterns via config file support
/plan Implement GitHub Action for validation workflow
```

## Your Task

1. **Restate Requirements** - Clarify what needs to be built
2. **Identify Risks** - Surface potential issues, blockers, and dependencies
3. **Create Step Plan** - Break down implementation into phases
4. **Wait for Confirmation** - MUST receive user approval before proceeding

## Output Format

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

---

**CRITICAL**: Do NOT write any code until the user explicitly confirms with "yes", "proceed", or similar affirmative response.

## Integration with Planning Skill

This command leverages the `planning-skill` which provides:
- Structured planning methodology (ECC Core Principle #5: Plan Before Execute)
- Risk-first approach with HIGH/MEDIUM/LOW categorization
- Phased implementation with testable steps
- Integration with project roadmap documents (PLANNING.md, IMPLEMENTATION-PLAN.md)
- TDD workflow integration (/tdd after plan approval)

## Next Steps After Approval

1. **Run TDD workflow**: `/tdd` to start test-driven development
2. **Update roadmap**: Modify PLANNING.md or IMPLEMENTATION-PLAN.md with approved plan
3. **Implement incrementally**: One phase at a time, with tests first
4. **Review continuously**: Use `/code-review` after each phase

## Related Commands

- `/tdd` - Test-driven development workflow
- `/orchestrate` - Multi-agent coordination for complex tasks
- `/projects` - Project management and milestone tracking
- `/architect` - System design consultation