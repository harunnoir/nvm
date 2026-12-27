-- Completion: minimal, readable, and keyboard-friendly.
-- Ctrl-j/k navigate; Ctrl-l accepts.
-- Without a menu, keys retain their normal behavior.

local menu_keys = {
    ['<C-j>'] = { 'select_next', 'fallback' },
    ['<C-k>'] = { 'select_prev', 'show_signature', 'hide_signature', 'fallback' },
    ['<C-l>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
}

return {
    { src = 'saghen/blink.cmp', version = vim.version.range('1.*') },
    'rafamadriz/friendly-snippets',

    config = function()
        require('blink.cmp').setup({
            enabled = function()
                return vim.g.assist ~= false
                    and vim.bo.buftype ~= 'prompt'
            end,

            keymap = vim.tbl_extend('force', {
                preset = 'default',
            }, menu_keys),

            cmdline = {
                keymap = vim.tbl_extend('force', {
                    preset = 'cmdline',
                }, menu_keys),
            },

            appearance = {
                nerd_font_variant = 'mono',
                kind_icons = {
                    Text = '󰉿',
                    Method = '󰆧',
                    Function = '󰊕',
                    Constructor = '󰒓',
                    Field = '󰜢',
                    Variable = '󰀫',
                    Property = '󰜢',
                    Class = '󰠱',
                    Interface = '',
                    Struct = '󰙅',
                    Module = '󰏗',
                    Unit = '󰑭',
                    Value = '󰎠',
                    Enum = '󰕘',
                    EnumMember = '󰕘',
                    Keyword = '󰌋',
                    Constant = '󰏿',
                    Snippet = '󰩫',
                    Color = '󰏘',
                    File = '󰈙',
                    Reference = '󰈇',
                    Folder = '󰉋',
                    Event = '󰉁',
                    Operator = '󰆕',
                    TypeParameter = '󰅲',
                },
            },

            completion = {
                trigger = {
                    show_on_keyword = true,
                    show_on_trigger_character = true,
                },

                menu = {
                    border = 'rounded',
                    winblend = 0,
                    draw = {
                        align_to = 'label',
                        padding = 1,
                        gap = 1,

                        columns = {
                            { 'kind_icon', 'label', gap = 1 },
                            { 'kind' },
                        },
                    },
                },

                documentation = {
                    auto_show = true,
                    auto_show_delay_ms = 350,
                    window = {
                        border = 'rounded',
                        winblend = 0,
                    },
                },

                ghost_text = {
                    enabled = true,
                },
            },

            signature = {
                enabled = true,
                window = {
                    border = 'rounded',
                    winblend = 0,
                },
            },

            sources = {
                default = {
                    'lsp',
                    'path',
                    'snippets',
                    'buffer',
                },
            },

            fuzzy = {
                implementation = 'prefer_rust',
            },
        })
    end,
}
