-- Beancount: plain-text double-entry accounting.

if not require('config.features').has('beancount') then
    return {}
end
return {
    'hxueh/beancount.nvim',
    config = function()
        require('beancount').setup({})
    end,
}
