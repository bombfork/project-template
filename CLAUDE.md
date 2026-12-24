# CLAUDE.md

## Purpose

Replace this section: what the project is, what it replaces, its shape.

If `TEMPLATE.md` still exists at the root, the repository was created from `bombfork/project-template` and its setup is not finished. Follow that file before anything else, then delete it and this paragraph. In `bombfork/project-template` itself, `TEMPLATE.md` stays, and its last section says how the template is maintained.

## Status

Replace this section: what works end to end, the packages or modules and what each is for, what is not there yet.

## Automation

The project uses the three bombfork tools, as every bombfork project does. Do not replace them with a script or a third-party action; a gap is fixed in the tool.

- **releaser** (`.github/releaser.yaml`, `.github/workflows/releaser.yml`): pending-release pull request and changelog from the commits, release on merge. The workflow is generated: do not edit it, run `releaser generate` again.
- **updater** (`.github/updater.yaml`, `.github/workflows/updater.yml`): weekly dependency pull requests, `deps(<scope>)` commits. The workflow belongs to the repository and can be edited.
- **notifier**: the two tools write its steps themselves. releaser announces a published release and a failed run, from the `notify` block of `.github/releaser.yaml`; updater announces the pull requests it opened and its failures, from `updater generate --discord-webhook-secret`. The announcements come after the work and never stop it. Any other notification from a workflow is one more step using the `bombfork/notifier` action.

## Conventions

- Use `mise run <task>` (`lint`, `build`, `test`, `ci`), not direct tool invocations.
- `main` only takes pull requests, merged by rebase: every commit lands on `main` as is. Each commit follows Conventional Commits and passes `mise run ci` on its own. CI enforces both on pull requests; locally, `mise run commits:check` and `mise run commits:test`.
- Commit types are the standard Conventional Commits ones plus `deps` for dependency updates; the list lives in `scripts/check-commit-message.sh`, used by both the hook and CI.
- Tool versions are locked in `mise.lock`, which updater keeps up to date through its own pull requests (`deps(mise)`). Do not run `mise up` or `mise lock --bump` by hand in a change about something else. After adding a tool to `mise.toml`, run `mise lock` and commit the lock file.
- Git hooks are defined in `hk.pkl` and installed by `mise install` (or `mise run hooks:install`): `pre-commit` runs the linters on staged files, `commit-msg` checks Conventional Commits. The hk version is pinned in both `mise.toml` and `hk.pkl`; bump them together.
- Workflows pin every `uses:` to a commit SHA with the tag in a trailing comment.
- The repository settings on GitHub (merge by rebase, ruleset of `.github/ruleset.json`) are applied by `mise run repo:setup`. Change the ruleset in that file and run the task again, not in the web interface.
