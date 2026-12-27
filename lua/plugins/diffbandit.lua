-- Side-by-side diff viewer with Ghostty/Kitty connector ribbons.
-- No keymaps; the plugin also exposes Git workflow commands, left unmapped here.
return {
    'CoreyKaylor/diffbandit.nvim',
    config = function()
        require('diffbandit').setup({})

        local group = vim.api.nvim_create_augroup('user_diffbandit_foldcolumn', { clear = true })
        local function hide_foldcolumn(tabpage)
            local session = require('diffbandit.state').sessions[tabpage]
            if not session then
                return
            end
            for _, win in ipairs({
                session.left_win,
                session.right_win,
                session.local_win,
                session.result_win,
                session.remote_win,
            }) do
                if win and vim.api.nvim_win_is_valid(win) then
                    vim.wo[win].foldcolumn = '0'
                end
            end
        end

        vim.api.nvim_create_autocmd('User', {
            group = group,
            pattern = { 'DiffBanditSessionOpen', 'DiffBanditFileChanged' },
            callback = function(args)
                local tabpage = args.data and args.data.tabpage
                if tabpage then
                    vim.schedule(function()
                        hide_foldcolumn(tabpage)
                    end)
                end
            end,
        })
    end,
}
