{
  description = "Neovim config flake";

  outputs = { ... }: {
      homeManagerModules.default = {
        home.file.".config/nvim" = {
          source = ./.;
          recursive = true;
        };
      };
    };
}

