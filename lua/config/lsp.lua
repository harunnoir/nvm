-- Language servers. One file per server in lsp/ (Neovim reads them by itself);
-- this file only switches them on. A server is enabled only if its feature is on
-- (config/features.lua) and its binary exists. To add a language, drop a file in
-- lsp/ (copy lsp/gopls.lua) and list it there.

-- Completion needs to tell servers what it can display.
local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok, blink = pcall(require, 'blink.cmp')
if ok then
    capabilities = blink.get_lsp_capabilities(capabilities)
end
vim.lsp.config('*', { capabilities = capabilities, root_markers = { '.git' } })

-- Only the servers of enabled features, and only those that are installed.
local features = require('config.features')
for feature, servers in pairs(features.servers) do
    if features.has(feature) then
        for _, name in ipairs(servers) do
            local config = vim.lsp.config[name]
            if config and vim.fn.executable(config.cmd[1]) == 1 then
                vim.lsp.enable(name)
            end
        end
    end
end

local severity = vim.diagnostic.severity

vim.diagnostic.config({
    severity_sort = true,
    underline = true,
    -- Full messages as virtual lines under the current line; no inline text.
    virtual_text = false,
    virtual_lines = { current_line = true },
    float = { border = 'rounded', source = true },
    signs = {
        text = {
            [severity.ERROR] = '\u{f0159}', -- Nerd Fonts Material Design close-circle
            [severity.WARN] = '\u{f071}', -- Nerd Fonts Font Awesome warning triangle
            [severity.INFO] = '\u{f02fc}', -- Nerd Fonts Material Design information
            [severity.HINT] = '\u{f0335}', -- Nerd Fonts Material Design lightbulb
        },
    },
})

-- Neovim already maps grn (rename), gra (code action), grr (references),
-- gri (implementation), gO (symbols) and K (hover). These are the extras.
vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('config_lsp_attach', { clear = true }),
    desc = 'Buffer-local LSP keys',
    callback = function(event)
        local function map(lhs, rhs, desc)
            vim.keymap.set('n', lhs, rhs, { buffer = event.buf, silent = true, desc = desc })
        end
        map('gd', vim.lsp.buf.definition, 'Go to definition')
        map('gD', vim.lsp.buf.declaration, 'Go to declaration')
        map('<leader>ca', vim.lsp.buf.code_action, 'Code action')
        map('<leader>cr', vim.lsp.buf.rename, 'Rename symbol')
        map('<leader>cd', vim.diagnostic.open_float, 'Diagnostics on this line')
        map('<leader>ck', vim.lsp.buf.signature_help, 'Signature help')
    end,
})
