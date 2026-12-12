---
name: continuous-learning-v2
description: Automated improvement loop for agent workflows, patterns, and harness configuration
origin: ECC
---

# Continuous Learning Skill

This skill enables automated improvement loops for agent workflows, pattern libraries, and harness configuration. It supports continuous evolution of the ECC development environment based on performance metrics and code quality feedback.

## When to Activate

This skill should be activated when:
- Analyzing agent performance and identifying improvement opportunities
- Updating pattern libraries based on code quality trends
- Optimizing harness configuration for cost and throughput
- Setting up autonomous learning loops from session transcripts
- Reviewing hook behaviors extracted from user interactions

## Core Concepts

### Continuous Learning Loop

The learning loop operates in four phases:

1. **Listen** — Capture session transcripts, tool usage patterns, and outcomes
2. **Analyze** — Extract insights, identify patterns, and measure effectiveness
3. **Adapt** — Update workflows, patterns, and configurations based on findings
4. **Verify** — Test changes in controlled environments before deployment

### Key Metrics

| Metric | Purpose | Target |
|--------|---------|--------|
| Agent Decision Accuracy | Correctness of agent outputs | 95%+ |
| Hook Effectiveness | Issues prevented/blocked | 90%+ |
| Skill Usage Rate | How often skills are invoked | 80%+ relevant |
| Pattern Adoption | Consistency of new patterns | 85%+ |

## Code Examples

### Creating a Learning Loop

```typescript
// Example: Analyze agent decision quality
async function analyzeAgentDecisions(transcripts: SessionTranscript[]): Promise<LearnerInsights> {
  const decisions = transcripts.flatMap(t => t.messages
    .filter(m => m.role === 'assistant' && m.toolCalls)
    .map(m => ({ context: t.context, decision: m.content, tools: m.toolCalls })));

  return {
    accuracy: calculateAccuracy(decisions),
    commonMistakes: identifyPatterns(decisions, 'mistake'),
    improvementOpportunities: findGaps(decisions)
  };
}
```

### Updating Pattern Libraries

```bash
# Example: Extract patterns from conversation
/conversation-analyzer "Extract recurring coding patterns from recent sessions"

# Example: Update skills based on findings
/learn-update --patterns --skills --verify
```

### Monitoring Harness Health

```typescript
// Interface for harness metrics
interface HarnessMetrics {
  agentSuccessRate: number;      // % of successful agent invocations
  toolErrorRate: number;         // % of tool failures
  sessionCompletionRate: number; // % of sessions completing successfully
  costEfficiency: number;        // $$ per successful outcome
  throughput: number;            // Sessions per hour
}
```

## Anti-Patterns

### ❌ Don't: Learn without Verification

```bash
# WRONG - applying changes blindly
/learn-apply --all
```

### ✅ Do: Verify Before Deploying

```bash
# CORRECT - controlled rollout
/learn-propose          # Generate proposed changes
/learn-test --isolated  # Test in sandbox
/learn-apply --canary   # Apply to subset first
```

### ❌ Don't: Overfit to Recent Data

```bash
# WRONG - only looking at last 10 sessions
analyze --sessions=10
```

### ✅ Do: Use Sufficient Data

```bash
# CORRECT - statistical significance
analyze --sessions=100 --confidence=0.95
```

## Best Practices

- **Incremental Updates**: One change at a time with clear rollback paths
- **Statistical Significance**: Require minimum sample sizes before acting
- **Human-in-the-Loop**: Critical changes should require approval
- **Version Control**: All learned patterns should be commitable
- **A/B Testing**: Compare old vs new approaches before adoption

## Related Skills

- `conversation-analyzer` - Extract behaviors from session transcripts
- `harness-optimizer` - Improve harness configuration for reliability and cost
- `hook-optimization` - Optimize hook effectiveness
- `pattern-updater` - Update pattern libraries based on usage analytics

## Related Agents

- `conversation-analyzer` - Processes session transcripts for pattern extraction
- `harness-optimizer` - Analyzes and improves harness configuration
- `code-reviewer` - Provides feedback on pattern adherence

## Related Commands

- `/learn` — Initiate learning analysis
- `/learn-status` — Check current learning metrics
- `/learn-apply` — Apply verified improvements

## Configuration

Create `.zeroxshdw/learning-config.yaml`:

```yaml
learning:
  retention_days: 90
  min_sessions: 50
  confidence_threshold: 0.95
  auto_approve_minor: true
  manual_review_required:
    - pattern_changes
    - hook_modifications
    - agent_prompts
  metrics:
    - agent_accuracy
    - hook_effectiveness
    - skill_utilization
```

## Verification Process

After implementing changes from learning insights:

1. **Smoke Test** — Quick validation of basic functionality
2. **Regression Test** — Ensure no existing workflows broken
3. **Performance Test** — Verify no degradation in speed/cost
4. **Adoption Tracking** — Monitor new pattern usage

```bash
# Example verification workflow
npm test -- --suite=learning-verification
/learn-verify --comprehensive
```