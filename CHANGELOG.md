# Changelog

## Unreleased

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
