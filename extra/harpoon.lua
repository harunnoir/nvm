-- Quick marks for the files you keep returning to. Move into lua/plugins/ to use it.
return {
    'nvim-lua/plenary.nvim',
    { src = 'ThePrimeagen/harpoon', version = 'harpoon2' },
    config = function()
        local harpoon = require('harpoon')
        harpoon:setup({ settings = { save_on_toggle = true, sync_on_ui_close = true } })

        local function map(lhs, rhs, desc)
            vim.keymap.set('n', lhs, rhs, { desc = 'Harpoon: ' .. desc })
        end
        map('<leader>ha', function()
            harpoon:list():add()
        end, 'add file')
        map('<leader>he', function()
            harpoon.ui:toggle_quick_menu(harpoon:list())
        end, 'menu')
        map('<leader>hr', function()
            harpoon:list():remove()
        end, 'remove file')
        map('<leader>hc', function()
            harpoon:list():clear()
        end, 'clear list')
        map('<leader>hn', function()
            harpoon:list():next()
        end, 'next file')
        map('<leader>hp', function()
            harpoon:list():prev()
        end, 'previous file')
        for i = 1, 4 do
            map('<leader>h' .. i, function()
                harpoon:list():select(i)
            end, 'file ' .. i)
        end
    end,
}
