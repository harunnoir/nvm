-- Snacks: the fuzzy picker, terminals, notifications.
-- Only the pieces used are switched on; Snacks has many more.
return {
    'folke/snacks.nvim',
    config = function()
        require('snacks').setup({
            bigfile = { enabled = true },
            quickfile = { enabled = true },
            input = { enabled = true },
            notifier = { enabled = true, timeout = 2500 },
            bufdelete = { enabled = true },
            terminal = { enabled = true },
            statuscolumn = {
                enabled = true,

                -- Left and right component priority.
                left = { 'mark', 'sign' },
                right = { 'fold', 'git' },

                folds = {
                    open = true,
                    git_hl = true,
                },

                git = {
                    patterns = {
                        'GitSign',
                        'MiniDiffSign',
                    },
                },

                refresh = 50,
            },
            indent = { enabled = true },
            scope = { enabled = true },
            words = { enabled = true },
            scratch = { enabled = true },
            explorer = {
                enabled = false,
                replace_netrw = false,
            },
            -- ui_select makes vim.ui.select use the same picker.
            picker = { enabled = true, ui_select = true, layout = { preset = 'ivy', cycle = true } },
        })

        local function map(modes, lhs, rhs, desc)
            vim.keymap.set(modes, lhs, rhs, { silent = true, desc = desc })
        end

        -- Find.
        map('n', '<leader>ff', function()
            Snacks.picker.files()
        end, 'Find files')
        map('n', '<leader>fg', function()
            Snacks.picker.grep()
        end, 'Grep the project')
        map({ 'n', 'x' }, '<leader>fw', function()
            Snacks.picker.grep_word()
        end, 'Grep the word under the cursor')
        map('n', '<leader>fr', function()
            Snacks.picker.recent()
        end, 'Recent files')
        map('n', '<leader>fh', function()
            Snacks.picker.help()
        end, 'Help tags')
        map('n', '<leader>fk', function()
            Snacks.picker.keymaps()
        end, 'Keymaps')
        map('n', '<leader>fc', function()
            Snacks.picker.files({ cwd = vim.fn.stdpath('config'), title = 'Config files' })
        end, 'Config files')
        map('n', '<leader>ft', function()
            Snacks.picker.grep({ search = 'TODO|FIXME|HACK' })
        end, 'TODO comments')
        if vim.fn.executable('zoxide') == 1 then
            map('n', '<leader>fz', function()
                Snacks.picker.zoxide({
                    title = 'Zoxide directories',
                    confirm = function(picker, item)
                        picker:close()
                        if not item or not item.file then
                            return
                        end
                        vim.fn.chdir(item.file)
                        require('oil').open(item.file)
                    end,
                })
            end, 'Zoxide directories')
        end

        -- Buffers.
        map('n', '<leader>bb', function()
            Snacks.picker.buffers()
        end, 'Buffers')
        map('n', '<leader>bd', function()
            Snacks.bufdelete()
        end, 'Delete buffer')
        map('n', '<leader>bo', function()
            Snacks.bufdelete.other()
        end, 'Delete other buffers')

        -- Problems.
        map('n', '<leader>qq', function()
            Snacks.picker.diagnostics()
        end, 'Workspace diagnostics')
        map('n', '<leader>qb', function()
            Snacks.picker.diagnostics_buffer()
        end, 'Buffer diagnostics')
        map('n', '<leader>qs', function()
            Snacks.picker.lsp_symbols()
        end, 'Symbols in this file')
        map('n', '<leader>ql', function()
            Snacks.picker.lsp_workspace_symbols()
        end, 'Symbols in the workspace')
        map('n', '<leader>qf', function()
            Snacks.picker.qflist()
        end, 'Quickfix list')

        -- Persistent terminal with switchable layouts.
        require('config.terminal').setup()
    end,
}
