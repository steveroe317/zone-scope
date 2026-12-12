# Development standards

Managed by dev-standards. `copier update` replaces this file, so don't edit it here.
The version this app follows is the `_commit` value in `.copier-answers.yml`.
App-specific deviations belong under "Exceptions to the standards" in `CLAUDE.md`.

## Repository layout

| Path | Contents |
|---|---|
| `README.md` | What the app is, how to build and run it, project layout |
| `CHANGELOG.md` | Notable changes per release ([Keep a Changelog](https://keepachangelog.com)) |
| `CLAUDE.md` | Agent entry point: imports, commands, exceptions. Keep it short. |
| `STANDARDS.md` | This file (managed) |
| `AGENTS.md` | Swift and SwiftUI coding rules (managed) |
| `SCHEMES.md` | Xcode schemes, configurations and xcconfig rules (managed) |
| `Config/` | `.xcconfig` files: `Project-*` (managed) and `Project-App` plus target files (app-owned) |
| `.swiftlint.yml` | Lint rules (managed) |
| `docs/architecture.md` | How the app works: structure, data flow, concurrency, trade-offs |
| `docs/plans/` | Design plans for upcoming work, one file per feature or refactor |
| `docs/code-reviews/` | Dated code reviews, `YYYY-MM-DD.md` |
| `docs/app-store-readiness.md` | Store-submission audit, refreshed before each release |
| `docs/privacy-policy.md` | Required if the app collects or reads personal data |
| `docs/support.md` | Source text for the hosted support page (the store's Support URL) |
| `.copier-answers.yml` | Template answers and version. Never edit by hand. |

## Documentation rules

- `docs/architecture.md` is the single description of the architecture. `CLAUDE.md`
  points to it and doesn't repeat it. Repeated copies drift from the code.
- When a change alters something `docs/architecture.md` describes, update it in the
  same commit.
- Plans in `docs/plans/` record intent. When a plan is done, mark it done at the top
  rather than deleting it.
- Code reviews are never edited after they are written. Later reviews include a
  "Status of the previous review" section.

## Versioning and releases

- Versions follow semantic versioning: `MAJOR.MINOR.PATCH`.
- Every App Store or Play Store release gets a git tag `vMAJOR.MINOR.PATCH` and a
  `CHANGELOG.md` entry.
- Keep an `## [Unreleased]` section at the top of `CHANGELOG.md`. Add user-visible
  changes to it as they land, not at release time.
- `MARKETING_VERSION` and `CURRENT_PROJECT_VERSION` are set once, in
  `Config/Project-App.xcconfig`, never per target.
- The build number increases with every store upload, including TestFlight and internal testing.

## Commits

- Write commit messages in the imperative, describing the change ("Add SVG export"),
  not the activity ("Working on export").
- Before committing:
  - the project builds;
  - unit tests pass;
  - SwiftLint, if installed, reports no new warnings.
- Don't commit secrets, `xcuserdata`, or personal settings such as `.claude/settings.local.json`.

## Exceptions

Standards are defaults, not laws. When this app deliberately differs from them, add
a line under "Exceptions to the standards" in `CLAUDE.md` with the reason and date.
Agents must not "fix" a documented exception.
