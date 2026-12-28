-- fallback
vim.cmd("colorscheme kanagawa")

-- if this is set then we are using nix-styles and may continue
-- ($FLAKE only set in client level nix config)
if not os.getenv("FLAKE") then return end


local user = os.getenv("USER") or "default"
local themes_file = "/home/" .. user .. "/.local/state/nix-styles/themes"

local file = io.open(themes_file, "r")
if not file then return end

local line = file:read("*l") -- first line contains active theme name
file:close()

local active_theme = line:match('"(.-)"') -- get contents of ""
local light = active_theme:lower():match("light") or "dark" -- outputs "light" or nil

if vim.tbl_contains(vim.fn.getcompletion("", "color"), active_theme) then
    vim.o.background = light
    vim.cmd.colorscheme(active_theme)
    return
end
