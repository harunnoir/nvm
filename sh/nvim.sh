#!/bin/sh
# nvim.sh -- compare the installed Neovim with the latest stable release and offer to
# update. Kept apart from env.sh on purpose. Never overwrites an install: each version
# gets its own folder, and only the `nvim` link in your tools folder moves.
#   -n  only report      -y  update without asking
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
. "$HERE/tools.sh"

SUMMARY='Check for a newer stable Neovim and offer to install it.'
parse_flags "$@"

latest=$(curl -fsSIL -o /dev/null -w '%{url_effective}' https://github.com/neovim/neovim/releases/latest 2>/dev/null |
    sed -n 's#.*/releases/tag/##p')
# The page redirects to the current stable release tag.
case $latest in v[0-9]*) ;; *) die 'could not find the latest release (offline?)' ;; esac

current=''
has nvim && current=$(nvim --version | sed -n '1s/^NVIM \(v[^ ]*\).*/\1/p')
say "Installed: ${current:-none}${current:+ ($(command -v nvim))}"
say "Latest stable: $latest"

# newer A B -- true when version A is above version B (development suffixes ignored).
newer() {
    a=${1#v} b=${2#v}
    a=${a%%-*} b=${b%%-*}
    [ "$a" != "$b" ] && [ "$(printf '%s\n%s\n' "$a" "$b" | sort -t. -k1,1n -k2,2n -k3,3n | tail -n 1)" = "$a" ]
}

if [ -n "$current" ]; then
    if [ "$current" = "$latest" ]; then say 'Up to date.'; exit 0; fi
    case $current in
        *-*) if ! newer "$latest" "$current" && [ "${current%%-*}" != "$latest" ]; then
            say 'You run a development build ahead of stable. Nothing to do.'
            exit 0
        fi ;;
        *) newer "$latest" "$current" || { say 'Yours is newer than stable. Nothing to do.'; exit 0; } ;;
    esac
fi

case $OS-$CPU in
    linux-x86_64) asset=nvim-linux-x86_64 ;;
    linux-arm64) asset=nvim-linux-arm64 ;;
    macos-x86_64) asset=nvim-macos-x86_64 ;;
    macos-arm64) asset=nvim-macos-arm64 ;;
esac
say "Would install $latest into $CORE_SHARE/neovim-$latest and point $CORE_BIN/nvim at it."
if [ -e "$CORE_BIN/nvim" ] && [ ! -L "$CORE_BIN/nvim" ]; then
    die "$CORE_BIN/nvim is a real file, not a link: move it yourself first"
fi
[ "$DRY_RUN" = 1 ] && exit 0
ask "Install $latest?" || exit 0

previous=$(readlink "$CORE_BIN/nvim" 2>/dev/null)
SHARE=$CORE_SHARE BIN=$CORE_BIN
install_tree "https://github.com/neovim/neovim/releases/download/$latest/$asset.tar.gz" "neovim-$latest" bin/nvim ||
    die 'the download failed; nothing changed'
say "Done: $("$CORE_BIN/nvim" --version | head -n 1)"
[ -n "$previous" ] && say "To go back:  ln -sf '$previous' '$CORE_BIN/nvim'"
[ "$(command -v nvim)" = "$CORE_BIN/nvim" ] || say "Your shell finds another nvim first. Put $CORE_BIN at the front of PATH."
