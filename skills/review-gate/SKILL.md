---
name: review-gate
description: >
  Decide how much review a finished change needs, run those checks, and say
  whether it is complete. Trigger on "review gate", "is this done", "ready to
  ship", or before calling a non-trivial change complete. Not a code review
  itself; use x-ray for correctness and scrutinize for code quality. Report only;
  never edits code.
---

# Review Gate

Match the depth of review to what the change can break, then prove that it works.

## Scope

- Read the diff, the stated intent, and the project's instructions (`AGENTS.md`, `CLAUDE.md`).
- Read the project's `REVIEW.md` if it has one. It supplies local paths, commands,
  and extra checks. It can add checks or raise the tier, never lower it.
- If the intent is unclear, ask.

## Steps

### 1. Pick the tier

Choose the highest that applies.

| Tier | When | Independent review |
|---|---|---|
| Trivial | Low-risk copy, styling, or docs | None |
| Normal | Features and bug fixes | Correctness review of the diff |
| High risk | New user flows, or effects that are hard to reverse | Also trace affected callers, failure paths, and rollout safeguards |

The diff, not judgment, forces High risk when it touches:

- authentication, access rules, secrets, or environment config
- a database migration, or any file that defines, normalizes, or migrates saved data
- sync: the merge logic or the code that uploads, downloads, or deletes
- a new production dependency or native module

### 2. Run the triggered checks

Run each only when the diff matches, in this order:

1. The project's required check commands (step 3). If any fail because of this change,
   stop and report Not complete. If a failure predates the change, record the evidence and
   continue; the verdict is still Not complete.
2. Checks that don't drive the UI. Those that only read, such as `product-manager` and
   the `x-ray` review (step 4), can run in parallel.
3. Anything that drives the UI, manual checks included, one at a time because they may share a browser:
   `acceptance-tester`, `real-user`, `responsive-checker`, `harmony-checker`, then `a11y` on a running app.

- **Security** (auth, access rules, storage, secrets): run a security review. Test access rules as a different user.
- **Saved data**: load data saved by the previous version in a test. Confirm every client opens it without loss.
- **Sync**: cover conflicting edits, offline edits, a delete against an edit, rejected stale writes, and any local copy kept when the remote wins.
- **Cross-platform** (shared logic): check the result on every platform that uses it.
- **Dependency**: inspect the lockfile diff, maintainer, release age, install scripts, and known advisories. State why a new production dependency is needed.
- **Accessibility** (new or materially changed UI): run `a11y`. For smaller UI changes, check the affected keyboard use, focus, labels, and contrast.
- **User flow** (new or materially changed): give `real-user` a goal, a starting point, and safe test data.
  Check any acceptance criteria with `acceptance-tester`, using the list agreed in the plan
  (in this conversation or a saved file), or the ticket's criteria if there is no plan.
- **Layout** (new screens, or changed layout or responsive styles): run `responsive-checker` on the affected screens.
- **Visual harmony** (new screens, or a visible restyle): run `harmony-checker` on the affected screens.
- **Documented requirements**: check for omissions and scope creep with `product-manager`.

If a named tool is unavailable, do the equivalent check by hand and say so.

### 3. Prove that it works

- Run every check command the project requires, not a selection.
- Verify the observable result the way someone uses it. For a bug fix, show the failure before and the pass after when reproducible.
- Keep screenshots and test output out of the repo root.

### 4. Get an independent review

For Normal and High risk, have a person or agent who did not build the change run
`x-ray`. Give them the diff, intent, requirements, and test results, not the
builder's reasoning. If no separate reviewer is available, record that as a gap.

### 5. Check reversibility

- Say how to undo the rollout, and what happens to data created in the meantime.
- For anything hard to reverse, name the effect and the safeguard. Verify that the
  safeguard holds during failures, retries, and concurrent changes.

### 6. Recheck corrections

After a behavioral finding is fixed, run a repeatable check with an expected
result, preferably an automated test. Have the reviewer confirm the fix. If the
diff changed, review the new changes.

## Report

```
Verdict: Complete | Not complete
Tier: Trivial | Normal | High risk, and why
Files changed: ...
Checks: command or steps -> observed result
Findings: open and resolved, or none
Skipped or unavailable: check -> reason
Reversibility: how to undo, or the safeguard and its evidence
Follow-up: ... or none
```

For a Trivial change, report only the verdict, tier, files changed, and checks.

## Rules

- Never report a check as passed without running it and seeing the result.
- An open Blocker or High finding, a failing required check, or an unproven required safeguard means Not complete.
- A failure that predates the change still gets reported, with evidence that it does.
- Do not edit code, commit, push, or merge. Report what needs fixing.
