# project-name

> One sentence: what the project is and who it is for.

This repository was created from [bombfork/project-template](https://github.com/bombfork/project-template). Until [TEMPLATE.md](TEMPLATE.md) is deleted, its setup is not finished: follow the list there, then replace this file.

## Development

Tools and tasks are managed by [mise](https://mise.jdx.dev):

```bash
mise install          # tools, and the git hooks
mise run ci           # lint, build, test: what CI runs
mise run commits:check   # the commits of the branch follow Conventional Commits
mise run commits:test    # each of them passes ci on its own
```

Pull requests are merged by rebase: every commit lands on `main` as is, follows [Conventional Commits](https://www.conventionalcommits.org) and passes `mise run ci` on its own.

## Automation

| | Tool | Files |
|---|---|---|
| Releases | [releaser](https://github.com/bombfork/releaser) | `.github/releaser.yaml`, `.github/workflows/releaser.yml` |
| Dependency updates | [updater](https://github.com/bombfork/updater) | `.github/updater.yaml`, `.github/workflows/updater.yml` |
| Notifications | [notifier](https://github.com/bombfork/notifier) | steps written by the two tools in `releaser.yml` (the `notify` block of `.github/releaser.yaml`) and in `updater.yml` |
