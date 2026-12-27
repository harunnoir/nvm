-- Ctrl-h/j/k/l move between Neovim splits and tmux panes as one grid.
-- The globals are set at load time, before the plugin reads them.
vim.g.tmux_navigator_no_mappings = 1
vim.g.tmux_navigator_preserve_zoom = 1

-- Programs that use Ctrl-h/j/k/l themselves; in a terminal they receive the key.
local keeps_keys = { nvim = true, vim = true, fzf = true, lazygit = true }

-- Name of the program in the foreground of the current terminal (Linux /proc).
local function foreground()
    local ok, pid = pcall(vim.fn.jobpid, vim.bo.channel)
    if not ok then
        return nil
    end
    local function first_line(path)
        local file = io.open(path)
        if not file then
            return nil
        end
        local line = file:read('*l')
        file:close()
        return line
    end
    -- After the ")" in /proc/<pid>/stat: state ppid pgrp session tty tpgid
    local stat = first_line('/proc/' .. pid .. '/stat')
    local tpgid = stat and stat:match('%) %S+ %S+ %S+ %S+ %S+ (%d+)')
    return tpgid and first_line('/proc/' .. tpgid .. '/comm')
end

return {
    'christoomey/vim-tmux-navigator',
    config = function()
        local moves = { h = 'Left', j = 'Down', k = 'Up', l = 'Right' }
        for key, direction in pairs(moves) do
            local lhs = '<C-' .. key .. '>'
            local command = '<cmd>TmuxNavigate' .. direction .. '<cr>'
            local desc = 'Focus ' .. direction:lower()
            vim.keymap.set('n', lhs, command, { silent = true, desc = desc })
            vim.keymap.set('t', lhs, function()
                return keeps_keys[foreground()] and lhs or command
            end, { expr = true, silent = true, desc = desc })
        end
        -- Ctrl-l now moves right, so Alt-l sends the shell its "clear screen".
        vim.keymap.set('t', '<A-l>', '<C-l>', { desc = 'Clear the terminal screen' })
    end,
}
