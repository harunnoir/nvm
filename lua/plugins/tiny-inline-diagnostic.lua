-- Compact, cursor-aware inline diagnostics.
return {
    'rachartier/tiny-inline-diagnostic.nvim',
    config = function()
        require('tiny-inline-diagnostic').setup({
            preset = 'minimal',
            transparent_bg = true,
            transparent_cursorline = true,
            options = {
                show_source = { enabled = false },
                show_code = false,
                add_messages = {
                    messages = true,
                    display_count = true,
                    use_max_severity = true,
                    show_multiple_glyphs = false,
                },
                multilines = {
                    enabled = true,
                    always_show = false,
                },
                show_all_diags_on_cursorline = false,
                show_diags_only_under_cursor = false,
                show_related = { enabled = false },
                enable_on_insert = false,
                enable_on_select = false,
                overflow = { mode = 'wrap', padding = 0 },
            },
        })

        -- Keep the built-in diagnostic display as the fallback when this plugin
        -- is removed; override it only after the core LSP config has loaded.
        vim.api.nvim_create_autocmd('VimEnter', {
            group = vim.api.nvim_create_augroup('tiny_inline_diagnostic_lsp', { clear = true }),
            once = true,
            callback = function()
                vim.diagnostic.config({ virtual_text = false, virtual_lines = false })
            end,
        })
    end,
}
