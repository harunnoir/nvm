-- Zen mode: <leader>z hides the editor chrome (numbers, signs, statusline) and brings it back,
-- in every window, whichever one you toggle it from.

local window_options = {
    number = false,
    relativenumber = false,
    signcolumn = 'no',
    foldcolumn = '0',
    cursorline = false,
    list = false,
    colorcolumn = '',
}
local global_options = { showmode = false, laststatus = 0, ruler = false, showcmd = false }

local zen_enabled = false
local saved_global, saved_default, saved_window = {}, {}, {}

local function windows()
    return vim.tbl_filter(function(win)
        return vim.api.nvim_win_get_config(win).relative == ''
            and vim.bo[vim.api.nvim_win_get_buf(win)].buftype ~= 'terminal'
    end, vim.api.nvim_list_wins())
end

local function zen_mode()
    zen_enabled = not zen_enabled

    if zen_enabled then
        saved_window = {}
        for name, value in pairs(global_options) do
            saved_global[name] = vim.go[name]
            vim.go[name] = value
        end
        for _, win in ipairs(windows()) do
            saved_window[win] = {}
            for name in pairs(window_options) do
                saved_window[win][name] = vim.wo[win][name]
            end
        end
        for name, value in pairs(window_options) do
            saved_default[name] = vim.go[name]
            for _, win in ipairs(windows()) do
                vim.wo[win][name] = value
            end
            vim.go[name] = value
        end
    else
        for name, value in pairs(global_options) do
            vim.go[name] = saved_global[name]
        end
        for name in pairs(window_options) do
            -- A window opened during zen mode has nothing saved: give it the defaults.
            for _, win in ipairs(windows()) do
                local value = (saved_window[win] or saved_default)[name]
                vim.wo[win][name] = value
            end
            vim.go[name] = saved_default[name]
        end
    end

    vim.notify('Zen mode ' .. (zen_enabled and 'enabled 🧘' or 'disabled'))
end

vim.keymap.set('n', '<leader>z', zen_mode, { desc = 'Toggle Zen Mode' })
