-- Quick marks for the files you keep returning to (finlfile.nvim, harpoon-style).
-- <leader>h  finlfile group: add, menu, remove, clear, next/prev, jump 1-4.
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
        map('<leader>ha', function()
            finlfile:list():add()
        end, 'add file')
        map('<leader>hm', function()
            finlfile.ui:toggle_quick_menu(finlfile:list())
        end, 'menu')
        map('<leader>hr', function()
            finlfile:list():remove()
        end, 'remove file')
        map('<leader>hc', function()
            finlfile:list():clear()
        end, 'clear list')
        map('<leader>hn', function()
            finlfile:list():next({ ui_nav_wrap = true })
        end, 'next file')
        map('<leader>hp', function()
            finlfile:list():prev({ ui_nav_wrap = true })
        end, 'previous file')
        for i = 1, 4 do
            map('<leader>h' .. i, function()
                finlfile:list():select(i)
            end, 'file ' .. i)
        end
    end,
}
