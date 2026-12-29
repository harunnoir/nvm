-- Quick marks for the files you keep returning to (finlfile.nvim, harpoon-style).
-- Fast chords: C-e menu, C-n/C-p next/prev. The <leader>h group has everything.
return {
    'nvim-lua/plenary.nvim',
    'harunnoir/finlfile',
    config = function()
        local finlfile = require('finlfile')
        finlfile:setup({
            settings = {
                save_on_toggle = true,
                sync_on_ui_close = true,
            },
        })
        finlfile:extend(require('finlfile.extensions').builtins.highlight_current_file())

        local function map(lhs, rhs, desc)
            vim.keymap.set('n', lhs, rhs, { silent = true, desc = 'Finlfile: ' .. desc })
        end
        local menu = function()
            finlfile.ui:toggle_quick_menu(finlfile:list())
        end
        local next_file = function()
            finlfile:list():next({ ui_nav_wrap = true })
        end
        local prev_file = function()
            finlfile:list():prev({ ui_nav_wrap = true })
        end

        -- Fast chords.
        map('<C-e>', menu, 'menu')
        map('<C-n>', next_file, 'next file')
        map('<C-p>', prev_file, 'previous file')

        -- Leader equivalents and the rest of the actions.
        map('<leader>he', menu, 'menu')
        map('<leader>hn', next_file, 'next file')
        map('<leader>hp', prev_file, 'previous file')
        map('<leader>ha', function()
            finlfile:list():add()
        end, 'add file')
        map('<leader>hr', function()
            finlfile:list():remove()
        end, 'remove file')
        map('<leader>hc', function()
            finlfile:list():clear()
        end, 'clear list')
        for i = 1, 4 do
            map('<leader>h' .. i, function()
                finlfile:list():select(i)
            end, 'file ' .. i)
        end
    end,
}
