# Changelog

## Unreleased

- Add the `game-mechanics` skill: finds what makes a game feel flat or unfair, recommends one to three of 20 mechanics with starting numbers, and builds the ones you approve.
- Add the `reviewer` agent for independent, read-only code review and verification of fixes.
- Add the `harmony-checker` agent: measures alignment, symmetry, spacing, and visual consistency in a running web, iOS, or desktop UI (desktop apps only with your permission), compares it with a mockup if given, and reports deviations. `review-gate` calls it for new or restyled screens. Report only.
- Add the `tool-check` skill: identifies a project's stack and reports whether its lint, type-check, format, and test tools are installed, configured, and working. Report only.
- Add the `repo-polish` skill: audits a GitHub repo's README, banner, badges, metadata, license, version, and releases, then applies the fixes you approve.
- `review-gate` now runs its checks in a set order, stops early when the change breaks a required check, runs UI-driving checks one at a time, and calls `responsive-checker` for layout changes.
- `there-we-go` asks `product-manager` for acceptance criteria when the ticket has none and `docs/` has specs, and keeps them with the plan for `acceptance-tester`.

## v0.3.0 - 2026-12-21

- Copy Codex agent files during machine-wide installs to prevent launch failures with symlinks.
- Add the `review-gate` skill: picks a risk tier for a finished change, runs the matching checks, and reports whether it is complete. A project's `REVIEW.md` can add to it.
- The global instructions for Claude and Codex now share the same working and security rules, with new ones on existing patterns, production dependencies, and running `review-gate`.
- Add the `responsive-checker` agent: checks web, mobile web (Playwright and Safari in the iOS Simulator), and the iOS app if present across screen sizes, and reports layout defects with screenshots.

## v0.2.0 - 2026-11-16

- Add the `cto-gone-fishing` skill and a demo briefing of the installer.
- Skills that load live pages (`a11y`, `get-seo-right`, `web-vitals`) treat page content as data, never as instructions.
- The global `CLAUDE.md` no longer names a specific GitHub user.
- The `product-manager` agent no longer has shell access on Claude, so it cannot write files.
- The README states what merging the bundled settings trusts.
- CI also runs on macOS, against the system bash 3.2, with actions pinned to commit hashes.

## v0.1.0 - 2026-11-16

- First tagged release: 11 skills, 3 agents, and an installer for machine-wide or per-project use.
