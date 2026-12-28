-- Colorschemes: limei (default), grvmt, gruvbox-material and farout.
--   :Theme          choose one in the Snacks picker
--   :Theme <name>   pick one directly
-- The choice is remembered. More are in extra/colorschemes.lua.
-- limei follows its stable/v1.3 branch, so it only changes when you change this line.
local saved = vim.fn.stdpath('state') .. '/theme'

local function apply(name)
    local ok, err = pcall(vim.cmd.colorscheme, name)
    if not ok then
        vim.notify('Theme ' .. name .. ': ' .. err, vim.log.levels.ERROR)
    end
    return ok
end

return {
    'sainnhe/gruvbox-material',
    'harunnoir/grvmt',
    'harunnoir/90s.nvim',
    { src = 'harunnoir/limei.nvim', version = 'stable/v1.3' },
    config = function()
        vim.g.gruvbox_material_background = 'soft'
        vim.g.gruvbox_material_foreground = 'material'
        vim.g.gruvbox_material_enable_italic = 1
        vim.g.gruvbox_material_ui_contrast = 'low'
        vim.g.gruvbox_material_float_style = 'dim'
        vim.g.gruvbox_material_show_eob = 1
        vim.g.gruvbox_material_diagnostic_text_highlight = 1
        vim.g.gruvbox_material_diagnostic_virtual_text = 'colored'
        vim.g.gruvbox_material_better_performance = 1

        require('grvmt').setup({
            contrast = 'soft',

            on_highlights = function(hl, c)
                hl['@function.macro.bang'] = { fg = c.yellow }
                hl['@string.interpolation'] = { fg = c.aqua }

                -- types
                for _, group in ipairs({
                    'Type',
                    'Structure',
                    'Typedef',
                    '@type.builtin',
                    '@lsp.type.builtinType',
                }) do
                    hl[group] = { fg = c.aqua, italic = true }
                end

                -- blue: all functions and methods
                for _, group in ipairs({
                    '@function',
                    '@function.call',
                    '@function.method',
                    '@function.method.call',
                    '@function.builtin',
                    '@function.macro',
                    '@method',
                    '@lsp.type.function',
                    '@lsp.type.method',
                }) do
                    hl[group] = { fg = c.blue }
                end

                -- quieter self / cls
                hl['@variable.builtin'] = { fg = c.fg, italic = true }
                hl['@lsp.type.selfParameter'] = {
                    link = '@variable.builtin',
                }
            end,
        })

        require('limei').setup({
            palette = {
                -- almost everything is neutral grey
                fg = '#9a9894',
                variable = '#9a9894',
                fg_dim = '#85837f',
                type = '#85837f',
                navigation = '#85837f',
                information = '#85837f',
                numeric = '#9a9894',
                symbol = '#9a9894',
                logic = '#9a9894',
                -- focus 1: functions
                callable = '#ba9b7d',
                -- focus 2: flow (if, while, return, declarations)
                structure = '#a47571',
                transform = '#a47571',
                conflict = '#a47571',
                -- focus 3: strings
                literal = '#7b907b',
                -- comments
                fg_muted = '#65635f',
                -- problems
                error = '#b56b69',
                warning = '#b78a6b',
                success = '#77957c',
            },
            highlights = {
                LimeiOperator = { fg = '#6e6b68' },
                MCursor = { fg = '#101010', bg = '#8d818a' },

                WinSeparator = { fg = '#373330' },

                MatchParen = { fg = '#a47571', bold = true },
                LimeiMatchDelimiter = { fg = '#a47571', bold = true },

                LspReferenceText = { bg = '#171717' },
                LspReferenceRead = { bg = '#171717' },
                LspReferenceWrite = { bg = '#171717' },

                -- sticky scope header (nvim-treesitter-context)
                TreesitterContext = { bg = '#1a1917' },
                TreesitterContextLineNumber = { fg = '#5f5a55', bg = '#1a1917' },
                TreesitterContextBottom = { underline = true, sp = '#373330' },
                TreesitterContextLineNumberBottom = { underline = true, sp = '#373330' },
                TreesitterContextSeparator = { fg = '#373330' },

                -- active line: visible, but still well below the visual selection
                CursorLine = { bg = 'NONE' },
                CursorLineSign = { bg = '#1c1a18' },
                CursorLineFold = { bg = '#1c1a18' },

                -- line number of the active line carries the accent
                CursorLineNr = { fg = '#a47571', bg = '#1c1a18', bold = true },

                Visual = { bg = '#2a2725' }, -- quiet grey wash
                VisualNOS = { bg = '#2a2725' },

                -- jump label: colored letter, no background
                FlashLabel = { fg = '#ba9b7d', bg = 'NONE', bold = true },

                -- other matches: quiet grey text
                FlashMatch = { fg = '#6e6b68', bg = 'NONE' },

                -- the match you're currently on
                FlashCurrent = { fg = '#9a9894', bg = 'NONE', bold = true },

                -- everything else dims while jumping
                FlashBackdrop = { fg = '#4b4743' },

                -- the search prompt
                FlashPrompt = { bg = 'NONE' },
                FlashPromptIcon = { fg = '#a47571', bg = 'NONE' },
                -- the folded line: same warm tone as the active line
                Folded = { fg = '#6e6b68', bg = '#1c1a18' },
                UfoFoldedBg = { bg = '#1c1a18' },
                UfoFoldedFg = { fg = '#6e6b68' },

                -- the "󰁂 12 lines" count and ellipsis
                UfoFoldedEllipsis = { fg = '#a47571', bg = '#1c1a18', bold = true },

                -- when your cursor is on the fold: a touch brighter
                UfoCursorFoldedLine = { bg = '#221f1c' },

                FoldColumn = { fg = '#5f5a55', bg = 'NONE' },
            },
        })

        -- A light scheme (like paper) changes 'background' globally; restore the
        -- dark variant before loading our dark themes.
        vim.api.nvim_create_autocmd('ColorSchemePre', {
            callback = function(args)
                if vim.tbl_contains({ 'limei', 'grvmt', 'gruvbox-material', 'farout' }, args.match) then
                    vim.o.background = 'dark'
                end
            end,
            desc = 'Use dark background for dark themes',
        })

        vim.api.nvim_create_autocmd('ColorScheme', {
            callback = function()
                vim.fn.mkdir(vim.fs.dirname(saved), 'p')
                vim.fn.writefile({ vim.g.colors_name }, saved)
            end,
            desc = 'Remember the selected colorscheme',
        })

        vim.api.nvim_create_user_command('Theme', function(opts)
            if opts.args == '' then
                Snacks.picker.colorschemes()
            else
                apply(opts.args)
            end
        end, { nargs = '?', complete = 'color', desc = 'UI: choose colorscheme' })

        local name = vim.uv.fs_stat(saved) and vim.fn.readfile(saved)[1]
        if not (name and apply(name)) then
            apply('limei')
        end
    end,
}
