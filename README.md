# nvim

A small Neovim 0.13+ config. One file per feature, plain tables, nothing generated.
Neovim's own `vim.pack` fetches plugins and pins them in `nvim-pack-lock.json`.

## New machine in two commands

    git clone git@github.com:harunnoir/nvim.git ~/.config/nvim
    nvim                                # first start opens the setup menu

On first start — even with an older Neovim — a setup menu appears instead of an error. Choose
**Run setup** to run the installer inside Neovim: it installs Neovim 0.13+, core tools and plugins,
offers optional LazyGit and tmux, and lets you choose optional features. Restart Neovim when it
finishes. If Neovim is not installed at all yet, run `~/.config/nvim/sh/install.sh` once from a
shell first.

Cloning over SSH needs your key on GitHub first (`ssh -T git@github.com` should greet you).
The first install asks where tools should go (see "Where tools go" below); Enter keeps the defaults.
Later, `:Setup` reopens the menu to run setup again, choose optional features, or show status.

## Features: everything optional is off

The editor core (files, search, Git signs, syntax highlighting, completion) is always on.
Languages and extras are opt-in, one choice per machine:

    sh/env.sh                          # what is on, and what is missing
    sh/env.sh menu                     # toggle features interactively in a terminal
    sh/env.sh enable python web        # turn on and install (shows the plan, then asks)
    sh/env.sh disable web              # turn off; installed tools are left alone
    sh/env.sh remove web               # turn off and uninstall its tools, plugins, parsers
    sh/env.sh prepare rust go          # download now for later, without turning on
    sh/env.sh install                  # install whatever the enabled features are missing

Inside Neovim, `:Env` (or `:Env menu`) opens a feature menu: pick a feature to enable, disable,
prepare, install missing tools, or remove it completely. `:Setup` uses the same menu for
**Choose optional features**. `:Env status`, `:Env enable rust`, and the other commands still open
`sh/env.sh` in a terminal split. Restart Neovim after a change. `-n` shows the plan only; `-y`
does not ask before installing or removing. `sudo` is never used. Languages also build the
Tree-sitter parsers they need automatically after the plugins are fetched; Neovim already bundles
a few, such as Lua and Markdown.

**Removing** a feature disables it and uninstalls the tools, `vim.pack` plugins, and Tree-sitter
parsers that no remaining enabled feature needs. This also cleans up leftovers from a feature
that was disabled earlier. Tools shared with remaining enabled features (for example Node.js when
another feature still uses it) and core tools such as `uv` stay. Plugins are deleted with
`vim.pack.del`, so `nvim-pack-lock.json` is updated; commit that change if the config lives in
Git. Rust in the default shared `~/.cargo` and `~/.rustup` is kept with a warning; only a Rust
toolchain inside the configured language tools folder is removed automatically.

| Feature | Gives you |
|---|---|
| `python` | basedpyright, flake8, autopep8, docformatter, IPython, uv keys, pydoc |
| `rust` | rustup toolchain, rust-analyzer, clippy (about 1 GB) |
| `go` | Go, gopls, gofumpt |
| `web` | JavaScript, TypeScript, HTML, CSS: Node.js, language servers, Biome |
| `c` | clangd, clang-format; asks about a C++23 GCC |
| `42` | 42 header, c_formatter_42, Norminette (turns on `c` too) |
| `lua` | StyLua |
| `shell` | ShellCheck, shfmt, bash language server |
| `solidity` | Foundry, language server, Slither, solc-select |
| `security` | Semgrep, Bandit |
| `ai` | 99, Wtf, opencode and Copilot completion (needs a network to use) |
| `markdown` | rendered headings, tables and checkboxes |
| `notes` | zk and punchlist |
| `beancount` | plain-text accounting |

**At startup** Neovim checks whether setup has finished and for missing tools in the background.
If setup never ran, it opens a first-run menu offering the installer; if Neovim is older than
0.13 it opens the setup menu instead of showing an error. Once setup is complete, startup stays
silent when nothing is missing. Otherwise it offers to install missing tools, shows the plan
first, and can be told never to ask about those tools again (delete
`~/.local/state/nvim/setup-ignored` to undo).

**Before going offline:** run `sh/env.sh prepare ...` (or `enable`) while you have a network, then
open one file of each language to confirm. Tools, plugins and parsers are then local. What it
cannot prepare: your projects' own packages (`uv sync`, `cargo fetch`, `npm install`,
`go mod download`).

**Neovim itself** is separate: `sh/nvim.sh` compares yours with the latest stable release and
offers to install it next to the old one, then prints how to go back.

## Where tools go

Two folders, so a small home session can use a big disk. The first install shows a default for
each and waits; Enter keeps it, or type another full path (`~` works):

    Neovim and its helpers [/home/you/.local]:
    Language tools (servers, formatters, compilers) [/home/you/.local]:

- **Neovim and its helpers**: Neovim, ripgrep, fd, tree-sitter and uv. LazyGit and tmux are
  optional standalone tools offered by `sh/install.sh`.
- **Language tools**: everything `sh/env.sh` installs (clangd, Go, Rust, Node, the formatters, linters).
  The second answer defaults to the first, so Enter twice keeps one folder.

The default is `~/.local`, the usual per-user place on Linux (`~/.local/bin`, `~/.local/share`).
On a 42 machine, type `/goinfre/<you>/nvim-tools` to keep your home small. Your answers are remembered in `~/.local/state/nvim/tools-home`, and Neovim reads the same file,
so it puts both folders on its `PATH` and finds the language tools even if your shell never
exported them. For your shell, `sh/install.sh` prints the `export PATH=...` line to add.

    sh/home.sh                                  # show both folders and their size, or change them
    NVIM_LANG_HOME=/some/path sh/env.sh enable go    # override one run (Neovim reads these too)
    NVIM_TOOLS_HOME=/some/path sh/install.sh

Inside a folder: `bin/` (commands), `share/` (Go, Node, clangd, Neovim), and in the language
folder also `cargo/` and `rustup/` (Rust), `go/` (`gopls`, `gofumpt`), `uv-tools/` and `cache/`
(Python tools). Changing a folder only affects later installs: rerun `sh/install.sh` and
`sh/env.sh install`, then delete the old folder when you like. If `/goinfre` is wiped, rerun
them (Neovim offers to) to restore everything. Plugins and tree-sitter parsers stay in your home on purpose: they
are small and Neovim manages them itself.

## Layout

Every directory Neovim reads is here. Six hold a small working example, and each has a
README that says what the folder is for.

    init.lua               table of contents
    lua/config/            options, autocmds, keymaps, lsp, features, setup and the plugin loader
    lua/plugins/           one file per feature; every file here is loaded
    lsp/                   one file per language server; on when its feature is on and it is installed
    after/ftplugin/        per-filetype indent and column settings (loaded last, so they win)
    after/plugin/          small features not in plugins (run, statusline, zen, pydoc, helptags, highlights)
    spell/                 your spelling dictionary
    extra/                 optional plugins, not loaded; move one into lua/plugins/
    sh/                    installers: install.sh, update-tools.sh, env.sh, nvim.sh, home.sh
    ftdetect/              teach Neovim a new file type (example: *.notes)
    indent/                indent rules for a filetype (example: notes)
    syntax/                regex highlighting for a filetype with no parser (example: notes)
    colors/                your own colorscheme (example: `:colorscheme paper`)
    queries/               treesitter query overrides (example: Lua folds)
    doc/                   your own `:help` pages (example: `:help config`)
    KEYS.md                every key, by group, and the file that defines it

Naming rule: a file is named for the job it does (`files.lua`, `format.lua`, `ai.lua`), not for the
plugin that does it, so you can swap the plugin and keep the file.

## Design and maintenance

- [PHILOSOPHY.md](PHILOSOPHY.md) defines the design principles and Unix-style tradeoffs.
- [AGENTS.md](AGENTS.md) tells automated and AI-assisted contributors how to edit, test, and commit safely.

## Staying stable

- **Neovim:** the config requires 0.13 or newer. Starting an older version opens the setup menu to
  install it instead of an error. New installs take the latest stable release; updating an existing
  install is your call (`sh/nvim.sh`). CI checks the minimum supported version.
- **Standalone helpers:** `sh/update-tools.sh [rg fd tree_sitter uv lazygit tmux]` offers the latest
  releases (no names means all six) and installs into your tools folder, not over system copies.
  `sh/install.sh` also asks separately about installing/updating LazyGit and tmux. Tmux and missing
  libevent/yacc build dependencies are compiled locally; restart the tmux server after upgrading.
- **Plugins are pinned** by `nvim-pack-lock.json`, and nothing updates by itself.
- **Before updating plugins, commit.** If an update breaks something, restore the lockfile with
  `git checkout nvim-pack-lock.json` and check `:help vim.pack.update()` for how to return to
  the locked revisions.
- **A plugin listed in two files is added once.** The loader keeps the first version it sees and
  warns if the second asks for a different one.
- **Run `sh/check.sh`** before pushing; the GitHub workflow runs it on every push.
- **Run `stylua .`** once after installing it (`sh/env.sh enable lua`), then commit. From then on
  `sh/check.sh` keeps the Lua formatted, and `<leader>cf` formats a Lua file the same way.

## Everyday edits

| To...                    | Do this                                                         |
|--------------------------|-----------------------------------------------------------------|
| add a plugin             | create `lua/plugins/<name>.lua` (copy any file there or from `extra/`) and restart |
| remove a plugin          | delete its file, then `:lua vim.pack.del({ 'name' })`           |
| update plugins           | `:lua vim.pack.update()`, review, confirm; commit the lockfile  |
| add a language server    | create `lsp/<name>.lua` (copy any file there)                   |
| add a formatter / linter | `lua/plugins/format.lua` / `lua/plugins/lint.lua`               |
| add a feature            | `lua/config/features.lua`; `tools_for`, `parsers_for`, `plugins_for` in `sh/env.sh` |
| add a leader group name  | the `clues` list in `lua/plugins/mini.lua`                      |

Plugins never update by themselves, so nothing changes until you ask.

## Adding a language

Zig as an example:

1. **`sh/tools.sh`**: `describe`, `install_zls`, and `uninstall_zls` functions.
2. **`sh/env.sh`**: add `zig` to `NAMES`, plus `zig)` lines in `tools_for`, `parsers_for`, and `plugins_for` (if needed).
3. **`lsp/zls.lua`**: copy `lsp/gopls.lua`.
4. **`lua/config/features.lua`**: `zig = { 'zls' }` in `M.servers`.
5. If needed: `use('zig', ...)` in `lua/plugins/format.lua`, and `after/ftplugin/zig.lua`.

## Troubleshooting

| Symptom | Look here |
|---|---|
| A language has no completion or errors | `sh/env.sh status`, then `:checkhealth vim.lsp` in that file; restart Neovim after installing a server |
| Formatter does nothing | `:ConformInfo` shows which formatter ran and why not |
| A plugin fails to load at startup | the red message names the file in `lua/plugins/`; for a half-cloned plugin delete its folder in `~/.local/share/nvim/site/pack/core/opt/` and restart |
| Colors or icons look wrong | the terminal font must be a Nerd Font |
| Messages or `:` look odd after an update | the command line is Neovim's classic one; `extra/cmdline.lua` (floating command line) is off because it uses the private `vim._core.ui2` |
| A key does nothing | `:verbose map <key>` says who owns it |

## What each language gets

Each row applies only when its feature is on.

| Language   | Server (lsp/)              | Format (`<leader>cf`)      | Lint                     | Run (`<leader>r`)          |
|------------|----------------------------|----------------------------|--------------------------|----------------------------|
| C          | clangd                     | c_formatter_42             | clang-tidy, Norminette   | cc                         |
| C++        | clangd                     | clang-format (tabs, 4)     | clang-tidy               | g++-latest -std=c++23, else c++ |
| Python     | basedpyright               | autopep8, docformatter     | flake8                   | python3                    |
| Go         | gopls                      | gofumpt                    | gopls                    | go run                     |
| Rust       | rust-analyzer              | rustfmt (via the server)   | clippy (via the server)  | rustc                      |
| JS / TS    | typescript-language-server | Biome                      | Biome                    | node (TS needs Node 22.18+)|
| HTML / CSS | vscode html / css servers  | server (HTML), Biome (CSS) | Biome (CSS)              | not run from the editor    |
| Shell      | bash-language-server       | shfmt                      | shellcheck               | sh                         |
| Solidity   | Nomic Foundation server    | forge fmt                  | Slither (run by hand)    | not run from the editor    |

### C++23

The system compiler on a 42 machine is old (GCC 12) and cannot be updated without root. `sh/env.sh enable c`
asks whether to install a current GCC into your language folder (about 1 GB, through micromamba);
it never installs it unless you say yes (`CXX23=1 sh/env.sh enable c -y` says yes for you). It adds two
commands, `g++-latest` and `gcc-latest`, and leaves the system compiler alone. Programs built
with them find their own newer libstdc++ through an rpath the commands add.

- `<leader>r` on a C++ buffer then compiles with `g++-latest -std=c++23`.
- In your own projects, compile with `g++-latest -std=c++23` (in a Makefile: `CXX = g++-latest`), and put
  this in the project's `.clangd` so the editor agrees (Neovim already lets clangd query that compiler):

        CompileFlags:
          Compiler: g++-latest
          Add: [-std=c++23]

- 42 modules (`cpp00` to `cpp09`) must stay on `-std=c++98`: keep `-std=c++98` in their `.clangd`.

A tool that is not installed just switches its part off; `sh/env.sh status` lists what is missing.
A project's own `.clang-format` or `biome.json` always overrides the defaults here.

## Git, AI, marks, surround and align

- **Git:** Lazygit is the optional standalone Git UI; `sh/install.sh` asks whether to install it.
  Run `lazygit` from a shell for staging, commits, branches, history, stashes and more. Gitsigns
  gives Neovim inline changes, hunk navigation/preview (`[h`, `]h`, `<leader>gh`) and blame
  (`<leader>gB`).
- **DiffBandit (testing):** `:DiffBandit orig` compares the current buffer with disk;
  `:DiffBandit git` opens a side-by-side working-tree review, with Ghostty/Kitty ribbons when
  supported. It adds no keymaps and has Git workflow subcommands too; keep using Lazygit for those.
- **99** (feature `ai`, `<leader>9`): `sh/env.sh enable ai` installs `opencode`, then `:AiLogin` signs in (pick GitHub Copilot).
  The first `<leader>9s` asks which model to use; `:AiModel` changes it later. `s` search, `v` (visual)
  rewrites the selection, `o` open, `x` stop, `l` logs. 99 writes into `tmp/`, which is ignored globally.
- **Wtf** (feature `ai`, `<leader>e`): asks an AI tutor about the selected code and keeps the
  conversation attached to that code across edits and restarts. `<leader>ea` (visual) asks,
  `<leader>eo` opens the conversation at the cursor, `<leader>el` lists conversations
  (`file`, `project`, `all`). Commands: `:WtfAsk`, `:WtfOpen`, `:WtfList`, `:WtfArchive`,
  `:WtfDelete`. Reads `OPENAI_API_KEY` by default; set `provider = 'ollama'` or `'copilot'` in
  `lua/plugins/explain.lua` for other providers. `:help wtf` documents the window keys,
  providers, and storage (`~/.local/share/nvim/wtf`).
- **Surround** (mini.surround, default keys): `saiw"` wraps a word, Visual-select then `sa"` wraps
  the selection, `sd"` deletes quotes, and `sr"'` changes double quotes to single quotes. `sf` / `sF`
  find a surrounding to the right / left; `sh` highlights one. Flash moved to `gs` / `gS` so the
  `s`-prefixed surround keys are free.
- **Align** (mini.align): `ga` aligns a motion or selection, `gA` shows a live preview; for example
  `vipga=` aligns the paragraph around `=`.
- **Zoxide** (optional): `<leader>fz` opens a zoxide directory picker; choosing a directory changes
  Neovim's working directory and opens Oil there. Without `zoxide` on `PATH` the key is not created.
- **Marks:** `<leader>ma` marks or updates the current file at the cursor, `<leader>m1`–`<leader>m9`
  jump to a mark, `<leader>mn`/`<leader>mp` cycle through marks, and `<leader>mc` clears them.
  Marks are saved in `~/.local/share/nvim/marks.json`.
- **Finlfile:** harpoon-style file marks (finlfile.nvim). Fast keys: `<C-e>` opens the quick menu
  (edit/reorder lines, `<CR>` jumps) and `<C-n>`/`<C-p>` cycle next/previous. The `<leader>h` group
  has everything: `<leader>ha` add the current file at the cursor, `<leader>hr` remove it,
  `<leader>hc` clear, `<leader>he` menu, `<leader>hn`/`<leader>hp` next/previous, and
  `<leader>h1`–`<leader>h4` jump to file 1–4. Lists are saved per project directory under
  `~/.local/share/nvim/finlfile/`.

## tmux

`Ctrl-h/j/k/l` moves through Neovim splits and tmux panes as one grid, from normal and
terminal mode. Neovim needs tmux to forward the keys, so put this in `~/.tmux.conf`:

    set -sg escape-time 10
    set -g focus-events on

    is_vim="ps -o state= -o comm= -t '#{pane_tty}' | grep -iqE '^[^TXZ ]+ +(\S+/)?g?\.?(view|l?n?vim?x?|fzf)(diff)?(-wrapped)?$'"
    bind -n C-h if-shell "$is_vim" 'send-keys C-h' 'select-pane -L'
    bind -n C-j if-shell "$is_vim" 'send-keys C-j' 'select-pane -D'
    bind -n C-k if-shell "$is_vim" 'send-keys C-k' 'select-pane -U'
    bind -n C-l if-shell "$is_vim" 'send-keys C-l' 'select-pane -R'
    bind C-l send-keys C-l       # prefix + Ctrl-l clears a shell outside Neovim

For DiffBandit’s Ghostty/Kitty connector ribbons inside tmux, use tmux 3.3 or newer and add:

    set -g allow-passthrough on
    set -as terminal-features ',xterm-ghostty:RGB'  # use xterm-kitty:RGB in Kitty

Reload the config and reattach. After upgrading tmux, close sessions you need to preserve and
restart the server; a running server keeps using its old binary.

In a Neovim terminal, `fzf`, `lazygit` and a nested `nvim` receive these keys themselves, and
`Alt-l` clears the screen. `Tab` folds, and inside tmux it is usually the same key as `Ctrl-i`
(jump forward), so `Ctrl-i` folds there too. Over `ssh` from a Neovim terminal the outer Neovim takes the keys.

## Themes

limei (default), grvmt, gruvbox-material and farout. `:Theme` opens the picker, `:Theme <name>` picks one
directly, and the choice is remembered.

## Keys

`<Space>` is the leader; pause after it for the list. Groups: `a` whole buffer,
`b` buffers, `c` code, `e` explain (Wtf), `f` find, `g` git, `h` file marks, `m` marks, `p` python (uv), `q` problems, `r` run (selection or
buffer), `s` save (`<C-s>` saves too, in any mode), `t` toggles, `u` undo, `w` windows, `x` terminal, `4` 42 school, `9` AI (99). `<leader>ta` switches diagnostics and
completion off and on together; `<leader>ti` shows inferred types inline. Every key is listed in
`KEYS.md`. Neovim's own LSP keys still work (`grn`, `gra`, `grr`, `K`, `gO`).

## Rules this config follows

- A file does one thing; a plugin's keys live in its own file.
- Prefer what Neovim ships (commenting, LSP defaults, the undo tree) to a plugin.
- External tools do the work (rg, fd, formatters, linters); Neovim only calls them.
- A missing tool means that feature is off, never an error on every keystroke.
- Format with `stylua .` (settings in `.stylua.toml`).
