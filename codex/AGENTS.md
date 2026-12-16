Shell commands: follow ~/.codex/RTK.md (prefix with `rtk`).

## How to work here

- Design before code. For anything non-trivial, state the approach — data flow, failure modes, what's out of scope — and wait for confirmation before implementing.
- Ask when requirements are ambiguous. Don't pick an interpretation and build it.
- YAGNI first, SOLID on the third repetition. Doesn't apply to public interfaces or persisted data — those get designed up front.
- Keep changes small and reviewable. If a task can't be broken into reviewable pieces, say so instead of doing it in one pass.
- Follow the project's existing patterns. Avoid unrelated refactors.
- Don't add a production dependency without explaining why it is needed.
- Before calling a non-trivial change complete, run the `review-gate` skill.

## Commits
- Short imperative subject, no type prefix, no AI trailers or footers.
- Each feature or small task gets its own commit, not one blast commit with everything.

## Security
- Never expose secrets in the chats and sessions.
