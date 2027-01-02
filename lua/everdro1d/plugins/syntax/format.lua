local function format_operator(type)
    local start_pos = vim.api.nvim_buf_get_mark(0, "[")
    local end_pos = vim.api.nvim_buf_get_mark(0, "]")

    require("conform").format({
        async = true,
        lsp_format = "fallback",
        range = {
            start = { start_pos[1], type == "line" and 0 or start_pos[2] },
            ["end"] = { end_pos[1], end_pos[2] },
        },
    })
end

_G._conform_format_operator = format_operator

local function toggle_autoformat()
    vim.g.disable_autoformat = not vim.g.disable_autoformat
    local state = vim.g.disable_autoformat and "disabled" or "enabled"
    vim.notify("Format on save " .. state .. " (session)", vim.log.levels.INFO)
end

local function record_line_alignment(line)
    local gaps = {}
    local in_str = false
    local escape = false
    local i = 1
    local len = #line

    while i <= len do
        local ch = line:sub(i, i)
        if escape then
            escape = false
        elseif ch == "\\" and in_str then
            escape = true
        elseif ch == '"' then
            in_str = not in_str
        elseif not in_str then
            if ch == "#" then
                local before = line:sub(1, i - 1)
                local key = vim.trim(before)
                local spaces = before:match("(  +)$")
                -- Ignore standalone comment lines where 'before' is only leading indentation
                if key ~= "" and spaces then
                    gaps[key] = spaces
                end
                break
            elseif ch == "=" or ch == ":" then
                local prev = i > 1 and line:sub(i - 1, i - 1) or ""
                local next_ch = i < len and line:sub(i + 1, i + 1) or ""
                if prev ~= "=" and prev ~= "!" and prev ~= "<" and prev ~= ">" and next_ch ~= "=" then
                    local before = line:sub(1, i - 1)
                    local key = vim.trim(before)
                    local spaces = before:match("(  +)$")
                    if key ~= "" and spaces then
                        gaps[key .. "\0" .. ch] = spaces
                    end
                end
            end
        end
        i = i + 1
    end

    return gaps
end

local function restore_line_alignment(line, saved_gaps)
    if not saved_gaps or vim.tbl_isempty(saved_gaps) then
        return line
    end

    local out = {}
    local in_str = false
    local escape = false
    local i = 1
    local len = #line

    while i <= len do
        local ch = line:sub(i, i)
        if escape then
            escape = false
            table.insert(out, ch)
        elseif ch == "\\" and in_str then
            escape = true
            table.insert(out, ch)
        elseif ch == '"' then
            in_str = not in_str
            table.insert(out, ch)
        elseif not in_str and ch == "#" then
            local current = table.concat(out)
            local key = vim.trim(current)
            if key ~= "" and saved_gaps[key] and current:sub(-1) == " " then
                out[#out] = saved_gaps[key]
            end
            table.insert(out, line:sub(i))
            break
        elseif not in_str and (ch == "=" or ch == ":") then
            local prev = i > 1 and line:sub(i - 1, i - 1) or ""
            local next_ch = i < len and line:sub(i + 1, i + 1) or ""
            if prev ~= "=" and prev ~= "!" and prev ~= "<" and prev ~= ">" and next_ch ~= "=" then
                local current = table.concat(out)
                local key = vim.trim(current) .. "\0" .. ch
                if vim.trim(current) ~= "" and saved_gaps[key] and current:sub(-1) == " " then
                    out[#out] = saved_gaps[key]
                end
            end
            table.insert(out, ch)
        else
            table.insert(out, ch)
        end
        i = i + 1
    end

    return table.concat(out)
end

local function line_signature(line)
    local out = {}
    local in_str = false
    local escape = false
    local i = 1
    local len = #line

    while i <= len do
        local ch = line:sub(i, i)
        if escape then
            escape = false
            table.insert(out, ch)
        elseif ch == "\\" and in_str then
            escape = true
            table.insert(out, ch)
        elseif ch == '"' then
            in_str = not in_str
            table.insert(out, ch)
        elseif in_str then
            table.insert(out, ch)
        elseif ch == "#" then
            local comment = line:sub(i):gsub("%s+", " ")
            table.insert(out, comment)
            break
        elseif not ch:match("%s") then
            table.insert(out, ch)
        end
        i = i + 1
    end

    return table.concat(out)
end

local function format_nix_preserve_align(orig_lines)
    local saved = {}
    for idx, line in ipairs(orig_lines) do
        local gaps = record_line_alignment(line)
        if not vim.tbl_isempty(gaps) then
            saved[idx] = gaps
        end
    end

    local res = vim.system({ "nixfmt" }, {
        stdin = table.concat(orig_lines, "\n") .. "\n",
        text = true,
    }):wait()

    if res.code ~= 0 then
        return res.stderr or "nixfmt failed", nil
    end

    local formatted = vim.split(res.stdout:gsub("\n$", ""), "\n", { plain = true })

    local by_sig = {}
    for idx, line in ipairs(orig_lines) do
        if saved[idx] then
            local sig = line_signature(line)
            by_sig[sig] = by_sig[sig] or {}
            table.insert(by_sig[sig], saved[idx])
        end
    end

    for idx, line in ipairs(formatted) do
        local sig = line_signature(line)
        if by_sig[sig] and #by_sig[sig] > 0 then
            local gaps = table.remove(by_sig[sig], 1)
            formatted[idx] = restore_line_alignment(line, gaps)
        end
    end

    return nil, formatted
end

return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo", "FormatToggle", "FormatDisable", "FormatEnable" },
    keys = {
        {
            "<C-f>",
            function()
                vim.o.operatorfunc = "v:lua._conform_format_operator"
                return "g@"
            end,
            expr = true,
            mode = "n",
            desc = "Format motion",
        },
        {
            "<C-ff>",
            function()
                vim.o.operatorfunc = "v:lua._conform_format_operator"
                return "g@_"
            end,
            expr = true,
            mode = "n",
            desc = "Format current line",
        },
        {
            "<C-f>",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = "x",
            desc = "Format selection",
        },
        {
            "<leader>F",
            toggle_autoformat,
            mode = "n",
            desc = "Toggle format on save (session)",
        },
    },
    opts = {
        formatters = {
            nixfmt_aligned = {
                format = function(_, _, lines, callback)
                    local err, formatted = format_nix_preserve_align(lines)
                    callback(err, formatted)
                end,
            },
        },
        formatters_by_ft = {
            nix = { "nixfmt_aligned" },
        },

        format_on_save = function()
            if vim.g.disable_autoformat then
                return
            end
            return {
                timeout_ms = 500,
                lsp_format = "fallback",
            }
        end,
    },
    init = function()
        vim.api.nvim_create_user_command("FormatToggle", toggle_autoformat, {
            desc = "Toggle format on save for the session",
        })
        vim.api.nvim_create_user_command("FormatDisable", function()
            vim.g.disable_autoformat = true
            vim.notify("Format on save disabled (session)", vim.log.levels.INFO)
        end, {
            desc = "Disable format on save for the session",
        })
        vim.api.nvim_create_user_command("FormatEnable", function()
            vim.g.disable_autoformat = false
            vim.notify("Format on save enabled (session)", vim.log.levels.INFO)
        end, {
            desc = "Enable format on save for the session",
        })
    end,
}
