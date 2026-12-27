-- Linting for Python, and Norminette for 42 C files. Other languages are linted by their language server:
-- clippy through rust-analyzer, clang-tidy through clangd, Biome for JS/TS, and
-- gopls for Go. See lua/config/lsp.lua.
-- Runs on open, on save and on leaving insert mode, never per keystroke.
-- Turns lines like "Error: CODE (line: 3, col: 1):  message" into diagnostics.
local function parse_norminette(output)
    local diagnostics = {}
    for line in vim.gsplit(output, '\n') do
        local code, row, col, message = line:match('^%a+:%s+([%w_]+)%s+%(line:%s*(%d+),%s*col:%s*(%d+)%):%s*(.*)')
        if code and #diagnostics < 5 then
            diagnostics[#diagnostics + 1] = {
                lnum = tonumber(row) - 1,
                col = tonumber(col) - 1,
                code = code,
                message = message,
                severity = vim.diagnostic.severity.ERROR,
                source = 'norminette',
            }
        end
    end
    return diagnostics
end

return {
    'mfussenegger/nvim-lint',
    config = function()
        local lint = require('lint')
        local features = require('config.features')
        -- Types are checked by basedpyright (lua/config/lsp.lua); a second type
        -- checker would only show the same problem twice.
        lint.linters_by_ft = features.has('python') and { python = { 'flake8' } } or {}

        lint.linters.norminette = {
            cmd = 'norminette',
            args = { '--no-colors' },
            stdin = false,
            stream = 'stdout',
            ignore_exitcode = true,
            parser = parse_norminette,
        }
        -- Norminette reads the file on disk, so it runs on open and save only.
        vim.api.nvim_create_autocmd({ 'BufReadPost', 'BufWritePost' }, {
            group = vim.api.nvim_create_augroup('config_norminette', { clear = true }),
            pattern = { '*.c', '*.h' },
            desc = 'Run Norminette on 42 C files',
            callback = function()
                if features.has('42') and vim.fn.executable('norminette') == 1 then
                    lint.try_lint('norminette')
                end
            end,
        })

        -- FileType, not BufReadPost: on open, the filetype is not known yet at BufReadPost.
        vim.api.nvim_create_autocmd({ 'FileType', 'BufWritePost', 'InsertLeave' }, {
            group = vim.api.nvim_create_augroup('config_lint', { clear = true }),
            desc = 'Run the linters for this filetype',
            callback = function()
                lint.try_lint(nil, { ignore_errors = true })
            end,
        })
    end,
}
