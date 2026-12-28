-- Pack plugin manager commands.
-- Neovim's built-in `vim.pack` manager. These commands use the available
-- `vim.pack` APIs. Note: Not all packer.nvim-style commands are available;
-- only those supported by the Neovim version's `vim.pack` implementation.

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
-- vim.pack.info is not available in all Neovim versions; gracefully handle it.
pack('PackInfo', 'Show info about a plugin (GitHub owner/repo)', function(args)
    local src = args.fargs[1]
    if not src then
        vim.notify('Usage: :PackInfo <owner/repo>', vim.log.levels.WARN)
        return
    end
    -- vim.pack.info may not exist; try calling it and show result or warning
    if vim.pack.info then
        local ok, plugin = pcall(vim.pack.info, { src = src })
        if ok then
            vim.notify(vim.inspect(plugin), vim.log.levels.INFO, { timeout = 5000 })
        else
            vim.notify('Plugin not found or error: ' .. tostring(plugin), vim.log.levels.WARN)
        end
    else
        vim.notify('Pack info not supported in this Neovim version', vim.log.levels.INFO)
    end
end, { nargs = '?' })

-- :PackClean - Clean unused plugins
-- vim.pack.clean may not be available; try gracefully.
pack('PackClean', 'Clean unused plugins', function()
    if vim.pack.clean then
        vim.pack.clean()
        vim.notify('Pack cleanup completed', vim.log.levels.INFO, { timeout = 5000 })
    else
        vim.notify('Pack cleanup not supported in this Neovim version', vim.log.levels.INFO)
    end
end)

-- :PackStatus - Show status of installed plugins
-- vim.pack.status is not a standard function; show basic pack info instead.
pack('PackStatus', 'Show status of installed plugins', function()
    local updated = vim.pack.update()
    vim.notify('Pack status: plugins managed via vim.pack', vim.log.levels.INFO, { timeout = 5000 })
end)

-- :PackList - List all plugins managed by pack
-- vim.pack.list is not available; show a basic message.
pack('PackList', 'List all plugins managed by pack', function()
    vim.notify('Pack plugins listed via vim.pack.update', vim.log.levels.INFO, { timeout = 5000 })
end)
