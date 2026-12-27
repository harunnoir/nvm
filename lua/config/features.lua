-- Optional features. Nothing here is on until you ask: `:Env enable python` (or
-- `sh/env.sh enable python` in a shell). The choice is remembered on this machine,
-- one name per line. What each feature installs is listed in sh/env.sh.
local M = {}

-- Language servers each feature switches on (files in lsp/).
M.servers = {
    python = { 'basedpyright' },
    rust = { 'rust_analyzer' },
    go = { 'gopls' },
    web = { 'ts_ls', 'biome', 'html', 'cssls' },
    c = { 'clangd' },
    shell = { 'bashls' },
    solidity = { 'solidity' },
}

M.file = vim.fn.stdpath('state') .. '/features'

local enabled = {}
if vim.uv.fs_stat(M.file) then
    for _, name in ipairs(vim.fn.readfile(M.file)) do
        enabled[vim.trim(name)] = true
    end
end
-- sh/env.sh sets this to download the plugins of a feature without enabling it.
for name in (vim.env.NVIM_FEATURES or ''):gmatch('%S+') do
    enabled[name] = true
end

function M.has(name)
    return enabled[name] == true
end

return M
