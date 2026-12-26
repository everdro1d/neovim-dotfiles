local languages =
{
    -- PACKAGED WITH NVIM (gets overridden either way so include them)
    "c"
    ,"lua"
    ,"markdown"
    ,"vim"
    ,"vimdoc"
    ,"query"
    --

    -- DEVELOPMENT
    ,"java"
    ,"javadoc"

    ,"python"
    ,"rust"
    ,"nix"
    --

    -- SCRIPTS
    ,"bash"
    --

    -- WEB
    ,"html"
    ,"css"
    ,"javascript"
    --

    -- UTILS
    ,"yaml"
    ,"gitcommit"
    ,"typst"
    ,"json"
    ,"hjson"
    --
}

return {
    "romus204/tree-sitter-manager.nvim",
    config = function()
        require("tree-sitter-manager").setup({
            ensure_installed = languages, -- list of parsers to install at the start of a neovim session
            border = "rounded",
            auto_install = true,
            highlight = true,

            languages = {}, -- override or add new parser sources
        })

        vim.keymap.set("n", "<leader>ts", function() require("tree-sitter-manager").open() end, { desc = "tree-sitter manager" })

        -- bind unrecognized extensions
        vim.filetype.add({
            extension = {
                hujson = "hjson",
            },
        })

        vim.api.nvim_create_autocmd('FileType', {
            pattern = languages,

            callback = function()
                -- Start Neovim's native treesitter highlighting
                vim.treesitter.start()

                vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
                vim.wo.foldmethod = "expr"

                -- both of the following limit the creation of folds (bad)
                -- vim.wo.foldlevelstart = 1
                -- vim.wo.foldminlines = 20

                -- Set treesitter-based indentation
                -- vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end,
        })
    end
}
