-- Startup setup menu. sh/install.sh and sh/env.sh do all installing; this file
-- detects a missing/old Neovim, runs those scripts in a terminal, and reopens
-- the menu with :Setup. It must stay compatible with older Neovim versions.
local M = {}

local config = vim.fn.stdpath('config')
local install_script = config .. '/sh/install.sh'
local env_script = config .. '/sh/env.sh'

local function state_dir()
    local ok, dir = pcall(function()
        return vim.fn.stdpath('state')
    end)
    if ok and type(dir) == 'string' and dir ~= '' then
        return dir
    end
    local xdg = os.getenv('XDG_STATE_HOME')
    if xdg and xdg ~= '' then
        return xdg .. '/nvim'
    end
    return (os.getenv('HOME') or vim.fn.expand('~')) .. '/.local/state/nvim'
end

local state = state_dir()
local status_file = state .. '/setup-status'
local legacy_home = state .. '/tools-home'

local function read_line(path)
    local file = io.open(path, 'r')
    if not file then
        return nil
    end
    local line = file:read('*l') or ''
    file:close()
    return (line:match('^%s*(.-)%s*$'))
end

function M.needed()
    local status = read_line(status_file)
    if status then
        return status ~= 'done'
    end
    -- Older installer runs only left tools-home; keep those healthy installs quiet.
    return vim.fn.filereadable(legacy_home) ~= 1
end

-- Keep Neovim from sourcing after/plugin, ftdetect and filetype files while it
-- is only showing the setup menu (they assume the 0.13 config/plugins loaded).
local function isolate()
    local root = vim.fn.fnamemodify(config, ':p'):gsub('/$', '')
    local after = root .. '/after'
    local kept = {}
    for entry in vim.o.runtimepath:gmatch('[^,]+') do
        local path = vim.fn.fnamemodify(entry, ':p'):gsub('/$', '')
        if path ~= root and path ~= after then
            kept[#kept + 1] = entry
        end
    end
    vim.o.runtimepath = table.concat(kept, ',')
end

local function terminal(command, on_exit)
    vim.cmd('tabnew')
    local job = vim.fn.jobstart(command, {
        term = true,
        on_exit = function(_, code)
            vim.schedule(function()
                if on_exit then
                    on_exit(code)
                end
            end)
        end,
    })
    if job <= 0 then
        vim.notify('Could not run ' .. table.concat(command, ' '), vim.log.levels.ERROR)
        return
    end
    vim.cmd('startinsert')
end

local function run_installer(old)
    terminal({ 'sh', install_script }, function(code)
        if code == 0 then
            if old then
                vim.notify(
                    'Installer finished. Quit and start Neovim again; add the PATH line above if nvim is still old.',
                    vim.log.levels.INFO
                )
            else
                vim.notify('Setup finished. Restart Neovim to apply it.', vim.log.levels.INFO)
            end
        else
            vim.notify(
                'Installer exited with status ' .. tostring(code) .. '. Run :Setup to try again.',
                vim.log.levels.WARN
            )
        end
    end)
end

local function choose_features()
    local ok, env = pcall(require, 'config.env')
    if ok and type(env.menu) == 'function' then
        env.menu()
        return
    end
    terminal({ 'sh', env_script, 'menu' }, function(code)
        if code == 0 then
            vim.notify('Feature selection finished. Restart Neovim to apply changes.', vim.log.levels.INFO)
        else
            vim.notify(
                'sh/env.sh exited with status ' .. tostring(code) .. '. Run :Setup to try again.',
                vim.log.levels.WARN
            )
        end
    end)
end

local function show_status()
    terminal({ 'sh', env_script, 'status' })
end

local function old_menu()
    local choices = {
        'Install Neovim 0.13+ and run setup',
        'Not now',
    }
    vim.ui.select(choices, {
        prompt = 'This config needs Neovim 0.13+. Run the installer? (:Setup reopens this menu)',
    }, function(choice)
        if choice == choices[1] then
            run_installer(true)
        end
    end)
end

local function first_run_menu()
    local choices = {
        'Run setup (tools, plugins, and optional features)',
        'Not now',
    }
    vim.ui.select(choices, {
        prompt = 'First-time setup needed. Run the installer? (:Setup reopens this menu)',
    }, function(choice)
        if choice == choices[1] then
            run_installer(false)
        end
    end)
end

local function main_menu()
    local choices = {
        'Run setup / repair installation',
        'Choose optional features',
        'Show feature and tool status',
        'Close',
    }
    vim.ui.select(choices, { prompt = 'Neovim setup' }, function(choice)
        if choice == choices[1] then
            run_installer(false)
        elseif choice == choices[2] then
            choose_features()
        elseif choice == choices[3] then
            show_status()
        end
    end)
end

local function on_ui(open)
    if vim.v.vim_did_enter == 1 and #vim.api.nvim_list_uis() > 0 then
        vim.schedule(open)
        return
    end
    vim.api.nvim_create_autocmd('UIEnter', {
        group = vim.api.nvim_create_augroup('config_setup_startup', { clear = true }),
        once = true,
        callback = function()
            if #vim.api.nvim_list_uis() > 0 then
                vim.schedule(open)
            end
        end,
    })
end

function M.start_old()
    isolate()
    on_ui(old_menu)
end

function M.start_first_run()
    isolate()
    on_ui(first_run_menu)
end

vim.api.nvim_create_user_command('Setup', function()
    if vim.fn.has('nvim-0.13') ~= 1 then
        old_menu()
    else
        main_menu()
    end
end, { desc = 'Open the setup and optional-features menu' })

return M
