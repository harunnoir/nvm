-- Notes. zk manages plain Markdown files; Neovim provides linking,
-- navigation and editing integration.
if not require('config.features').has('notes') then
    return {}
end

return {
    { src = 'zk-org/zk-nvim' },
    config = function()
        require('zk').setup({
            picker = 'snacks_picker',
            lsp = {
                config = {
                    name = 'zk',
                    cmd = { 'zk', 'lsp' },
                    filetypes = { 'markdown' },
                },
                auto_attach = {
                    -- Without the zk program, every Markdown file would raise an error.
                    enabled = vim.fn.executable('zk') == 1,
                },
            },
        })
    end,
}
