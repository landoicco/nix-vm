---
name: handoff
description: Write the session's state into the repo's docs so Claude on another machine can resume. Run at the end of a session.
disable-model-invocation: true
---

# Handoff

Leave the repo so a fresh Claude, reading only the docs, knows what was done, what was decided, and what comes next.

## Files

| File | Answers | Changes |
|---|---|---|
| `AGENTS.md` | How do we work here? Layout, checks, conventions, pointer to the state | Rarely |
| `docs/roadmap.md` | Where are we, what's next? | Every session |
| `docs/decisions.md` | Why is it like this? What was rejected or deferred? | Append only |

`CLAUDE.md` is a single line: `@AGENTS.md`. The formats below are fixed, the same in every repo.

## 1. Check conformance
- Missing files: create them from the formats below, and `CLAUDE.md` as `@AGENTS.md` if missing.
- Missing "Where we are" pointer in `AGENTS.md`: add it.
- Existing files that don't follow the formats: **stop**. Don't update the state on top of them,
  and don't rewrite them silently. Propose a migration as a separate change (its own commit or PR),
  mapping each old section to its new place, and wait for the user.
- When migrating, update every link to the old anchors (`grep -rn 'decisions.md#'`, and the same for roadmap.md).

## 2. Gather
- This conversation: what was done, decided, rejected, deferred, left half-done, and what waits on the user.
  Only record work on this repo.
- `git status -sb` and `git log main..HEAD --oneline`: branch and uncommitted work.

## 3. Write
- Update "Now": branch, done, in progress, next steps, open questions, today's date.
- Move finished items to "Done", one line each. Prune what no longer matters.
- Append decisions, **rejected ideas and deferred ones** to `decisions.md` with the next ID.
  Never edit or delete an old entry: write a new one and mark the old `Superseded by D-NNN`.
- Absolute dates only. Don't repeat what git log or the code already says.
- One-line bullets. Long rationale goes in `decisions.md`; reference it as `D-NNN`.
- Keep "Now" under ~25 lines.

## 4. Propose a reorder of "Next", only with a reason
Only when an item is done or obsolete, a dependency appeared, something is blocked,
or a decision from this session changes priorities. Show in chat the current order,
the proposed one, and the reason for each move. Apply it only if the user says yes.
No reason, no proposal.

## 5. Split decisions when they grow
If `decisions.md` has more than ~30 entries or ~400 lines, move each entry to
`docs/decisions/NNN-slug.md` and turn `decisions.md` into the index table below. IDs never change.

## 6. Never write (repos may be public)
Account IDs, ARNs, real resource names, endpoints, tokens, keys, emails, people's names,
IPs, hostnames, local paths (`/home/...`), anything the project marks private.
Describe, don't copy: "the private art bucket", not its name.

## 7. Check
- Run `bash ~/.claude/skills/handoff/check-sensitive.sh` from the repo root.
  If it flags anything, stop and show the lines to the user; don't decide alone.
- Test: could a fresh Claude act within 5 minutes from these docs alone? If not, fill the gap.
- Show the diff and suggest a commit command and message. Don't commit.

## Formats

### `AGENTS.md` pointer
```markdown
## Where we are
- At the start of a session, read "Now" in docs/roadmap.md.
- At the end of every step, update it.
- Before proposing something, check docs/decisions.md: it may already be decided, rejected or deferred.
```

### `docs/roadmap.md`
Sections in this order. `Now`, `Next` and `Done` are required; `Loose ends` and `On the radar`
are optional, and no other sections are allowed.

```markdown
# Roadmap

## Now
_Updated YYYY-MM-DD_
- **Branch:** `name`: one-line goal.
- **Done:** ...
- **In progress / uncommitted:** ...
- **Next:** 1-3 concrete, actionable steps.
- **Open questions:** what waits on the maintainer.

## Next
Ordered backlog, one line per item.

## Loose ends
Small pending items outside the backlog, each with what it waits on.

## On the radar
Ideas not scheduled yet, no commitment, one line each.

## Done
One line per PR or release, newest first.
```

### `docs/decisions.md` entry
```markdown
### D-NNN · YYYY-MM-DD · Title
- **Status:** Accepted | Rejected | Deferred | Superseded by D-NNN
- **Context:** one line on the problem.
- **Decision:** what we chose (or the idea, if rejected or deferred).
- **Why:** the reason that tipped it.
- **Rejected:** alternative, reason; alternative, reason. (optional)
- **Revisit when:** the trigger to reconsider it. (Deferred only)
```

### `docs/decisions.md` as an index (after the split)
```markdown
| ID | Status | Decision |
|---|---|---|
| [D-012](decisions/012-slug.md) | Superseded by D-019 | Title |
```
