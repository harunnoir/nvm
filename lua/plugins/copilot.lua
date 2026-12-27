-- GitHub Copilot completions through Blink, without a second ghost-text UI.
-- Part of the `ai` feature (:Env enable ai). To keep 99 without Copilot, set
-- vim.g.copilot_enabled = false in config/options.lua.
if not require('config.features').has('ai') or vim.g.copilot_enabled == false then
    return {}
end
vim.g.copilot_enabled = true

return {
    'zbirenbaum/copilot.lua',
    'giuxtaposition/blink-cmp-copilot',
    config = function()
        require('copilot').setup({
            suggestion = { enabled = false },
            panel = { enabled = false },
        })
    end,
}
