#!/bin/sh
# env.sh -- optional features and the tools they need. No root; asks before installing.
#   status              what is on, and which tools are missing
#   enable  NAME...     turn features on and install what they need
#   disable NAME...     turn features off (installed tools are left alone)
#   prepare NAME...     download everything now, without turning anything on (offline prep)
#   install             install whatever the enabled features are missing
# Names: run `sh/env.sh status`. -y does not ask, -n only shows the plan.
HERE=$(cd "$(dirname "$0")" && pwd)
. "$HERE/lib.sh"
. "$HERE/tools.sh"

SUMMARY='env.sh status|enable|disable|prepare|install [NAME...]'
FEATURES_FILE=$STATE/features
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

known() { case " $NAMES " in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
enabled() { [ -f "$FEATURES_FILE" ] && cat "$FEATURES_FILE"; }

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
        case " $* " in *' c '*) ;; *' 42 '*) names=42 ;; esac
        rest=''
        for name in $(enabled); do
            case " $names " in *" $name "*) ;; *) rest="$rest $name" ;; esac
        done
        [ "$DRY_RUN" = 1 ] && exit 0
        mkdir -p "$STATE"
        : >"$FEATURES_FILE"
        for name in $rest; do echo "$name" >>"$FEATURES_FILE"; done
        say "Disabled:$(printf ' %s' $names)" ;;
    install)
        install_tools $ESSENTIAL $HELPERS $(wanted $(enabled))
        install_missing_parsers $(enabled) || true
        ;;
    help) usage ;;
    *) die "unknown command: $command (try: env.sh help)" ;;
esac
