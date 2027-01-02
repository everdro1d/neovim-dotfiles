return {
    "mfussenegger/nvim-lint",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "geodimm/lint-actions.nvim" },
    config = function()
        local lint = require("lint")
        lint.linters_by_ft = {
            nix = { "statix", "deadnix" }
        }

        ---@param linter lint.Linter
        ---@return lint.Linter
        local function systemd_run(linter)
            local cwd = vim.fn.getcwd()
            local args = {
                "--user",
                "--collect",
                "--same-dir",
                "--quiet",
                "--pipe",
                "-p", "PrivateUsers=true",
                "-p", "ProtectSystem=true",
                "-p", "PrivateNetwork=true",
                "-p", string.format("BindReadOnlyPaths='%s':'%s'", cwd, cwd),
                "-E", "PATH=" .. os.getenv("PATH"),
                linter.cmd,
            }
            linter.cmd = "systemd-run"
            vim.list_extend(args, linter.args or {})
            linter.args = args
            return linter
        end

        vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
            callback = function() lint.try_lint(nil, { wrap_linter = systemd_run }) end,
        })
    end,
}
