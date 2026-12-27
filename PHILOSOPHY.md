# Configuration Philosophy

This Neovim configuration follows Unix principles and keeps the editor predictable,
maintainable, and easy to recover.

## Do one thing well

- A module owns one feature or subsystem.
- `lua/plugins/<name>.lua` describes one plugin or tightly related plugin set.
- `lua/config/<name>.lua` owns core behavior such as options, keymaps, LSP, or loading.
- Per-file-type behavior belongs in `after/ftplugin/`.
- Installer behavior belongs in `sh/`.

A file should be small enough to understand, edit, and remove without a search across the
whole repository. Prefer a clear function or configuration section over abstractions used
only once.

## Plain data over machinery

- Plugin entries are plain tables.
- Features are opt-in and represented by a single remembered name.
- External tools are discovered by executable or API, not hard-coded into the editor.
- Avoid generated source files, hidden state in Lua, or startup-time downloads.
- `nvim-pack-lock.json` is the only expected generated plugin state; commit it for reproducibility.

## Stable core, optional features

- Files, search, syntax, completion, Git signs, and basic editing are always available.
- Languages and large tools are enabled explicitly through `sh/env.sh` or `:Env`.
- Missing optional tools disable that feature quietly; they must not produce startup errors.
- Enabling a feature may install tools, but must not replace system tools or require `sudo`.

## Explicit behavior

- Keymaps are documented in `KEYS.md` and grouped by purpose.
- Plugins define their own keymaps next to their setup.
- Formatting is on demand unless a file explicitly defines another behavior.
- Linting runs on meaningful events, not on every keystroke.
- External commands should provide useful errors and preserve normal user cancellation.

## Small, recoverable changes

- Preserve the user's work: no automatic saving, overwriting, or destructive setup.
- Create missing directories before writing.
- Keep the default behavior reversible.
- Optional tools stay in per-user folders and are not installed globally.
- `/goinfre` may be used for large or session-specific tool storage on 42 machines.

## Compatibility and validation

- The supported baseline is Neovim 0.13+.
- Shell code is POSIX `sh` unless a feature genuinely requires another shell.
- Lua in this repository should load cleanly in headless Neovim.
- Every change must pass `sh/check.sh` where applicable.
- Feature behavior should be tested with and without its tools or plugins installed.

## When in doubt

Prefer the simpler implementation that is visible in the file. Remove a dependency if the
same behavior can be implemented with Neovim or POSIX shell primitives. Avoid cleverness
that makes startup, debugging, or later changes harder.
