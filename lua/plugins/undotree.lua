-- Undo history tree: its keymap lives beside the plugin that provides it.
return {
    'mbbill/undotree',
    config = function()
        vim.keymap.set('n', '<leader>uu', '<cmd>UndotreeToggle<cr>', { desc = 'Undo tree' })
    end,
}
