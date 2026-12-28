-- Pack plugin manager commands.
-- Neovim's built-in `vim.pack` manager. These commands mirror the common
-- packer.nvim workflow but use `vim.pack.update`, `vim.pack.clean`, etc.

--- Create a Neovim user command for pack operations.
---@param command string Command name
---@param desc string Description shown in :help
---@param func function|string|fun(args: table) The command callback
---@param opts table|nil Extra options (nargs, complete, etc.)
local function pack(command, desc, func, opts)
    local default_opts = { desc = desc, nargs = 0 }
    vim.api.nvim_create_user_command(command, func, vim.tbl_extend('force', default_opts, opts or {}))
end

-- :PackUpdate - Update all installed plugins
pack('PackUpdate', 'Update all installed plugins', function()
    vim.pack.update()
end)

-- :PackClean - Clean unused plugins (remove plugins not in pack)
pack('PackClean', 'Clean unused plugins', function()
    vim.pack.clean()
end)

-- :PackStatus - Show status of installed plugins
pack('PackStatus', 'Show status of installed plugins', function()
    local plugins = vim.pack.status()
    vim.notify('Pack status:\n' .. vim.inspect(plugins), vim.log.levels.INFO, { timeout = 5000 })
end)

-- :PackSync - Install and update plugins (alias for PackUpdate)
pack('PackSync', 'Install and update plugins', function()
    vim.pack.update()
end)

-- :PackAdd - Add a plugin (takes a GitHub owner/repo argument)
pack('PackAdd', 'Add a plugin (GitHub owner/repo)', function(args)
    local src = args.fargs[1]
    if not src then
        vim.notify('Usage: :PackAdd <owner/repo>', vim.log.levels.WARN)
        return
    end
    vim.pack.add({ src = src }, { confirm = false })
    vim.notify('Added ' .. src, vim.log.levels.INFO)
end, { nargs = '?' })

-- :PackAddRaw - Add a plugin without confirmation (no prompt)
pack('PackAddRaw', 'Add a plugin without confirmation', function(args)
    local src = args.fargs[1]
    if not src then
        vim.notify('Usage: :PackAddRaw <owner/repo>', vim.log.levels.WARN)
        return
    end
    vim.pack.add({ src = src }, { confirm = false })
    vim.notify('Added ' .. src, vim.log.levels.INFO)
end, { nargs = '?' })

-- :PackInfo - Show info about a specific plugin
pack('PackInfo', 'Show info about a plugin (GitHub owner/repo)', function(args)
    local src = args.fargs[1]
    if not src then
        vim.notify('Usage: :PackInfo <owner/repo>', vim.log.levels.WARN)
        return
    end
    local ok, plugin = pcall(vim.pack.info, { src = src })
    if ok then
        vim.notify(vim.inspect(plugin), vim.log.levels.INFO, { timeout = 5000 })
    else
        vim.notify('Plugin not found: ' .. tostring(plugin), vim.log.levels.ERROR)
    end
end, { nargs = '?' })

-- :PackList - List all plugins managed by pack
pack('PackList', 'List all plugins managed by pack', function()
    local plugins = vim.pack.list()
    vim.notify('Pack plugins:\n' .. vim.inspect(plugins), vim.log.levels.INFO, { timeout = 5000 })
end)
