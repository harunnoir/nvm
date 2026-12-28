-- Entry point: a table of contents. Edit the files it names, not this one.
vim.g.mapleader = ' '
-- vim.g.maplocalleader = ',' # NOTE: Default is \

if vim.fn.has('nvim-0.13') ~= 1 then
    vim.notify('This config needs Neovim 0.13+. Run sh/install.sh', vim.log.levels.ERROR)
    return
end

require('config.options')
require('config.autocmds')
require('config.plugins') -- installs and loads every file in lua/plugins/
require('config.pack') -- pack plugin manager commands
require('config.lsp')
require('config.keymaps') -- last, so it wins any conflict
require('config.neovide')
require('config.env') -- :Env, and a background check for missing tools
