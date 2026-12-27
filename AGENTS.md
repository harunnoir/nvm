# Agent Guide

This file applies to every automated or AI-assisted change in this repository.

## Goal

Keep this Neovim configuration small, predictable, recoverable, and easy to understand.
Read `PHILOSOPHY.md` before making structural decisions.

## Repository rules

- Edit the existing file responsible for a feature; do not add a second implementation nearby.
- Keep plugin-specific setup inside `lua/plugins/<feature>.lua`.
- Keep core behavior inside `lua/config/<area>.lua`.
- Keep filetype behavior in `after/ftplugin/<filetype>.lua`.
- Keep shell installers and status scripts in `sh/` using POSIX `sh` syntax.
- Do not run `sudo`, modify system packages, or change system configuration.
- Do not install optional tools unless the task explicitly requires it or uses the normal
  `sh/env.sh` workflow.
- Do not commit secrets, browser profiles, caches, undo state, or local machine paths.

## Naming and structure

- Name files after the behavior or subsystem, not the implementation plugin.
- Add comments only for intent, constraints, or non-obvious interactions.
- Avoid large wrappers, unrelated helper modules, or generated Lua.
- Preserve existing keymap groups and documented prefixes.
- Update `KEYS.md` when adding or changing user-facing keymaps.
- Update `README.md` when adding or changing features or installer behavior.

## Lua changes

- Require Neovim 0.13 APIs; do not add compatibility code for unsupported versions.
- Return plugin tables from `lua/plugins/*.lua`.
- Wrap optional setup in `pcall` or feature checks where missing plugins/tools are expected.
- Use `vim.api`, `vim.fn`, `vim.fs`, `vim.lsp`, and `vim.treesitter` APIs consistently.
- Create directories before writing persistent state.
- Guard UI callbacks and asynchronous jobs so cancellation and missing executables are safe.
- Do not use `vim.notify` for normal startup silence; startup checks are expected to be quiet.

## Shell changes

- Source `sh/lib.sh` and `sh/tools.sh` when installer behavior is shared.
- Keep `sh/env.sh` as the feature-tool map and keep `sh/tools.sh` as tool installation/detection.
- Detect optional tools before enabling behavior.
- Never add hidden network fetches to editor startup.
- Keep `-n`, `-y`, cancellation, and missing-terminal behavior working.
- Do not expose internal names such as `parser_cpp` in user-facing startup menus.

## Testing

Before committing:

1. Run `sh/check.sh`.
2. Run `for f in sh/*.sh; do sh -n "$f" || exit 1; done`.
3. Run headless Neovim startup and verify no `config_plugin_errors` flag is set.
4. Test any changed feature with its tool enabled and disabled when applicable.
5. Run `git diff --check` and inspect the final diff.

Examples:

```sh
sh/check.sh
NVIM_INSTALL=1 nvim --headless '+lua vim.cmd(vim.g.config_plugin_errors and "cquit" or "qall")'
sh/env.sh check
sh/env.sh status
```

## Git and publishing

- Inspect `git status` before committing.
- Stage only repository source/configuration files.
- Write one specific commit describing the change.
- Push the current branch to the intended remote explicitly.
- Never force-push, amend shared commits, or overwrite user changes.

## Completion

Do not claim plugins or scripts are tested unless the relevant command has actually run.
For optional tools that are absent, report the skip clearly rather than treating it as success.
