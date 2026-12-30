-- The editor's side of sh/env.sh. All installing happens in that script; this
-- file opens the feature menu, runs requested shell commands in a terminal, and
-- asks about missing tools in the background.
local M = {}

local script = vim.fn.stdpath('config') .. '/sh/env.sh'
local ignored = vim.fn.stdpath('state') .. '/setup-ignored'

local function run(args, opts)
    opts = opts or {}
    vim.cmd('botright 15new')
    local command = vim.list_extend({ 'sh', script }, args)
    local job = vim.fn.jobstart(command, {
        term = true,
        on_exit = function(_, code)
            if opts.quiet then
                return
            end
            vim.schedule(function()
                if code == 0 then
                    vim.notify('sh/env.sh finished. Restart Neovim to apply changes.')
                else
                    vim.notify('sh/env.sh exited with status ' .. tostring(code) .. '.', vim.log.levels.WARN)
                end
            end)
        end,
    })
    if job <= 0 then
        vim.notify('Could not run sh/env.sh', vim.log.levels.ERROR)
        return
    end
    vim.cmd.startinsert()
end

local function trim(text)
    return (text:gsub('^%s+', ''):gsub('%s+$', ''))
end

local function split_tabs(line)
    local fields = {}
    local start = 1
    while true do
        local tab = line:find('\t', start, true)
        if not tab then
            fields[#fields + 1] = line:sub(start)
            break
        end
        fields[#fields + 1] = line:sub(start, tab - 1)
        start = tab + 1
    end
    return fields
end

local function read_features()
    local result = vim.system({ 'sh', script, 'list' }, { text = true }):wait()
    if result.code ~= 0 then
        vim.notify('Could not read features: ' .. trim(result.stderr or ''), vim.log.levels.ERROR)
        return nil
    end
    local list = {}
    for line in (result.stdout or ''):gmatch('[^\r\n]+') do
        local fields = split_tabs(line)
        if #fields >= 4 then
            list[#list + 1] = {
                kind = 'feature',
                name = fields[1],
                on = fields[2] == 'on',
                missing = fields[3],
                note = fields[4],
            }
        end
    end
    if #list == 0 then
        vim.notify('Could not read features from sh/env.sh list', vim.log.levels.ERROR)
        return nil
    end
    return list
end

local function feature_text(item, width)
    local state = item.on and '[on]' or '[off]'
    local text = state .. string.rep(' ', 5 - #state + 1) .. item.name
    if #item.name < width then
        text = text .. string.rep(' ', width - #item.name)
    end
    text = text .. '  ' .. item.note
    if item.on and item.missing ~= '' then
        text = text .. '  (missing: ' .. item.missing .. ')'
    end
    return text
end

local function choose_feature(item)
    local actions = {}
    if item.on then
        actions[#actions + 1] = {
            label = 'Disable ' .. item.name .. ' (keep installed tools)',
            args = { 'disable', item.name },
        }
        if item.missing ~= '' then
            actions[#actions + 1] = {
                label = 'Install missing tools for ' .. item.name,
                args = { 'enable', item.name },
            }
        end
    else
        actions[#actions + 1] = {
            label = 'Enable ' .. item.name,
            args = { 'enable', item.name },
        }
    end
    actions[#actions + 1] = {
        label = 'Prepare ' .. item.name .. ' (download tools, plugins, parsers)',
        args = { 'prepare', item.name },
    }
    actions[#actions + 1] = {
        label = 'Remove ' .. item.name .. ' (disable and uninstall tools, plugins, parsers)',
        args = { 'remove', item.name },
    }
    actions[#actions + 1] = { label = 'Back', back = true }

    vim.ui.select(actions, {
        prompt = item.name .. (item.on and ' (on)' or ' (off)'),
        format_item = function(action)
            return action.label
        end,
    }, function(action)
        if not action then
            return
        elseif action.back then
            vim.schedule(function()
                M.menu()
            end)
        elseif action.args then
            run(action.args)
        end
    end)
end

function M.menu()
    local list = read_features()
    if not list then
        return
    end
    local width = 0
    for _, item in ipairs(list) do
        width = math.max(width, #item.name)
    end
    local items = {}
    for _, item in ipairs(list) do
        items[#items + 1] = item
    end
    items[#items + 1] = { kind = 'action', action = 'install', label = 'Install missing tools for enabled features' }
    items[#items + 1] = { kind = 'action', action = 'status', label = 'Show full feature and tool status' }
    items[#items + 1] = { kind = 'action', action = 'close', label = 'Close' }

    vim.ui.select(items, {
        prompt = 'Optional features',
        format_item = function(item)
            if item.kind == 'feature' then
                return feature_text(item, width)
            end
            return item.label
        end,
    }, function(item)
        if not item or item.action == 'close' then
            return
        elseif item.kind == 'feature' then
            choose_feature(item)
        elseif item.action == 'install' then
            run({ 'install' })
        elseif item.action == 'status' then
            run({ 'status' }, { quiet = true })
        end
    end)
end

vim.api.nvim_create_user_command('Env', function(opts)
    local args = opts.fargs
    if #args == 0 or args[1] == 'menu' then
        M.menu()
    else
        run(args, { quiet = args[1] == 'status' or args[1] == 'help' })
    end
end, {
    nargs = '*',
    complete = function(_, line)
        if #vim.split(line, '%s+') <= 2 then
            return { 'status', 'enable', 'disable', 'remove', 'prepare', 'install', 'menu' }
        end
        local names = vim.fn.systemlist({ 'sh', script, 'names' })
        return names
    end,
    desc = 'Optional features: open the feature menu or run a sh/env.sh command',
})

local function offer(result)
    if result.code ~= 0 then
        return
    end
    local skip = {}
    if vim.uv.fs_stat(ignored) then
        for _, name in ipairs(vim.fn.readfile(ignored)) do
            skip[name] = true
        end
    end
    local raw_missing = vim.split(result.stdout or '', '%s+', { trimempty = true })
    local missing = {}
    for _, name in ipairs(raw_missing) do
        -- sh/env.sh reports parsers as friendly tree-sitter(name) labels; raw
        -- parser_* names are internal and ignored if they ever appear.
        if not name:match('^parser_') and not skip[name] then
            missing[#missing + 1] = name
        end
    end
    if #missing == 0 then
        return
    end
    local never = "Don't ask about these again"
    vim.ui.select({ 'Install (shows the plan first)', 'Not now', never }, {
        prompt = 'Missing tools: ' .. table.concat(missing, ', '),
    }, function(choice)
        if choice == never then
            vim.fn.mkdir(vim.fs.dirname(ignored), 'p')
            vim.fn.writefile(missing, ignored, 'a')
        elseif choice and choice:match('^Install') then
            run({ 'install' })
        end
    end)
end

vim.api.nvim_create_autocmd('UIEnter', {
    group = vim.api.nvim_create_augroup('config_env', { clear = true }),
    once = true,
    desc = 'Offer to install missing tools',
    callback = function()
        vim.system({ 'sh', script, 'check' }, { text = true }, vim.schedule_wrap(offer))
    end,
})

return M
