-- Side-by-side diffs and per-file history.
if not require('config.features').has('git-ui') then
    return {}
end

return {
    'sindrets/diffview.nvim',
    config = function()
        vim.keymap.set('n', '<leader>gd', '<cmd>DiffviewOpen<cr>', { desc = 'Open the diff view' })
        vim.keymap.set('n', '<leader>gD', '<cmd>DiffviewFileHistory %<cr>', { desc = 'History of this file' })
        vim.keymap.set('n', '<leader>gv', '<cmd>DiffviewClose<cr>', { desc = 'Close the diff view' })
    end,
}
