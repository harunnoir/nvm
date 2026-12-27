-- Colorschemes: limei (default), gruvbox-material and farout.
--   <leader>tt        next theme
--   :Theme <name>     pick one
-- The choice is remembered. More are in extra/colorschemes.lua.
-- limei follows its stable/v1.3 branch, so it only changes when you change this line.
local themes = { 'limei', 'gruvbox-material', 'farout' }
local saved = vim.fn.stdpath('state') .. '/theme'

local function apply(name)
    local ok, err = pcall(vim.cmd.colorscheme, name)
    if not ok then
        vim.notify('Theme ' .. name .. ': ' .. err, vim.log.levels.ERROR)
    end
    return ok
end

local function choose(name)
    if apply(name) then
        vim.fn.mkdir(vim.fs.dirname(saved), 'p')
        vim.fn.writefile({ name }, saved)
    end
end

return {
    'sainnhe/gruvbox-material',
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

        require('limei').setup({
            palette = {
                fg = '#a29e98',
                variable = '#a29e98',
                callable = '#948b84',
                structure = '#8f7c74',
                literal = '#838a7e',
                numeric = '#9d8678', -- copper (was #998a76 amber)
                type = '#8d928e', -- sage grey (was #94917e olive)
                symbol = '#898388',
                logic = '#938580', -- rose-beige (was #878571 olive)
                conflict = '#8f7973',
                transform = '#907d6e',
                error = '#8f797b',
                information = '#7b8082',
                navigation = '#998c87', -- rose-beige (was #8d8874 olive-gold)
                success = '#7a8273',
                warning = '#998a76',
            },
            highlights = {
                LimeiOperator = { fg = '#837f78' },
                MCursor = { fg = '#101010', bg = '#8d818a' },

                WinSeparator = { fg = '#373330' },

                MatchParen = { fg = '#98746b', bold = true },
                LimeiMatchDelimiter = { fg = '#98746b', bold = true },

                LspReferenceText = { bg = '#171717' },
                LspReferenceRead = { bg = '#171717' },
                LspReferenceWrite = { bg = '#171717' },

                -- sticky scope header (nvim-treesitter-context)
                TreesitterContext = { bg = '#1a1917' },
                TreesitterContextLineNumber = { fg = '#64605a', bg = '#1a1917' },
                TreesitterContextBottom = { underline = true, sp = '#373330' },
                TreesitterContextLineNumberBottom = { underline = true, sp = '#373330' },
                TreesitterContextSeparator = { fg = '#373330' },

                -- active line: warm, visible, but still well below the visual selection (#292724)
                CursorLine = { bg = 'NONE' },
                CursorLineSign = { bg = '#1c1a18' },
                CursorLineFold = { bg = '#1c1a18' },

                -- line number of the active line carries the accent
                CursorLineNr = { fg = '#a2736c', bg = '#1c1a18', bold = true },

                Visual = { bg = '#3a2b29' }, -- brick wash, same hue family as the line number
                VisualNOS = { bg = '#3a2b29' },

                -- jump label: colored letter, no background
                FlashLabel = { fg = '#b5806f', bg = 'NONE', bold = true },

                -- other matches: quiet grey text
                FlashMatch = { fg = '#837f78', bg = 'NONE' },

                -- the match you're currently on
                FlashCurrent = { fg = '#a9a59f', bg = 'NONE', bold = true },

                -- everything else dims while jumping
                FlashBackdrop = { fg = '#4a4641' },

                -- the search prompt
                FlashPrompt = { bg = 'NONE' },
                FlashPromptIcon = { fg = '#a2736c', bg = 'NONE' },
                -- the folded line: same warm tone as the active line
                Folded = { fg = '#8a857d', bg = '#1c1a18' },
                UfoFoldedBg = { bg = '#1c1a18' },
                UfoFoldedFg = { fg = '#8a857d' },

                -- the "󰁂 12 lines" count and ellipsis
                UfoFoldedEllipsis = { fg = '#a2736c', bg = '#1c1a18', bold = true },

                -- when your cursor is on the fold: a touch brighter
                UfoCursorFoldedLine = { bg = '#221f1c' },

                FoldColumn = { fg = '#5a5650', bg = 'NONE' },
            },
        })

        vim.api.nvim_create_user_command('Theme', function(opts)
            choose(opts.args)
        end, {
            nargs = 1,
            complete = function()
                return themes
            end,
            desc = 'Switch colorscheme and remember it',
        })
        vim.keymap.set('n', '<leader>tt', function()
            local at = 0
            for i, name in ipairs(themes) do
                if name == vim.g.colors_name then
                    at = i
                end
            end
            choose(themes[at % #themes + 1])
        end, { desc = 'Next theme' })

        local name = vim.uv.fs_stat(saved) and vim.fn.readfile(saved)[1]
        if not (name and apply(name)) then
            apply('limei')
        end
    end,
}
