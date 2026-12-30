-- Wtf.nvim: ask an AI tutor about the selected code. Answers are stored as JSON and
-- anchored to the code, so they survive edits and restarts. Part of the `ai` feature.
-- Keys: <leader>ea ask about the selection, <leader>eo open the conversation at the cursor,
-- <leader>el list conversations. Commands: :WtfAsk, :WtfOpen, :WtfList, :WtfArchive,
-- :WtfDelete.
if not require('config.features').has('ai') then
    return {}
end

return {
    { src = 'harunnoir/wtf.nvim' },
    config = function()
        --[[ require('wtf').setup({
            -- Reads OPENAI_API_KEY. Switch to 'ollama' or 'copilot' if you prefer;
            -- see :help wtf-providers.
            provider = 'openai',
        }) ]]

        require('wtf').setup({
            provider = 'copilot',
            providers = {
                copilot = {
                    model = 'gpt-4o', -- "auto" sends no model field
                    -- endpoint = nil, -- nil uses the API endpoint returned by token exchange
                    -- oauth_token = nil, -- string/function, or use existing credentials
                },
            },
            -- <leader>wo is "keep only this window", so Wtf lives under <leader>e.
            keymaps = {
                ask = '<leader>ea',
                open = '<leader>eo',
                list = '<leader>el',
            },
        })
    end,
}
