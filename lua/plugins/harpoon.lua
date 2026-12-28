-- Quick marks for the files you keep returning to.
-- <leader>h  harpoon group: add, menu, remove, clear, next/prev, jump 1-4.
return {
    'nvim-lua/plenary.nvim',
    { src = 'ThePrimeagen/harpoon', version = nil },
    config = function()
        local harpoon = require('harpoon')
        harpoon:setup({
            settings = {
                save_on_toggle = false,
                save_on_change = false,
                sync_on_ui_close = true,
            },
        })

        -- Disable harpoon's BufLeave/VimLeave autocmd that causes JSON encode
        -- errors with neovim 0.13+ (function references can't be serialized)
        vim.api.nvim_clear_autocmds({ group = 'THE_PRIMEAGEN_HARPOON' })

        local mark = require('harpoon.mark')
        local function map(lhs, rhs, desc)
            vim.keymap.set('n', lhs, rhs, { silent = true, desc = 'Harpoon: ' .. desc })
        end
        map('<leader>ha', function()
            mark.add_file()
        end, 'add file')
        map('<leader>hm', function()
            harpoon.ui.toggle_quick_menu(harpoon.get_mark_config())
        end, 'menu')
        map('<leader>hr', function()
            mark.rm_file()
        end, 'remove file')
        map('<leader>hc', function()
            mark.clear_all()
        end, 'clear list')
        map('<leader>hn', function()
            -- cycle to next marked file
            local idx = harpoon.get_current_index()
            if idx >= 0 then
                mark.set_current_at(idx + 1)
            end
        end, 'next file')
        map('<leader>hp', function()
            -- cycle to previous marked file
            local idx = harpoon.get_current_index()
            if idx > 1 then
                mark.set_current_at(idx - 1)
            end
        end, 'previous file')
        for i = 1, 4 do
            map('<leader>h' .. i, function()
                mark.set_current_at(i)
            end, 'file ' .. i)
        end
    end,
}
