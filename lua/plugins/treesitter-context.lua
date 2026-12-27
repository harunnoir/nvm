-- Keeps the surrounding class or function visible at the top of the window.
return {
    'nvim-treesitter/nvim-treesitter-context',
    config = function()
        local context = require('treesitter-context')
        context.setup({ max_lines = 3 })

        -- Sticky context rows overlap DiffBandit's aligned diff panes. Suspend
        -- them while any DiffBandit session is open, then restore the prior
        -- state when the final session closes.
        local active_diffbandit = {}
        local context_was_enabled = nil
        local group = vim.api.nvim_create_augroup('user_treesitter_context_diffbandit', { clear = true })

        vim.api.nvim_create_autocmd('User', {
            group = group,
            pattern = 'DiffBanditSessionOpen',
            callback = function(args)
                local data = args.data or {}
                if not data.id or active_diffbandit[data.id] then
                    return
                end
                if next(active_diffbandit) == nil then
                    context_was_enabled = context.enabled()
                    if context_was_enabled then
                        context.disable()
                    end
                end
                active_diffbandit[data.id] = true
            end,
        })

        vim.api.nvim_create_autocmd('User', {
            group = group,
            pattern = 'DiffBanditSessionClose',
            callback = function(args)
                local data = args.data or {}
                if not data.id or not active_diffbandit[data.id] then
                    return
                end
                active_diffbandit[data.id] = nil
                if next(active_diffbandit) == nil then
                    if context_was_enabled then
                        context.enable()
                    end
                    context_was_enabled = nil
                end
            end,
        })

        vim.keymap.set('n', '<leader>tc', '<cmd>TSContext toggle<cr>', { desc = 'Toggle code context' })
        vim.keymap.set('n', '[x', function()
            context.go_to_context(vim.v.count1)
        end, { desc = 'Jump to context' })
    end,
}
