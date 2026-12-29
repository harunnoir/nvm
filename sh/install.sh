#!/bin/sh
# install.sh -- the bare minimum for this config to work. Run it first.
# It shows what it will do, asks before doing it, and never uses root.
# Language tools are separate and optional: sh/env.sh.
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
. "$HERE/tools.sh"

SUMMARY='Install latest stable Neovim and core tools; offer optional latest LazyGit, tmux, and features.'
parse_flags "$@"

if [ "$DRY_RUN" != 1 ]; then
    mkdir -p "$STATE"
    status=''
    [ -f "$SETUP_FILE" ] && status=$(sed -n 1p "$SETUP_FILE")
    [ "$status" = 'done' ] || printf 'running\n' >"$SETUP_FILE"
fi

say '1/5  System requirements (I only check these: they need your package manager)'
lacking=''
for cmd in git tar gzip; do has "$cmd" || lacking="$lacking $cmd"; done
has curl || has wget || lacking="$lacking curl"
has cc || has gcc || has clang || lacking="$lacking a-C-compiler"
if [ -n "$lacking" ]; then
    warn "missing:$lacking"
    say "  Install them (for example: sudo apt install git curl build-essential), then run this again."
    [ "$DRY_RUN" = 1 ] || exit 1
else
    say '  all present'
fi

say '2/5  Tools'
choose "$(missing nvim rg fd tree_sitter uv)"
install_chosen
for tool in lazygit tmux; do
    case $tool in
        lazygit) label='LazyGit, standalone Git UI' ;;
        tmux) label='tmux, terminal multiplexer' ;;
    esac
    if [ "$DRY_RUN" = 1 ]; then
        say "  would ask whether to install/update $label to the latest version"
    elif ask "Install/update $label to the latest version?"; then
        CHOSEN=$tool
        install_chosen
    else
        say "  skipped $label"
    fi
done
if ! nvim_ok; then
    warn 'Neovim 0.13 or newer is not installed.'
    say '  Install it yourself (https://github.com/neovim/neovim/blob/master/INSTALL.md)'
    say '  or run this script again and answer yes when it offers Neovim.'
    [ "$DRY_RUN" = 1 ] || exit 1
fi

CONFIG=${XDG_CONFIG_HOME:-$HOME/.config}/nvim
say "3/5  Config location ($CONFIG)"
here=$(cd "$ROOT" && pwd -P)
there=$(cd "$CONFIG" 2>/dev/null && pwd -P)
if [ "$here" = "$there" ]; then
    say '  already in place'
elif [ "$DRY_RUN" = 1 ]; then
    say "  would link $ROOT -> $CONFIG (an existing one is renamed, not deleted)"
elif ask "  Link $ROOT to $CONFIG?"; then
    mkdir -p "$(dirname "$CONFIG")"
    if [ -e "$CONFIG" ] || [ -L "$CONFIG" ]; then mv "$CONFIG" "$CONFIG.bak.$(date +%Y%m%d%H%M%S)"; fi
    ln -s "$ROOT" "$CONFIG"
    say '  linked'
else
    say '  skipped; plugins need the config at that path'
fi

say '4/5  Plugins (Neovim fetches them itself and pins them in nvim-pack-lock.json)'
there=$(cd "$CONFIG" 2>/dev/null && pwd -P)
if [ "$DRY_RUN" = 1 ]; then
    say '  would run: nvim --headless +qa'
elif [ "$here" != "$there" ]; then
    say '  skipped: config not in place'
elif ask '  Fetch the plugins now?'; then
    NVIM_INSTALL=1 nvim --headless "+lua vim.cmd(vim.g.config_plugin_errors and 'cquit' or 'qall')" ||
        die 'some plugins failed (see the messages above). Fix them, then run this again.'
fi

say '5/5  Optional features'
if [ "$DRY_RUN" = 1 ]; then
    say '  would ask whether to choose optional features now'
elif [ -t 0 ] && ask '  Choose optional features now?'; then
    sh "$HERE/env.sh" menu || warn 'optional feature setup did not finish'
else
    say '  skipped; turn features on later from Neovim with :Setup or sh/env.sh enable python'
fi

path_dirs=''
add_path() {
    case ":$path_dirs:" in *":$1:"*) ;; *) path_dirs=${path_dirs:+$path_dirs:}$1 ;; esac
}
add_path "$LANG_BIN"
add_path "$GOPATH/bin"
add_path "$CARGO_HOME/bin"
add_path "$CORE_BIN"
say "Neovim finds its tools by itself. To use them in your shell, add this to your shell profile (for example ~/.bashrc or ~/.zshrc):"
say "  export PATH=\"$path_dirs:\$PATH\""
if [ "$DRY_RUN" != 1 ]; then
    printf 'done\n' >"$SETUP_FILE"
fi
say 'Done. sh/env.sh status shows features and missing tools.'
