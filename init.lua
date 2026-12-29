-- Entry point: a table of contents. Edit the files it names, not this one.
vim.g.mapleader = ' '
-- vim.g.maplocalleader = ',' # NOTE: Default is \

local setup = require('config.setup') -- :Setup, and the first-run/bootstrap menu
if vim.fn.has('nvim-0.13') ~= 1 then
    setup.start_old()
    return
end

require('config.options')
if vim.env.NVIM_INSTALL == nil and setup.needed() then
    setup.start_first_run()
    return
end

require('config.autocmds')
require('config.plugins') -- installs and loads every file in lua/plugins/
require('config.lsp')
require('config.keymaps') -- last, so it wins any conflict
require('config.neovide')
require('config.env') -- :Env, and a background check for missing tools
