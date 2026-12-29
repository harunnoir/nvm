-- File marks for quick navigation between files.
--
--   <leader>ma  mark or update the current file at the cursor
--   <leader>m1  jump to mark 1 (through <leader>m9)
--   <leader>mn  next mark
--   <leader>mp  previous mark
--   <leader>mc  clear all marks
--
-- Marks are saved in stdpath('data')/marks.json. Each slot stores the absolute
-- path, line and byte column; jumping clamps to the current buffer.
return {
    config = function()
        local api = vim.api
        local marks_file = vim.fn.stdpath('data') .. '/marks.json'
        local marks = {}

        local function slot_key(slot)
            return tostring(slot)
        end

        -- Keep only well-formed entries so a damaged or hand-edited file never
        -- breaks startup.
        local function load_marks()
            marks = {}
            local file = io.open(marks_file, 'r')
            if not file then
                return
            end
            local content = file:read('*all')
            file:close()
            local ok, data = pcall(vim.json.decode, content)
            if not ok or type(data) ~= 'table' then
                return
            end
            for slot = 1, 9 do
                local entry = data[slot_key(slot)]
                if type(entry) == 'table' and type(entry.path) == 'string' and entry.path ~= '' then
                    marks[slot_key(slot)] = {
                        path = entry.path,
                        line = math.max(1, math.floor(tonumber(entry.line) or 1)),
                        col = math.max(0, math.floor(tonumber(entry.col) or 0)),
                    }
                end
            end
        end

        local function save_marks()
            local dir = vim.fn.fnamemodify(marks_file, ':h')
            vim.fn.mkdir(dir, 'p')
            if vim.fn.isdirectory(dir) == 0 then
                vim.notify('Marks: cannot create ' .. dir, vim.log.levels.ERROR)
                return false
            end
            -- An empty Lua table encodes as a JSON array; keep the file an object.
            local payload = next(marks) and marks or vim.empty_dict()
            local ok, encoded = pcall(vim.json.encode, payload)
            if not ok then
                vim.notify('Marks: could not encode marks', vim.log.levels.ERROR)
                return false
            end
            local temp = marks_file .. '.tmp'
            local file, err = io.open(temp, 'w')
            if not file then
                vim.notify('Marks: could not write ' .. temp .. ': ' .. tostring(err), vim.log.levels.ERROR)
                return false
            end
            file:write(encoded)
            file:close()
            local renamed, rename_err = vim.uv.fs_rename(temp, marks_file)
            if not renamed then
                os.remove(temp)
                vim.notify('Marks: could not save ' .. marks_file .. ': ' .. tostring(rename_err), vim.log.levels.ERROR)
                return false
            end
            return true
        end

        local function current_path()
            local bufnr = api.nvim_get_current_buf()
            local name = api.nvim_buf_get_name(bufnr)
            if name == '' or vim.bo[bufnr].buftype ~= '' then
                return nil
            end
            return vim.fs.normalize(vim.fn.fnamemodify(name, ':p'))
        end

        local function mark_current()
            local path = current_path()
            if not path then
                vim.notify('Marks: current buffer is not a file', vim.log.levels.WARN)
                return
            end
            local cursor = api.nvim_win_get_cursor(0)
            local slot
            for candidate = 1, 9 do
                local entry = marks[slot_key(candidate)]
                if entry and entry.path == path then
                    slot = candidate
                    break
                end
            end
            if not slot then
                for candidate = 1, 9 do
                    if not marks[slot_key(candidate)] then
                        slot = candidate
                        break
                    end
                end
            end
            if not slot then
                vim.notify('Marks: all 9 slots are full (clear with <leader>mc)', vim.log.levels.WARN)
                return
            end
            local updated = marks[slot_key(slot)] ~= nil
            marks[slot_key(slot)] = { path = path, line = cursor[1], col = cursor[2] }
            if save_marks() then
                local name = vim.fn.fnamemodify(path, ':~:.')
                vim.notify((updated and 'Updated mark ' or 'Marked slot ') .. slot .. ': ' .. name, vim.log.levels.INFO)
            end
        end

        local function jump_to(slot)
            local entry = marks[slot_key(slot)]
            if not entry then
                vim.notify('Marks: slot ' .. slot .. ' is empty', vim.log.levels.WARN)
                return false
            end
            if vim.fn.filereadable(entry.path) == 0 then
                vim.notify('Marks: file for slot ' .. slot .. ' is not readable: ' .. entry.path, vim.log.levels.WARN)
                return false
            end
            if current_path() ~= entry.path then
                local ok, err = pcall(vim.cmd, 'edit ' .. vim.fn.fnameescape(entry.path))
                if not ok then
                    vim.notify('Marks: ' .. tostring(err), vim.log.levels.WARN)
                    return false
                end
            end
            local line_count = math.max(1, api.nvim_buf_line_count(0))
            local line = math.max(1, math.min(math.floor(entry.line or 1), line_count))
            local text = api.nvim_buf_get_lines(0, line - 1, line, false)[1] or ''
            local col = math.max(0, math.min(math.floor(entry.col or 0), math.max(#text - 1, 0)))
            api.nvim_win_set_cursor(0, { line, col })
            return true
        end

        local function cycle(direction)
            local slots = {}
            for slot = 1, 9 do
                if marks[slot_key(slot)] then
                    slots[#slots + 1] = slot
                end
            end
            if #slots == 0 then
                vim.notify('Marks: no marks set', vim.log.levels.WARN)
                return
            end
            local path = current_path()
            local index
            for i, slot in ipairs(slots) do
                if path and marks[slot_key(slot)].path == path then
                    index = i
                    break
                end
            end
            local target
            if not index then
                target = direction > 0 and slots[1] or slots[#slots]
            else
                target = slots[((index - 1 + direction) % #slots) + 1]
            end
            jump_to(target)
        end

        local function clear_marks()
            marks = {}
            if save_marks() then
                vim.notify('Marks: cleared', vim.log.levels.INFO)
            end
        end

        load_marks()

        local map = vim.keymap.set
        map('n', '<leader>ma', mark_current, { silent = true, desc = 'Mark or update current file' })
        for slot = 1, 9 do
            map('n', '<leader>m' .. slot, function()
                jump_to(slot)
            end, { silent = true, desc = 'Jump to mark ' .. slot })
        end
        map('n', '<leader>mn', function()
            cycle(1)
        end, { silent = true, desc = 'Next mark' })
        map('n', '<leader>mp', function()
            cycle(-1)
        end, { silent = true, desc = 'Previous mark' })
        map('n', '<leader>mc', clear_marks, { silent = true, desc = 'Clear all marks' })
    end,
}
