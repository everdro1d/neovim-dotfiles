---@type vim.lsp.Config
return {
    filetypes = { "nix" },
    root_markers = { "flake.nix", ".git" },

    on_init = function(client)
        local root = client.root_dir
        if not (root and vim.uv.fs_stat(root .. "/flake.nix")) then
            return
        end

        local flake = string.format('(builtins.getFlake "%s")', root)

        local nixos_options_expr = string.format([[
          let
            f = %s;
            pkgs = import (f.inputs.nixpkgs or <nixpkgs>) { };
            inputs = f.inputs or { };
            hosts = builtins.attrNames (f.nixosConfigurations or { });
            mods = builtins.attrValues (f.nixosModules or { });
            eval = builtins.tryEval (
              if hosts != [ ] then
                f.nixosConfigurations.${builtins.head hosts}.options
              else if mods != [ ] then
                (pkgs.lib.evalModules {
                  modules = mods ++ [ { _module.check = false; } ];
                  specialArgs = { inherit pkgs inputs; };
                }).options
              else
                { }
            );
          in
            if eval.success then eval.value else { }
        ]], flake)

        local home_options_expr = string.format([[
          let
            f = %s;
            pkgs = import (f.inputs.nixpkgs or <nixpkgs>) { };
            inputs = f.inputs or { };
            hmConfs = builtins.attrNames (f.homeConfigurations or { });
            hmMods = builtins.attrValues (
              (f.homeManagerModules or { }) // (f.homeModules or { })
            );
            eval = builtins.tryEval (
              if hmConfs != [ ] then
                f.homeConfigurations.${builtins.head hmConfs}.options
              else if hmMods != [ ] then
                (pkgs.lib.evalModules {
                  modules = hmMods ++ [ { _module.check = false; } ];
                  specialArgs = { inherit pkgs inputs; };
                }).options
              else
                { }
            );
          in
            if eval.success then eval.value else { }
        ]], flake)

        client.config.settings = vim.tbl_deep_extend("force", client.config.settings or {}, {
            nixd = {
                nixpkgs = {
                    expr = string.format("import (%s.inputs.nixpkgs or <nixpkgs>) { }", flake),
                },
                options = {
                    nixos = {
                        expr = nixos_options_expr,
                    },
                    home_manager = {
                        expr = home_options_expr,
                    },
                },
            },
        })

        client:notify("workspace/didChangeConfiguration", { settings = client.config.settings })

        -- linting code actions

        local lint = require("lint")
        local lint_actions = require("lint_actions")

        local function make_fix_action(bufnr, title, cmd)
            local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
            local tmp = vim.fn.tempname() .. ".nix"
            vim.fn.writefile(lines, tmp)

            local res = vim.system(vim.list_extend(vim.deepcopy(cmd), { tmp }), { text = true }):wait()
            if res.code ~= 0 then
                vim.fn.delete(tmp)
                return nil
            end

            local fixed = vim.fn.readfile(tmp)
            vim.fn.delete(tmp)

            if vim.deep_equal(lines, fixed) then
                return nil
            end

            local last_line = #lines - 1
            local last_col = #(lines[#lines] or "")
            local uri = vim.uri.from_buf(bufnr)

            return {
                title = title,
                kind = "quickfix",
                edit = {
                    changes = {
                        [uri] = { {
                            range = {
                                start = { line = 0, character = 0 },
                                ["end"] = { line = math.max(0, last_line), character = last_col },
                            },
                            newText = table.concat(fixed, "\n"),
                        }, },
                    },
                },
            }
        end

        local function has_diagnostic_source(bufnr, source)
            for _, d in ipairs(vim.diagnostic.get(bufnr)) do
                if d.source == source then
                    return true
                end
            end
            return false
        end

        local statix = lint.linters.statix
        local global_statix_cfg = vim.fn.expand("~/.config/statix/statix.toml")
        local use_global_statix_cfg = vim.fn.filereadable("statix.toml") == 0 and
            vim.fn.filereadable(global_statix_cfg) == 1

        if use_global_statix_cfg then
            statix.args = { "check", "--config", global_statix_cfg, "--format=json" }
        end

        lint_actions.register({
            source = "statix",
            enabled = function(bufnr)
                return vim.bo[bufnr].filetype == "nix" and has_diagnostic_source(bufnr, "statix")
            end,
            provide = function(ctx)
                local fix_cmd = use_global_statix_cfg
                    and { "statix", "fix", "--config", global_statix_cfg }
                    or { "statix", "fix" }
                local action = make_fix_action(ctx.bufnr, "Fix all statix issues", fix_cmd)
                return action and { action } or {}
            end,
        })

        lint_actions.register({
            source = "deadnix",
            enabled = function(bufnr)
                return vim.bo[bufnr].filetype == "nix" and has_diagnostic_source(bufnr, "deadnix")
            end,
            provide = function(ctx)
                local action = make_fix_action(
                    ctx.bufnr,
                    "Remove unused Nix bindings (deadnix)",
                    { "deadnix", "--edit" }
                )
                return action and { action } or {}
            end,
        })
    end,
}
