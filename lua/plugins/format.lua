-- Formatting, on demand with <leader>cf. Nothing reformats when you save.
-- Formatters are external programs; sh/env.sh installs them.
-- A language with no entry below (Rust, HTML) is formatted by its language server.

--- True when a file named in `names` exists in this file's folder or above it,
--- meaning the project has its own settings and ours must stay out of the way.
local function project_has(ctx, names)
    return vim.fs.find(names, { path = ctx.dirname, upward = true })[1] ~= nil
end

-- Formatters per filetype, for enabled features only.
local features = require('config.features')
local by_filetype = {}
local function use(feature, filetypes, formatters)
    if features.has(feature) then
        for _, filetype in ipairs(filetypes) do
            by_filetype[filetype] = formatters
        end
    end
end

-- Run in order: docstrings are rewrapped after autopep8 touches code.
use('python', { 'python' }, { 'autopep8', 'docformatter' })
use('c', { 'c', 'cpp' }, { 'clang-format' })
use('42', { 'c' }, { 'c_formatter_42' })
use('go', { 'go' }, { 'gofumpt' })
use('lua', { 'lua' }, { 'stylua' })
use('web', { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'css' }, { 'biome' })
use('solidity', { 'solidity' }, { 'forge_fmt' })
use('shell', { 'sh', 'bash' }, { 'shfmt' })

return {
    'stevearc/conform.nvim',
    config = function()
        require('conform').setup({
            default_format_opts = { lsp_format = 'fallback' },
            formatters_by_ft = by_filetype,
            formatters = {
                -- shfmt defaults to tabs; match after/ftplugin/sh.lua (four spaces).
                shfmt = { prepend_args = { '-i', '4' } },
                autopep8 = { prepend_args = { '--max-line-length', '79' } },
                c_formatter_42 = { command = 'c_formatter_42', args = {}, stdin = true },
                -- The trailing `-` makes docformatter read stdin; without it
                -- it rewrites the file in place and breaks chaining.
                docformatter = {
                    args = { '--wrap-summaries', '79', '--wrap-descriptions', '79', '-' },
                    stdin = true,
                },
                -- A project's own .clang-format wins. Without one, match the
                -- editor settings in after/ftplugin/cpp.lua: tabs of width 4.
                ['clang-format'] = {
                    prepend_args = function(_, ctx)
                        if project_has(ctx, { '.clang-format', '_clang-format' }) then
                            return {}
                        end
                        return {
                            '--style={BasedOnStyle: LLVM, IndentWidth: 4, UseTab: Always, TabWidth: 4,'
                                .. ' ColumnLimit: 100, BreakBeforeBraces: Allman, AccessModifierOffset: -4}',
                        }
                    end,
                },
                -- Same idea for Biome: biome.json wins, otherwise two spaces
                -- (after/ftplugin/javascript.lua), since Biome defaults to tabs.
                -- append_args, not prepend: the flags must come after `biome format`.
                biome = {
                    append_args = function(_, ctx)
                        if project_has(ctx, { 'biome.json', 'biome.jsonc' }) then
                            return {}
                        end
                        return { '--indent-style=space', '--indent-width=2', '--line-width=100' }
                    end,
                },
            },
        })

        vim.keymap.set({ 'n', 'x' }, '<leader>cf', function()
            require('conform').format({ async = true })
        end, { desc = 'Format buffer or selection' })
    end,
}
