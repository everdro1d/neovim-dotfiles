---@type vim.lsp.Config
return {
    settings = {
        Lua = {
            diagnostics = {
                globals = {
                    "vim",
                    "it",
                    "describe",
                    "before_each",
                    "after_each",
                    "hl",
                    "bit"
                },
            },

            workspace = {
                -- Make the server aware of Neovim runtime files
                library = vim.api.nvim_get_runtime_file("", true),

                -- Add heavy directories to ignore
                ignoreDir = {
                    '.git',
                    'state'
                },
            },

            -- Do not send telemetry data containing a randomized but unique identifier
            telemetry = {
                enable = false,
            },
        },
    },
}
