#!/bin/sh
# env.sh -- optional features and the tools they need. No root; asks before installing.
#   status              what is on, and which tools are missing
#   enable  NAME...     turn features on and install what they need
#   disable NAME...     turn features off (installed tools are left alone)
#   remove  NAME...     turn features off and uninstall their tools, plugins, parsers
#   prepare NAME...     download everything now, without turning anything on (offline prep)
#   install             install whatever the enabled features are missing
#   menu                choose features interactively (also used by :Setup)
#   list                tab-separated features for the in-editor menu
# Names: run `sh/env.sh status`. -y does not ask, -n only shows the plan.
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
. "$HERE/tools.sh"

SUMMARY='env.sh status|enable|disable|remove|prepare|install|menu|list [NAME...]'
FEATURES_FILE=$STATE/features
NVIM_SITE=${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site
PACK_LOCK=${XDG_CONFIG_HOME:-$HOME/.config}/nvim/nvim-pack-lock.json
NAMES='python rust go web c 42 lua shell solidity security ai markdown notes beancount'

# Needed by the editor itself, then helpers that only add convenience.
ESSENTIAL='rg fd'
HELPERS='tree_sitter'

# One line per feature: the non-parser tools it installs.
tools_for() {
    case $1 in
        python) echo 'uv basedpyright flake8 autopep8 docformatter ipython ptpython' ;;
        rust) echo 'rust' ;;
        go) echo 'go gopls gofumpt' ;;
        web) echo 'node typescript_language_server vscode_langservers biome' ;;
        c) echo 'uv clangd clang_format' ;;
        42) echo 'uv norminette c_formatter_42' ;;
        lua) echo 'stylua' ;;
        shell) echo 'node shellcheck shfmt bash_language_server' ;;
        solidity) echo 'node uv foundry solidity_language_server slither solc_select' ;;
        security) echo 'uv semgrep bandit' ;;
        ai) echo 'node opencode' ;; # Copilot runs on Node
        notes) echo 'zk' ;;
        markdown | beancount) echo '' ;; # plugins only (beancount gets its parser below)
    esac
}

# Tree-sitter parsers each feature needs. Neovim bundles lua, markdown, vim,
# vimdoc, query and c; the ones listed here are compiled locally.
parsers_for() {
    case $1 in
        python) echo 'python' ;;
        rust) echo 'rust toml' ;;
        go) echo 'go gomod' ;;
        web) echo 'javascript typescript tsx json html css' ;;
        c | 42) echo 'cpp make' ;;
        shell) echo 'bash' ;;
        solidity) echo 'solidity' ;;
        beancount) echo 'beancount' ;;
    esac
}

# vim.pack plugin names each feature adds (see lua/plugins/).
plugins_for() {
    case $1 in
        python) echo 'uv.nvim' ;;
        42) echo '42-header.nvim' ;;
        ai) echo '99 blink.compat copilot.lua blink-cmp-copilot wtf.nvim' ;;
        markdown) echo 'render-markdown.nvim' ;;
        notes) echo 'zk-nvim punchlist.nvim' ;;
        beancount) echo 'beancount.nvim' ;;
    esac
}

known() { case " $NAMES " in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
enabled() { [ -f "$FEATURES_FILE" ] && cat "$FEATURES_FILE"; }

feature_note() {
    case $1 in
        python) echo 'Python: basedpyright, flake8, formatters, uv keys' ;;
        rust) echo 'Rust: rustup toolchain, rust-analyzer, clippy (about 1 GB)' ;;
        go) echo 'Go, gopls, gofumpt' ;;
        web) echo 'JS/TS/HTML/CSS: Node.js, language servers, Biome' ;;
        c) echo 'C/C++: clangd, clang-format' ;;
        42) echo '42 school: header, c_formatter_42, Norminette (turns on c)' ;;
        lua) echo 'StyLua' ;;
        shell) echo 'ShellCheck, shfmt, bash language server' ;;
        solidity) echo 'Foundry, language server, Slither, solc-select' ;;
        security) echo 'Semgrep, Bandit' ;;
        ai) echo '99, Wtf, opencode and Copilot completion (needs network to use)' ;;
        markdown) echo 'Rendered headings, tables and checkboxes' ;;
        notes) echo 'zk and punchlist' ;;
        beancount) echo 'Plain-text accounting' ;;
    esac
}

# unique WORD... -- the words once each, in their first order.
unique() {
    seen=' '
    for word in "$@"; do case $seen in *" $word "*) ;; *) seen="$seen$word " ;; esac; done
    echo $seen
}

# wanted NAME... -- every tool and parser those features need.
wanted() {
    list=''
    for name in "$@"; do
        list="$list $(tools_for "$name")"
        for parser in $(parsers_for "$name"); do list="$list parser_$parser"; done
    done
    unique $list
}

plugins_wanted() {
    list=''
    for name in "$@"; do list="$list $(plugins_for "$name")"; done
    unique $list
}

# missing_labeled TOOL... -- missing tools with friendly names.
missing_labeled() {
    result=''
    for tool in $(missing "$@"); do result="$result $(label "$tool")"; done
    echo $result
}

# install_tools TOOL... -- show the missing tools, ask, install. Parsers are built
# automatically later, so never show internal parser_* names in the plan.
install_tools() {
    pending=$(missing "$@")
    list=''
    for tool in $pending; do
        case $tool in parser_*) ;; *) list="$list $tool" ;; esac
    done
    # Building parsers needs the tree-sitter CLI; offer it as one normal tool.
    case " $pending " in
        *' parser_'*)
            for tool in $(missing tree_sitter); do list="$list $tool"; done ;;
    esac
    list=$(unique $list)
    choose "$list"
    install_chosen
}

# install_missing_parsers NAME... -- build missing parsers for these features after
# the plugins exist, without prompting for each parser.
install_missing_parsers() {
    missing_parsers=''
    for name in "$@"; do
        for parser in $(parsers_for "$name"); do
            installed "parser_$parser" || missing_parsers="$missing_parsers $parser"
        done
    done
    missing_parsers=$(unique $missing_parsers)
    [ -n "$missing_parsers" ] || return 0
    if [ "$DRY_RUN" = 1 ]; then
        say "Would build tree-sitter parsers:$missing_parsers"
        return 0
    fi
    nvim_ok || { warn 'Neovim 0.13+ is needed to build parsers: run sh/install.sh'; return 1; }
    if ! has tree-sitter; then
        warn 'the tree-sitter CLI is needed to build parsers; run sh/env.sh install'
        return 1
    fi
    say "Building tree-sitter parsers:$missing_parsers"
    install_parsers $missing_parsers || { warn 'some parsers could not be built'; return 1; }
}

# fetch_plugins NAME... -- let Neovim download the plugins (and blink's matcher).
fetch_plugins() {
    [ "$DRY_RUN" = 1 ] && { say 'Would let Neovim download the plugins for these features.'; return 0; }
    nvim_ok || { warn 'Neovim 0.13+ is needed to fetch plugins: run sh/install.sh'; return 1; }
    say 'Fetching plugins...'
    NVIM_INSTALL=1 NVIM_FEATURES="$*" nvim --headless \
        "+lua vim.cmd(vim.g.config_plugin_errors and 'cquit' or 'qall')"
}

plugin_managed() {
    [ -f "$PACK_LOCK" ] && grep -qF "\"$1\":" "$PACK_LOCK"
}

parser_present() {
    [ -e "$NVIM_SITE/parser/$1.so" ] ||
        [ -e "$NVIM_SITE/parser-info/$1.revision" ] ||
        [ -e "$NVIM_SITE/queries/$1" ] ||
        [ -L "$NVIM_SITE/queries/$1" ]
}

# remove_plugins PLUGIN... -- delete managed plugins and their lockfile entries.
remove_plugins() {
    [ "$#" -gt 0 ] || return 0
    nvim_ok || { warn 'Neovim 0.13+ is needed to remove plugins'; return 1; }
    NVIM_REMOVE_PLUGINS="$*" nvim -u NONE --headless \
        "+lua local names = vim.split(vim.env.NVIM_REMOVE_PLUGINS or '', '%s+', { trimempty = true }); local file = io.open(vim.go.packlockfile, 'r'); local text = file and file:read('*a') or ''; if file then file:close() end; local ok, data = pcall(vim.json.decode, text); local managed = ok and type(data.plugins) == 'table' and data.plugins or {}; local present = {}; for _, name in ipairs(names) do if managed[name] then present[#present + 1] = name end end; if #present > 0 then local deleted, err = pcall(vim.pack.del, present, { force = true }); if not deleted then io.stderr:write(tostring(err) .. '\n'); vim.cmd('cquit 1') end end" \
        +qall
}

# remove_parsers LANGUAGE... -- remove compiled parsers, query links, and parser info.
remove_parsers() {
    for lang in "$@"; do
        remove_path "$NVIM_SITE/parser/$lang.so" \
            "$NVIM_SITE/parser-info/$lang.revision" \
            "$NVIM_SITE/queries/$lang"
    done
}

command=''
names=''
for arg in "$@"; do
    case $arg in
        -*) parse_flags "$arg" ;;
        *) if [ -z "$command" ]; then
            command=$arg
        else
            known "$arg" || die "unknown feature: $arg (one of: $NAMES)"
            names="$names $arg"
        fi ;;
    esac
done
command=${command:-status}
requested=$names
# 42 is C coursework: it needs the C tools too.
case " $names " in *' 42 '*) names=$(unique c $names) ;; esac

case $command in
    names) printf '%s\n' $NAMES ;;
    check) # For the editor: one missing tool per line, nothing when all is well.
        # Parser names are implementation details; show friendly tree-sitter(name) labels.
        for tool in $(missing $ESSENTIAL $(wanted $(enabled))); do
            label "$tool"
        done ;;
    status)
        say "Features (this machine: $FEATURES_FILE)"
        for name in $NAMES; do
            state=off
            enabled | grep -qx "$name" && state=ON
            gone=$(missing_labeled $(wanted "$name"))
            printf '  %-3s %-10s %s\n' "$state" "$name" "${gone:+missing: $gone}"
        done
        say 'Core'
        say "  essential missing: $(missing_labeled $ESSENTIAL)"
        say "  helpers missing:   $(missing_labeled $HELPERS)" ;;
    list)
        for name in $NAMES; do
            state=off
            if enabled | grep -qx "$name"; then state=on; fi
            gone=$(missing_labeled $(wanted "$name"))
            printf '%s\t%s\t%s\t%s\n' "$name" "$state" "$gone" "$(feature_note "$name")"
        done ;;
    menu)
        [ -t 0 ] || die 'menu needs a terminal'
        selected=$(unique $(enabled))
        menu_error=''
        while :; do
            printf '\033[H\033[2J'
            say 'Optional features: type numbers or names to toggle, Enter to apply, q to quit.'
            i=0
            for name in $NAMES; do
                i=$((i + 1))
                mark=' '
                case " $selected " in *" $name "*) mark='x' ;; esac
                printf '  %2d [%s] %-10s %s\n' "$i" "$mark" "$name" "$(feature_note "$name")"
            done
            if [ -n "$menu_error" ]; then warn "$menu_error"; fi
            menu_error=''
            printf 'Toggle: '
            read -r reply || { say ''; exit 0; }
            case $reply in
                '' | a | A | apply | done) break ;;
                q | Q | quit) exit 0 ;;
            esac
            for token in $reply; do
                name=''
                case $token in
                    *[!0-9]*)
                        if known "$token"; then
                            name=$token
                        else
                            menu_error="unknown feature: $token"
                            continue
                        fi ;;
                    *)
                        i=0
                        for candidate in $NAMES; do
                            i=$((i + 1))
                            if [ "$i" = "$token" ]; then
                                name=$candidate
                                break
                            fi
                        done
                        if [ -z "$name" ]; then
                            menu_error="unknown number: $token"
                            continue
                        fi ;;
                esac
                case " $selected " in
                    *" $name "*)
                        rest=''
                        for old in $selected; do
                            [ "$old" = "$name" ] || rest="$rest $old"
                        done
                        selected=$(unique $rest) ;;
                    *) selected=$(unique $selected $name) ;;
                esac
            done
        done
        current=$(enabled)
        add=''
        for name in $selected; do
            case " $current " in *" $name "*) ;; *) add="$add $name" ;; esac
        done
        remove=''
        for name in $current; do
            case " $selected " in *" $name "*) ;; *) remove="$remove $name" ;; esac
        done
        flags=''
        [ "$ASSUME_YES" = 1 ] && flags="$flags -y"
        [ "$DRY_RUN" = 1 ] && flags="$flags -n"
        if [ -n "$remove" ]; then
            sh "$HERE/env.sh" $flags disable $remove || exit 1
        fi
        if [ -n "$add" ]; then
            sh "$HERE/env.sh" $flags enable $add || exit 1
        fi
        if [ -z "$remove$add" ]; then say 'No changes.'; fi ;;
    enable | prepare)
        [ -n "$names" ] || die "name at least one feature: $NAMES"
        install_tools $(wanted $names)
        if [ -n "$(missing gcc_latest)" ] && case " $names " in *' c '*) true ;; *) false ;; esac; then
            if [ "${CXX23:-}" = 1 ] || { [ "$ASSUME_YES" != 1 ] && [ "$DRY_RUN" != 1 ] && ask 'Also a current GCC for C++23 (about 1 GB)?'; }; then
                CHOSEN=gcc_latest
                install_chosen
            fi
        fi
        if [ "$command" = enable ] && [ "$DRY_RUN" != 1 ]; then
            mkdir -p "$STATE"
            printf '%s\n' $(unique $(enabled) $names) >"$FEATURES_FILE"
            say "Enabled:$(printf ' %s' $names)"
        fi
        fetch_plugins $names || die 'some plugins could not be fetched'
        install_missing_parsers $names || true
        left=$(missing_labeled $(wanted $names))
        if [ -n "$left" ] && [ "$DRY_RUN" != 1 ]; then
            warn "still missing: $left"
            exit 1
        fi ;;
    disable)
        [ -n "$names" ] || die 'name at least one feature'
        # Asking for "disable 42" leaves C alone.
        names=$(unique $requested)
        rest=''
        for name in $(enabled); do
            case " $names " in *" $name "*) ;; *) rest="$rest $name" ;; esac
        done
        [ "$DRY_RUN" = 1 ] && exit 0
        mkdir -p "$STATE"
        : >"$FEATURES_FILE"
        for name in $rest; do echo "$name" >>"$FEATURES_FILE"; done
        say "Disabled:$(printf ' %s' $names)" ;;
    remove)
        [ -n "$names" ] || die 'name at least one feature'
        # Asking for "remove 42" leaves C alone, like disable 42.
        names=$(unique $requested)
        rest=''
        for name in $(enabled); do
            case " $names " in *" $name "*) ;; *) rest="$rest $name" ;; esac
        done
        rest=$(unique $rest)
        keep_tools=$(wanted $rest)
        keep_plugins=$(plugins_wanted $rest)
        tools_remove=''
        parsers_remove=''
        for item in $(wanted $names); do
            case " $keep_tools " in *" $item "*) continue ;; esac
            case $item in
                parser_*)
                    lang=${item#parser_}
                    if parser_present "$lang"; then
                        parsers_remove="$parsers_remove $lang"
                    fi ;;
                *)
                    case " $ESSENTIAL $HELPERS uv " in *" $item "*) continue ;; esac
                    tools_remove="$tools_remove $item" ;;
            esac
        done
        case " $names " in
            *' c '*)
                if has g++-latest || [ -e "$LANG_SHARE/gcc" ] ||
                    [ -e "$LANG_BIN/g++-latest" ] || [ -e "$LANG_BIN/gcc-latest" ]; then
                    tools_remove="$tools_remove gcc_latest"
                fi ;;
        esac
        removable_tools=''
        for tool in $tools_remove; do
            if [ "$tool" = rust ] && ! rust_owned; then
                warn "Rust in $CARGO_HOME and $RUSTUP_HOME is shared outside $LANG_HOME; leaving it alone"
            else
                removable_tools="$removable_tools $tool"
            fi
        done
        tools_remove=$(unique $removable_tools)
        parsers_remove=$(unique $parsers_remove)
        plugins_remove=''
        for plugin in $(plugins_wanted $names); do
            case " $keep_plugins " in *" $plugin "*) continue ;; esac
            if plugin_managed "$plugin"; then
                plugins_remove="$plugins_remove $plugin"
            fi
        done
        plugins_remove=$(unique $plugins_remove)

        say "Remove:$(printf ' %s' $names)"
        [ -n "$rest" ] && say "Remaining features:$(printf ' %s' $rest)"
        if [ -n "$tools_remove" ]; then
            say 'Tools to uninstall:'
            for tool in $tools_remove; do say "  - $(label "$tool")"; done
        fi
        if [ -n "$plugins_remove" ]; then
            say 'Plugins to remove:'
            for plugin in $plugins_remove; do say "  - $plugin"; done
        fi
        if [ -n "$parsers_remove" ]; then
            say 'Parsers to remove:'
            for lang in $parsers_remove; do say "  - tree-sitter($lang)"; done
        fi
        if [ "$DRY_RUN" = 1 ]; then
            say '  (dry run: nothing is changed)'
            exit 0
        fi
        if ! ask 'Remove these?'; then
            if [ "$ASSUME_YES" != 1 ] && [ ! -t 0 ]; then warn 'no terminal; run again with -y to remove'; fi
            say 'Cancelled.'
            exit 0
        fi
        mkdir -p "$STATE"
        : >"$FEATURES_FILE"
        for name in $rest; do echo "$name" >>"$FEATURES_FILE"; done
        failed=0
        if [ -n "$plugins_remove" ]; then
            remove_plugins $plugins_remove || { warn 'some plugins could not be removed'; failed=1; }
        fi
        if [ -n "$parsers_remove" ]; then
            remove_parsers $parsers_remove
        fi
        for tool in $tools_remove; do
            uninstall_tool "$tool" || { warn "could not uninstall $tool"; failed=1; }
        done
        say "Removed:$(printf ' %s' $names)"
        [ "$failed" = 0 ] || exit 1 ;;
    install)
        install_tools $ESSENTIAL $HELPERS $(wanted $(enabled))
        install_missing_parsers $(enabled) || true
        ;;
    help) usage ;;
    *) die "unknown command: $command (try: env.sh help)" ;;
esac
