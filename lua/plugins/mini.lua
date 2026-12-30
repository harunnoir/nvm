-- mini.nvim: one plugin, several small tools. Only these modules are used.
-- (mini.statusline is set up in after/plugin/statusline.lua.)
return {
    'nvim-mini/mini.nvim',
    config = function()
        -- Text objects: va) vi" vaf and so on, across up to 300 lines.
        require('mini.ai').setup({ n_lines = 300 })

        require('mini.pairs').setup()

        -- mini.surround defaults: sa add, sd delete, sr replace, sf/sF find,
        -- sh highlight. Flash uses gs/gS so these s-prefixed maps stay available.
        require('mini.surround').setup()

        -- Interactive alignment: ga / gA in Normal and Visual mode (gA previews).
        require('mini.align').setup()

        -- File and LSP-kind glyphs for oil, snacks and completion.
        local icons = require('mini.icons')
        icons.setup()
        icons.mock_nvim_web_devicons()
        icons.tweak_lsp_kind()

        -- Pause after <leader> (or g, z, [, ]) and see the keys that follow.
        local clue = require('mini.clue')
        local features = require('config.features')
        local optional = {}
        for _, g in ipairs({
            { '42', '4', '+42 school' },
            { 'ai', '9', '+99 (AI)' },
            { 'ai', 'e', '+explain (Wtf)' },
            { 'python', 'p', '+python (uv)' },
        }) do
            if features.has(g[1]) then
                optional[#optional + 1] = { mode = 'n', keys = '<Leader>' .. g[2], desc = g[3] }
            end
        end

        clue.setup({
            triggers = {
                { mode = 'n', keys = '<Leader>' },
                { mode = 'x', keys = '<Leader>' },
                { mode = 'n', keys = 'g' },
                { mode = 'n', keys = 'z' },
                { mode = 'n', keys = '[' },
                { mode = 'n', keys = ']' },
            },
            clues = {
                optional,
                -- Names for the <leader> groups. Add one when you add a group.
                { mode = 'n', keys = '<Leader>a', desc = '+whole buffer' },
                { mode = 'n', keys = '<Leader>b', desc = '+buffers' },
                { mode = 'n', keys = '<Leader>c', desc = '+code' },
                { mode = 'n', keys = '<Leader>f', desc = '+find/files' },
                { mode = 'n', keys = '<Leader>g', desc = '+git' },
                { mode = 'n', keys = '<Leader>h', desc = '+finlfile' },
                { mode = 'n', keys = '<Leader>m', desc = '+marks' },
                { mode = 'n', keys = '<Leader>q', desc = '+problems' },
                { mode = 'n', keys = '<Leader>t', desc = '+toggles' },
                { mode = 'n', keys = '<Leader>u', desc = '+undo' },
                { mode = 'n', keys = '<Leader>w', desc = '+windows' },
                { mode = 'n', keys = '<Leader>x', desc = '+terminal' },
                clue.gen_clues.g(),
                clue.gen_clues.z(),
                clue.gen_clues.marks(),
                clue.gen_clues.registers(),
                clue.gen_clues.windows(),
            },
            window = { delay = 250 },
        })
    end,
}
