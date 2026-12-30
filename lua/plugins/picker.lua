-- Snacks: the fuzzy picker, terminals, notifications.
-- Only the pieces used are switched on; Snacks has many more.
return {
    'folke/snacks.nvim',
    config = function()
        require('snacks').setup({
            bigfile = { enabled = true },
            quickfile = { enabled = true },
            input = {
                enabled = true,
                icon = '\u{f0349} ', -- Nerd Fonts Material Design magnify
            },
            notifier = {
                enabled = true,
                timeout = 2500,
                icons = {
                    error = '\u{f0159} ', -- Nerd Fonts Material Design close-circle
                    warn = '\u{f071} ', -- Nerd Fonts Font Awesome warning triangle
                    info = '\u{f02fc} ', -- Nerd Fonts Material Design information
                },
            },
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
            picker = {
                enabled = true,
                ui_select = true,
                layout = { preset = 'ivy', cycle = true },
                prompt = '\u{f46b} ', -- Nerd Fonts Octicons telescope
                -- Active toggle indicators in the picker footer.
                toggles = {
                    follow = '\u{f0208}', -- Nerd Fonts Material Design eye
                    hidden = '\u{f0209}', -- Nerd Fonts Material Design eye-off
                    ignored = '\u{e668}', -- Nerd Fonts Seti ignored
                    modified = '\u{f03eb}', -- Nerd Fonts Material Design pencil
                    regex = '\u{f0451}', -- Nerd Fonts Material Design regex
                },
                icons = {
                    ui = {
                        selected = '\u{ea71} ', -- Nerd Fonts Codicons circle-filled
                        unselected = '\u{eabc} ', -- Nerd Fonts Codicons circle
                    },
                    diagnostics = {
                        Error = '\u{f0159} ', -- Nerd Fonts Material Design close-circle
                        Warn = '\u{f071} ', -- Nerd Fonts Font Awesome warning triangle
                        Info = '\u{f02fc} ', -- Nerd Fonts Material Design information
                        Hint = '\u{f0335} ', -- Nerd Fonts Material Design lightbulb
                    },
                    -- Same Material Design set as blink.cmp, plus fills for Snacks-only kinds.
                    kinds = {
                        Array = '\u{f0168} ',
                        Boolean = '\u{f0a19} ',
                        Class = '\u{f0831} ',
                        Color = '\u{f03d8} ',
                        Control = '\u{f0169} ',
                        Collapsed = '\u{f0142} ',
                        Constant = '\u{f03ff} ',
                        Constructor = '\u{f0493} ',
                        Copilot = '\u{f06a9} ',
                        Enum = '\u{f0558} ',
                        EnumMember = '\u{f0558} ',
                        Event = '\u{f0241} ',
                        Field = '\u{f0722} ',
                        File = '\u{f0219} ',
                        Folder = '\u{f024b} ',
                        Function = '\u{f0295} ',
                        Interface = '\u{f0e8} ',
                        Key = '\u{f0306} ',
                        Keyword = '\u{f030b} ',
                        Method = '\u{f01a7} ',
                        Module = '\u{f03d7} ',
                        Namespace = '\u{f10d6} ',
                        Null = '\u{f07e2} ',
                        Number = '\u{f03a0} ',
                        Object = '\u{f01a6} ',
                        Operator = '\u{f0195} ',
                        Package = '\u{f03d7} ',
                        Property = '\u{f0722} ',
                        Reference = '\u{f0207} ',
                        Snippet = '\u{f0a6b} ',
                        String = '\u{f0173} ',
                        Struct = '\u{f0645} ',
                        Text = '\u{f027f} ',
                        TypeParameter = '\u{f0172} ',
                        Unit = '\u{f046d} ',
                        Unknown = '\u{f0625} ',
                        Value = '\u{f03a0} ',
                        Variable = '\u{f002b} ',
                    },
                },
            },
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
