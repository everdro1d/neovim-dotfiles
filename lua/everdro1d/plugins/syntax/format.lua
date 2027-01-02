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
                    local err, formatted = require("everdro1d.utils.format_nix_align").format(lines)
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
