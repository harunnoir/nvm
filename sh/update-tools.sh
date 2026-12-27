#!/bin/sh
# update-tools.sh -- reinstall selected standalone helper tools from their latest releases.
# Neovim updates are handled separately by nvim.sh; language tools by env.sh.
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
. "$HERE/tools.sh"

TOOLS='rg fd tree_sitter uv lazygit tmux'
SUMMARY='Update standalone helpers to their latest releases: rg fd tree_sitter uv lazygit tmux.'
selected=''
for arg in "$@"; do
    case $arg in
        -*) parse_flags "$arg" ;;
        *)
            case " $TOOLS " in *" $arg "*) ;; *) die "unknown tool: $arg (one of: $TOOLS)" ;; esac
            selected="$selected $arg"
            ;;
    esac
done
selected=${selected:-$TOOLS}

choose "$selected"
install_chosen
