-- The editor's side of sh/env.sh. All installing happens in that script; this file
-- only asks it what is missing (in the background) and opens it in a terminal.
local script = vim.fn.stdpath('config') .. '/sh/env.sh'
local ignored = vim.fn.stdpath('state') .. '/setup-ignored'

local function run(args)
    vim.cmd('botright 15new')
    local command = vim.list_extend({ 'sh', script }, args)
    vim.fn.jobstart(command, {
        term = true,
        on_exit = function()
            vim.notify('sh/env.sh finished. Restart Neovim to apply changes.')
        end,
    })
    vim.cmd.startinsert()
end

vim.api.nvim_create_user_command('Env', function(opts)
    run(#opts.fargs > 0 and opts.fargs or { 'status' })
end, {
    nargs = '*',
    complete = function(_, line)
        if #vim.split(line, '%s+') <= 2 then
            return { 'status', 'enable', 'disable', 'prepare', 'install' }
        end
        local names = vim.fn.systemlist({ 'sh', script, 'names' })
        return names
    end,
    desc = 'Optional features and their tools (sh/env.sh)',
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
