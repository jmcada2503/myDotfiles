-- Editable popup for the CSV row under the cursor.
-- One buffer line per cell; column headers are virtual lines (cursor skips them).
-- :w writes changes back to the CSV buffer; q / <Esc> closes.
-- Newlines inside a cell are shown as a literal \n.

-- Parse one record starting at buffer line `lnum` (1-based).
-- Returns fields ({ value, raw }) and the last buffer line of the record.
local function parse_record(bufnr, lnum, delim, quote)
    local last = vim.api.nvim_buf_line_count(bufnr)
    local fields, buf, in_quotes = {}, {}, false
    local raw_lines, field_raw = {}, {}
    local end_lnum = lnum
    while end_lnum <= last do
        local line = vim.api.nvim_buf_get_lines(bufnr, end_lnum - 1, end_lnum, false)[1]
        table.insert(raw_lines, line)
        local i, n = 1, #line
        while i <= n do
            local c = line:sub(i, i)
            if in_quotes then
                if c == quote and line:sub(i + 1, i + 1) == quote then
                    table.insert(buf, quote)
                    table.insert(field_raw, quote .. quote)
                    i = i + 1
                elseif c == quote then
                    in_quotes = false
                    table.insert(field_raw, c)
                else
                    table.insert(buf, c)
                    table.insert(field_raw, c)
                end
            elseif c == quote then
                in_quotes = true
                table.insert(field_raw, c)
            elseif line:sub(i, i + #delim - 1) == delim then
                table.insert(fields, { value = table.concat(buf), raw = table.concat(field_raw) })
                buf, field_raw = {}, {}
                i = i + #delim - 1
            else
                table.insert(buf, c)
                table.insert(field_raw, c)
            end
            i = i + 1
        end
        if not in_quotes or end_lnum == last then break end
        table.insert(buf, "\n")
        table.insert(field_raw, "\n")
        end_lnum = end_lnum + 1
    end
    table.insert(fields, { value = table.concat(buf), raw = table.concat(field_raw) })
    return fields, end_lnum
end

local function serialize(value, delim, quote)
    local needs = value:find(delim, 1, true) or value:find(quote, 1, true) or value:find("\n", 1, true)
        or value:match("^%s") or value:match("%s$")
    if not needs then return value end
    return quote .. value:gsub(vim.pesc(quote), quote .. quote) .. quote
end

local function encode(v) return (v:gsub("\n", "\\n")) end
local function decode(v) return (v:gsub("\\n", "\n")) end

local function show_row()
    local src = vim.api.nvim_get_current_buf()
    if not (package.loaded["csvview"] and require("csvview").is_enabled(src)) then
        vim.notify("CsvView is not enabled (toggle with <leader>cv)", vim.log.levels.WARN)
        return
    end

    local util = require("csvview.util")
    local opts = require("csvview.config").options
    local quote = util.resolve_quote_char(src, opts)
    local delim = util.resolve_delimiter(src, opts, quote)
    local header_lnum = util.resolve_header_lnum(src, opts, delim, quote)

    local lnum = vim.api.nvim_win_get_cursor(0)[1]
    local fields = parse_record(src, lnum, delim, quote)
    local headers = header_lnum and parse_record(src, header_lnum, delim, quote) or {}

    local lines = {}
    for i, f in ipairs(fields) do lines[i] = encode(f.value) end

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].buftype = "acwrite"
    vim.bo[buf].bufhidden = "wipe"
    vim.bo[buf].modified = false
    vim.api.nvim_buf_set_name(buf, "csvrow://" .. src .. "/" .. lnum)

    -- Header labels as virtual lines above each cell.
    local ns = vim.api.nvim_create_namespace("csv_row_popup")
    local function draw_headers()
        vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
        local count = vim.api.nvim_buf_line_count(buf)
        for i = 1, math.min(count, #fields) do
            local h = headers[i] and headers[i].value ~= "" and headers[i].value or ("Column " .. i)
            local vl = { { { h, "Title" } } }
            if i > 1 then table.insert(vl, 1, { { "" } }) end
            vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, { virt_lines = vl, virt_lines_above = true })
        end
    end
    draw_headers()

    local width = math.min(100, vim.o.columns - 4)
    local max_height = vim.o.lines - 6
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = 1,
        row = 2,
        col = math.floor((vim.o.columns - width) / 2),
        border = "rounded",
        title = " Row " .. lnum .. " ",
        title_pos = "center",
        footer = " :w apply · q close ",
        footer_pos = "center",
    })
    for opt, val in pairs({ wrap = true, linebreak = true, breakindent = true, number = false,
        relativenumber = false, signcolumn = "no", cursorline = true }) do
        vim.wo[win][opt] = val
    end
    local height = vim.api.nvim_win_text_height(win, {}).all
    vim.api.nvim_win_set_height(win, math.min(height, max_height))
    vim.fn.winrestview({ topfill = 1 }) -- show the first header above line 1

    -- :w -> write cells back into the CSV buffer (not to disk).
    vim.api.nvim_create_autocmd("BufWriteCmd", {
        buffer = buf,
        callback = function()
            local new = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
            if #new ~= #fields then
                vim.notify(("Expected %d cells (one per line), found %d. Not applied."):format(#fields, #new),
                    vim.log.levels.ERROR)
                return
            end
            -- Re-read the record: the CSV may have changed since the popup opened.
            local cur, end_lnum = parse_record(src, lnum, delim, quote)
            if #cur ~= #fields then
                vim.notify("Row changed in the CSV since the popup opened. Not applied.", vim.log.levels.ERROR)
                return
            end
            local parts = {}
            for i, f in ipairs(cur) do
                local value = decode(new[i])
                parts[i] = value == f.value and f.raw or serialize(value, delim, quote)
            end
            local record = vim.split(table.concat(parts, delim), "\n")
            vim.api.nvim_buf_set_lines(src, lnum - 1, end_lnum, false, record)
            fields = parse_record(src, lnum, delim, quote)
            vim.bo[buf].modified = false
            vim.notify("Row " .. lnum .. " updated (save the CSV to keep it)")
        end,
    })

    -- Keep header labels in place while editing.
    vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, { buffer = buf, callback = draw_headers })

    local function close()
        if vim.bo[buf].modified then
            vim.notify("Unapplied changes: :w to apply, Q to discard", vim.log.levels.WARN)
            return
        end
        vim.api.nvim_win_close(win, true)
    end
    vim.keymap.set("n", "q", close, { buffer = buf, nowait = true })
    vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true })
    vim.keymap.set("n", "Q", function() vim.api.nvim_win_close(win, true) end, { buffer = buf, nowait = true })
    -- Enter in insert mode would split a cell into two; block it.
    vim.keymap.set("i", "<CR>", "<Nop>", { buffer = buf })
end

vim.keymap.set("n", "<leader>cr", show_row, { desc = "Edit CSV row in popup" })
