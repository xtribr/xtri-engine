---
name: meditate
description: >-
  Audit and evolve the brain vault — prune outdated content, discover cross-cutting principles,
  review skills for structural encoding opportunities. Triggers: "meditate", "audit the brain".
---

# Meditate

**Quality bar:** A note earns its place by being **high-signal** (o agente erraria de forma recorrente sem ela), **high-frequency** (comes up in most sessions or most tasks of a type), or **high-impact** (getting it wrong causes significant damage or wasted work). Everything else is noise. A lean, precise brain outperforms a comprehensive but bloated one.

## Process

### 1. Build snapshots

```bash
SNAP_DIR="$(mktemp -d)"
BRAIN_SNAP="$SNAP_DIR/brain-snapshot.md"
SKILLS_SNAP="$SNAP_DIR/skills-snapshot.md"
sh scripts/brain/snapshot.sh brain "$BRAIN_SNAP"
sh scripts/brain/snapshot.sh .agents/skills "$SKILLS_SNAP"
```

Files are delimited with `=== path/to/file.md ===` headers. Also locate any active instruction files (`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`) and native memory exports (e.g., Tucano `remember` / Wiki index if applicable).

### 2. Auditor (blocking — its report feeds step 3)

Spawn a read-only subagent (**Codex or Gemini only**) per `references/agents.md`. Inputs: brain snapshot, native memory/notes path, instruction files (`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`).

Audits brain notes, instruction files, and memories for staleness, redundancy, low-value content, verbosity, and orphans. Returns a categorized report.

**Early-exit gate:** If the auditor finds fewer than 3 actionable items, skip step 3 and go directly to step 4.

### 3. Reviewer (after auditor completes)

Spawn one read-only subagent (**Codex or Gemini only**). See `references/agents.md` for the full prompt spec. Inputs: brain snapshot, skills snapshot, auditor report, `brain/principles.md`.

Combines three concerns in a single pass:
- **Synthesis**: Proposes missing wikilinks, flags principle tensions, suggests clarifications.
- **Distillation**: Identifies recurring patterns that reveal unstated principles. New principles must be (1) independent, (2) evidenced by 2+ notes, (3) actionable.
- **Skill review**: Cross-references skills against brain principles. Finds contradictions, missed structural enforcement, redundant instructions.

### 4. Review reports

Present the user with a consolidated summary. See `references/agents.md` for the report format.

### 5. Route skill-specific learnings

Check all reports for findings that belong in skill files, not `brain/`. Propose updates to `.agents/skills/<skill>/SKILL.md` or `references/` via a clean branch/PR with `@revisorgemini` review (repo skills) or via `propose_skill` for Xandão's approval (Tucano skills) — never bypass human approval. Read the skill first to avoid duplication.

### 6. Apply changes

Route changes according to XTRI governance:
- **Brain notes (`brain/`):** update safely in a branch/PR (repos) or directly in the shared vault (reversible markdown) and keep `brain/index.md` synced.
- **Tucano skills/agents/routines:** never edit directly; submit approval cards via `propose_skill` / `propose_agent_change` for Xandão to apply.
- **Git repositories:** always use a clean branch/worktree, open a PR, and run the mandatory `@revisorgemini` gate before asking Xandão to merge.

- **Outdated notes**: Update or delete
- **Redundant notes**: Merge into the stronger note, delete the weaker
- **Low-value notes**: Delete
- **Verbose notes**: Condense in place
- **New connections**: Add `[[wikilinks]]`
- **Tensions**: Reword to clarify boundaries
- **New principles**: Only from the distillation section, only if genuinely independent. Write brain files and update `brain/principles.md`
- **Merge principles**: Look for principles that are subsets or specific applications of each other — merge the narrower into the broader
- **Instruction file issues (`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`)**: Rewrite via PR (repos) or approval card (Tucano)
- **Stale memories**: Delete or rewrite

### 7. Housekeep

Update `brain/index.md` for any files added or removed. Remove the temporary snapshot directory (`rm -rf "$SNAP_DIR"`).

## Summary

```
## Meditate Summary
- Pruned: [N notes deleted, M condensed, K merged]
- Extracted: [N new principles, with one-line + evidence count each]
- Skill review: [N findings, M applied]
- Housekeep: [state files cleaned]
```
