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
    end,
}
