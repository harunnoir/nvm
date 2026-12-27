-- Run code: <leader>r runs the visual selection, or the whole buffer when
-- nothing is selected. The language comes from the filetype.
-- C++ uses the current GCC from sh/env.sh enable c (C++23) when it is installed.
local cxx = vim.fn.executable('g++-latest') == 1 and 'g++-latest -std=c++23' or 'c++'

local runners = {
    python = { ext = 'py', cmd = 'python3 {f}' },
    lua = { ext = 'lua', cmd = 'nvim -l {f}' },
    sh = { ext = 'sh', cmd = 'bash {f}' },
    bash = { ext = 'sh', cmd = 'bash {f}' },
    javascript = { ext = 'js', cmd = 'node {f}' },
    go = { ext = 'go', cmd = 'go run {f}' },
    rust = { ext = 'rs', cmd = 'rustc --edition 2021 {f} -o {f}.out && {f}.out' },
    -- Node 22.18+ runs TypeScript directly by stripping the types (no enums).
    typescript = { ext = 'ts', cmd = 'node {f}' },
    c = { ext = 'c', cmd = 'cc -Wall -Wextra -Werror {f} -o {f}.out && {f}.out' },
    cpp = { ext = 'cpp', cmd = cxx .. ' -Wall -Wextra -Werror {f} -o {f}.out && {f}.out' },
}

local function run_code()
    local runner = runners[vim.bo.filetype]
    if not runner then
        return vim.notify('No runner for filetype "' .. vim.bo.filetype .. '"', vim.log.levels.WARN)
    end

    local mode = vim.fn.mode()
    local lines
    if mode == 'v' or mode == 'V' or mode == '\22' then
        lines = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = mode })
        -- A selected block that is indented would be a syntax error on its own.
        lines = vim.split(vim.text.indent(0, table.concat(lines, '\n')), '\n')
        vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
    else
        lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
    end

    -- A saved file runs from where it is, so imports of its neighbours work.
    -- Selections, unsaved buffers and compiled languages use a temporary copy.
    local file = vim.api.nvim_buf_get_name(0)
    local in_place = (runner.ext == 'py' or runner.ext == 'sh' or runner.ext == 'js' or runner.ext == 'ts')
        and (mode == 'n')
        and not vim.bo.modified
        and vim.fn.filereadable(file) == 1
    if not in_place then
        file = vim.fn.tempname() .. '.' .. runner.ext
        vim.fn.writefile(lines, file)
    end
    local cmd = runner.cmd:gsub('{f}', function()
        return vim.fn.shellescape(file)
    end)

    vim.cmd('botright 12new')
    vim.fn.jobstart(cmd, { term = true })
    vim.cmd.startinsert()
end

vim.keymap.set({ 'n', 'x' }, '<leader>r', run_code, { desc = 'Run selection or buffer' })
