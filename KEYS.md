# Key reference

`<Space>` is the leader. Pause after it and a popup lists what follows (mini.clue).
Compiled by reading the keymaps in the source, so a new key may be missing here;
`<leader>fk` searches the live list. Neovim's own LSP keys also work: `grn` rename,
`gra` code action, `grr` references, `gri` implementation, `gO` symbols, `K` hover.

Some keys exist only when their feature is on (`:Env`): `<leader>p` python, `<leader>4` 42,
`<leader>9` ai, `<leader>e` explain (Wtf), and `<leader>tm` markdown. Git and marks keys are
always available.

## `<leader>a` Whole buffer

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>aa` | n | Select the whole buffer | `lua/config/keymaps.lua` |
| `<leader>ay` | n | Copy the whole buffer | `lua/config/keymaps.lua` |
| `<leader>ax` | n | Cut the whole buffer | `lua/config/keymaps.lua` |

## `<leader>b` Buffers

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>bn` | n | Next buffer | `lua/config/keymaps.lua` |
| `<leader>bp` | n | Previous buffer | `lua/config/keymaps.lua` |
| `<leader>bb` | n | Buffers | `lua/plugins/picker.lua` |
| `<leader>bd` | n | Delete buffer | `lua/plugins/picker.lua` |
| `<leader>bo` | n | Delete other buffers | `lua/plugins/picker.lua` |

## `<leader>c` Code

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>cf` | n/x | Format buffer or selection | `lua/plugins/format.lua` |
| `<leader>ca` | n | Code action | `lua/config/lsp.lua` |
| `<leader>cr` | n | Rename symbol | `lua/config/lsp.lua` |
| `<leader>cd` | n | Diagnostics on this line | `lua/config/lsp.lua` |
| `<leader>ck` | n | Signature help | `lua/config/lsp.lua` |

## `<leader>e` Explain (Wtf, feature `ai`)

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>ea` | x | Wtf: ask about the selected code | `lua/plugins/explain.lua` |
| `<leader>eo` | n | Wtf: open the conversation at the cursor | `lua/plugins/explain.lua` |
| `<leader>el` | n | Wtf: list conversations (`file`, `project`, `all`) | `lua/plugins/explain.lua` |

## `<leader>f` Find and files

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>fe` | n | File tree | `lua/plugins/files.lua` |
| `<leader>ff` | n | Find files | `lua/plugins/picker.lua` |
| `<leader>fg` | n | Grep the project | `lua/plugins/picker.lua` |
| `<leader>fw` | n/x | Grep the word under the cursor | `lua/plugins/picker.lua` |
| `<leader>fr` | n | Recent files | `lua/plugins/picker.lua` |
| `<leader>fh` | n | Help tags | `lua/plugins/picker.lua` |
| `<leader>fk` | n | Keymaps | `lua/plugins/picker.lua` |
| `<leader>fc` | n | Config files | `lua/plugins/picker.lua` |
| `<leader>ft` | n | TODO comments | `lua/plugins/picker.lua` |
| `<leader>fz` | n | Zoxide directory: cd and open Oil (needs zoxide) | `lua/plugins/picker.lua` |

## `<leader>g` Git

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>gh` | n | Preview hunk | `lua/plugins/git.lua` |
| `<leader>gB` | n | Blame line | `lua/plugins/git.lua` |

## `<leader>h` File marks (finlfile)

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<C-e>` / `<leader>he` | n | Open the finlfile quick menu | `lua/plugins/finlfile.lua` |
| `<C-n>` / `<leader>hn` | n | Next file in the list | `lua/plugins/finlfile.lua` |
| `<C-p>` / `<leader>hp` | n | Previous file in the list | `lua/plugins/finlfile.lua` |
| `<leader>ha` | n | Add or update the current file in the list | `lua/plugins/finlfile.lua` |
| `<leader>hr` | n | Remove the current file from the list | `lua/plugins/finlfile.lua` |
| `<leader>hc` | n | Clear the list | `lua/plugins/finlfile.lua` |
| `<leader>h1`–`<leader>h4` | n | Jump to file 1–4 | `lua/plugins/finlfile.lua` |

## `<leader>m` Marks

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>ma` | n | Mark or update the current file at the cursor | `lua/plugins/marks.lua` |
| `<leader>m1`–`<leader>m9` | n | Jump to mark 1–9 | `lua/plugins/marks.lua` |
| `<leader>mn` | n | Next mark | `lua/plugins/marks.lua` |
| `<leader>mp` | n | Previous mark | `lua/plugins/marks.lua` |
| `<leader>mc` | n | Clear all marks | `lua/plugins/marks.lua` |

## `<leader>p` Python

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>pk` | n | Python documentation | `after/plugin/pydoc.lua` |
| `<leader>pK` | n | Python documentation (vertical) | `after/plugin/pydoc.lua` |
| `<leader>p…` | n | uv commands: run file/selection/function, venv, init, add, remove, sync | `lua/plugins/uv.lua` |

## `<leader>q` Problems

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>qq` | n | Workspace diagnostics | `lua/plugins/picker.lua` |
| `<leader>qb` | n | Buffer diagnostics | `lua/plugins/picker.lua` |
| `<leader>qs` | n | Symbols in this file | `lua/plugins/picker.lua` |
| `<leader>ql` | n | Symbols in the workspace | `lua/plugins/picker.lua` |
| `<leader>qf` | n | Quickfix list | `lua/plugins/picker.lua` |

## `<leader>r` Run

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>r` | n/x | Run selection or buffer | `after/plugin/run.lua` |

## `<leader>t` Toggles

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>tw` | n | Toggle wrap | `lua/config/keymaps.lua` |
| `<leader>ts` | n | Toggle spell | `lua/config/keymaps.lua` |
| `<leader>tn` | n | Toggle relative numbers | `lua/config/keymaps.lua` |
| `<leader>td` | n | Toggle diagnostics | `lua/config/keymaps.lua` |
| `<leader>ta` | n | Toggle diagnostics and completion | `lua/plugins/completion.lua` |
| `<leader>tl` | n | Toggle whitespace characters | `lua/config/keymaps.lua` |
| `<leader>ti` | n | Toggle inlay hints | `lua/config/keymaps.lua` |
| `<leader>tm` | n | Toggle Markdown rendering | `lua/plugins/markdown.lua` |
| `<leader>tc` | n | Toggle code context | `lua/plugins/treesitter-context.lua` |

## `<leader>u` Undo

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>uu` | n | Undo tree | `lua/plugins/undotree.lua` |

## `<leader>w` Windows

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>wv` | n | Split vertically | `lua/config/keymaps.lua` |
| `<leader>ws` | n | Split horizontally | `lua/config/keymaps.lua` |
| `<leader>wc` | n | Close window | `lua/config/keymaps.lua` |
| `<leader>we` | n | Equalize windows | `lua/config/keymaps.lua` |
| `<leader>wo` | n | Keep only this window | `lua/config/keymaps.lua` |
| `<leader>wm` | n | Toggle window maximize | `lua/config/keymaps.lua` |

## `<leader>x` Terminal

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>xh` | n | Horizontal terminal | `lua/config/terminal.lua` |
| `<leader>xv` | n | Vertical terminal | `lua/config/terminal.lua` |
| `<leader>xf` | n | Floating terminal | `lua/config/terminal.lua` |
| `<leader>xt` | n | Terminal tab | `lua/config/terminal.lua` |

## `<leader>z` Zen

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>z` | n | Toggle Zen Mode | `after/plugin/zen.lua` |

## `<leader>4` 42 school

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>4h` | n | Insert the 42 header | `lua/plugins/school42.lua` |
| `<leader>4f` | n | Format to the 42 norm | `lua/plugins/school42.lua` |
| `<leader>4n` | n | Run Norminette | `lua/plugins/school42.lua` |

## `<leader>9` AI (99)

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<leader>9s` | n | 99: search the project | `lua/plugins/ai.lua` |
| `<leader>9v` | x | 99: replace the selection | `lua/plugins/ai.lua` |
| `<leader>9o` | n | 99: reopen a past result | `lua/plugins/ai.lua` |
| `<leader>9m` | n | 99: choose the model | `lua/plugins/ai.lua` |
| `<leader>9a` | n | 99: log in to a provider | `lua/plugins/ai.lua` |
| `<leader>9x` | n | 99: stop requests | `lua/plugins/ai.lua` |
| `<leader>9l` | n | 99: view logs | `lua/plugins/ai.lua` |

## Everything else

| Key | Mode | Does | Defined in |
|---|---|---|---|
| `<CR>` | n | Toggle checkbox | `after/ftplugin/notes.lua` |
| `q` | n | Close Python documentation | `after/plugin/pydoc.lua` |
| `K` | n | Look up the word under the cursor in pydoc | `after/plugin/pydoc.lua` |
| `q` | n | Close window | `lua/config/autocmds.lua` |
| `<Space>` | n/x | Leader | `lua/config/keymaps.lua` |
| `<C-s>` | n/i/x | Write file | `lua/config/keymaps.lua` |
| `jk` | i | Leave insert mode | `lua/config/keymaps.lua` |
| `<leader>s` | n | Save file | `lua/config/keymaps.lua` |
| `<BS>` | n | Alternate buffer | `lua/config/keymaps.lua` |
| `j` | n/x | Down by screen line | `lua/config/keymaps.lua` |
| `k` | n/x | Up by screen line | `lua/config/keymaps.lua` |
| `<` | x | Outdent and keep selection | `lua/config/keymaps.lua` |
| `>` | x | Indent and keep selection | `lua/config/keymaps.lua` |
| `p` | x | Paste without replacing the register | `lua/config/keymaps.lua` |
| `]e` | n | Move line down | `lua/config/keymaps.lua` |
| `[e` | n | Move line up | `lua/config/keymaps.lua` |
| `]e` | x | Move selection down | `lua/config/keymaps.lua` |
| `[e` | x | Move selection up | `lua/config/keymaps.lua` |
| `<Esc>` | n | Clear multicursors and cancel | `lua/config/keymaps.lua` |
| `<Esc><Esc>` | t | Leave terminal mode | `lua/config/keymaps.lua` |
| `<A-h>` | n | Narrower | `lua/config/keymaps.lua` |
| `<A-l>` | n | Wider | `lua/config/keymaps.lua` |
| `<A-j>` | n | Taller | `lua/config/keymaps.lua` |
| `<A-k>` | n | Shorter | `lua/config/keymaps.lua` |
| `<Tab>` | n | Toggle fold | `lua/config/keymaps.lua` |
| `<C-i>` | n | Jump forward | `lua/config/keymaps.lua` |
| `<C-\\>` | n/t | Toggle terminal | `lua/config/terminal.lua` |
| `-` | n | Open the parent directory | `lua/plugins/files.lua` |
| `gs` | n/x/o | Flash jump | `lua/plugins/flash.lua` |
| `gS` | n/x/o | Flash syntax node | `lua/plugins/flash.lua` |
| `r` | o | Flash remote | `lua/plugins/flash.lua` |
| `]h` | n | Next hunk | `lua/plugins/git.lua` |
| `[h` | n | Previous hunk | `lua/plugins/git.lua` |
| `sa` | n/x | Add a surrounding | `lua/plugins/mini.lua` |
| `sd` | n | Delete a surrounding | `lua/plugins/mini.lua` |
| `sr` | n | Replace a surrounding | `lua/plugins/mini.lua` |
| `sf` / `sF` | n/x/o | Find right / left surrounding | `lua/plugins/mini.lua` |
| `sh` | n | Highlight a surrounding | `lua/plugins/mini.lua` |
| `ga` | n/x | Align text | `lua/plugins/mini.lua` |
| `gA` | n/x | Align text with preview | `lua/plugins/mini.lua` |
| `<C-h>` `<C-j>` `<C-k>` `<C-l>` | n/t | Focus left / down / up / right (splits and tmux panes) | `lua/plugins/tmux.lua` |
| `<A-l>` | t | Clear the terminal screen | `lua/plugins/tmux.lua` |
| `<C-j>` `<C-k>` | i/c, menu open | Next / previous completion | `lua/plugins/completion.lua` |
| `<C-l>` | i/c, menu open | Accept completion (in a snippet: next field) | `lua/plugins/completion.lua` |
| `<C-k>` | i, menu closed | Signature help | `lua/plugins/completion.lua` |
| `]t` | n | Next TODO | `lua/plugins/todo-comments.lua` |
| `[t` | n | Previous TODO | `lua/plugins/todo-comments.lua` |
| `[x` | n | Jump to context | `lua/plugins/treesitter-context.lua` |
| `af` | x/o | Around function | `lua/plugins/treesitter.lua` |
| `if` | x/o | Inside function | `lua/plugins/treesitter.lua` |
| `ac` | x/o | Around class | `lua/plugins/treesitter.lua` |
| `ic` | x/o | Inside class | `lua/plugins/treesitter.lua` |
| `]f` | n/x/o | Next function | `lua/plugins/treesitter.lua` |
| `[f` | n/x/o | Previous function | `lua/plugins/treesitter.lua` |
| `zR` | n | Open all folds | `lua/plugins/ufo.lua` |
| `zM` | n | Close all folds | `lua/plugins/ufo.lua` |
| `gd` | n | Go to definition | `lua/config/lsp.lua` |
| `gD` | n | Go to declaration | `lua/config/lsp.lua` |
| `gc / gb` | n/x | Comment lines / blocks | `lua/plugins/comment.lua` |
