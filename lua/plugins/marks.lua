-- Simple file marks for quick navigation
-- Usage:
--   <leader>ma  - Mark current file
--   <leader>m1  - Jump to mark 1
--   <leader>m2  - Jump to mark 2
--   etc up to mark 9
--   <leader>mc  - Clear all marks
--   <leader>mn  - Next mark
--   <leader>mp  - Previous mark
--
-- Marks are stored in ~/.local/share/nvim/marks.json
return {
    'nvim-lua/plenary.nvim',
    config = function()
        local marks_file = vim.fn.stdpath('data') .. '/marks.json'
        local marks = {}

        -- Load marks from file
        local function load_marks()
            local f = io.open(marks_file, 'r')
            if f then
                local content = f:read('*all')
                f:close()
                marks = vim.json.decode(content)
                if not marks then
                    marks = {}
                end
            end
        end

        -- Save marks to file
        local function save_marks()
            local f = io.open(marks_file, 'w')
            if f then
                f:write(vim.json.encode(marks))
                f:close()
            end
        end

        -- Mark current buffer
        local function mark_buffer()
            local bufnr = vim.api.nvim_get_current_buf()
            local buf_name = vim.api.nvim_buf_get_name(bufnr)
            if buf_name and buf_name ~= '' then
                -- Use relative path for consistency
                local rel_name = vim.fn.fnamemodify(buf_name, ':.')
                marks[tostring(rel_name)] = vim.api.nvim_get_current_line()
                save_marks()
                vim.notify('Marked: ' .. buf_name, vim.log.levels.INFO)
            else
                vim.notify('No file name for current buffer', vim.log.levels.WARN)
            end
        end

        -- Jump to mark
        local function jump_to_mark(indent)
            local mark_key = tostring(indent)
            local buf_name = marks[mark_key]
            if buf_name then
                -- Find or open the marked buffer
                local found_buf = nil
                for _, b in ipairs(vim.api.nvim_list_bufs()) do
                    local name = vim.api.nvim_buf_get_name(b)
                    if name and name == buf_name then
                        found_buf = b
                        break
                    end
                end
                if found_buf then
                    vim.api.nvim_set_current_buf(found_buf)
                else
                    -- Open the file
                    vim.cmd('edit ' .. vim.fn.fnameescape(buf_name))
                end
                vim.notify('Jumped to mark ' .. indent, vim.log.levels.INFO)
            else
                vim.notify('Mark ' .. indent .. ' not found', vim.log.levels.WARN)
            end
        end

        -- Clear all marks
        local function clear_marks()
            marks = {}
            save_marks()
            vim.notify('All marks cleared', vim.log.levels.INFO)
        end

        -- Setup keymaps
        local map = vim.keymap.set

        -- Mark current file (<leader>ma)
        map('n', '<leader>ma', mark_buffer, { silent = true, desc = 'Mark current file' })

        -- Jump to marks 1-9
        for i = 1, 9 do
            map('n', '<leader>m' .. i, function()
                jump_to_mark(i)
            end, { silent = true, desc = 'Jump to mark ' .. i })
        end

        -- Clear all marks (<leader>mc)
        map('n', '<leader>mc', clear_marks, { silent = true, desc = 'Clear all marks' })

        -- Load marks on setup
        load_marks()
    end,
}
