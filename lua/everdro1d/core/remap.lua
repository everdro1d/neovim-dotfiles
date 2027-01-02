vim.g.mapleader = " "

-- remap search movement keys
vim.keymap.set('n', 'm', 'n')
vim.keymap.set('n', 'M', 'N')

-- remap marks
vim.keymap.set('n', '<leader>m', 'm', { desc = "add mark (next char)" })
vim.keymap.set('n', '<leader>dm', function()
    local char = vim.fn.getchar()
    local key = vim.fn.nr2char(char)
    vim.cmd('delmark ' .. key)
end, { expr = false, desc = "delete mark (next char)" })

-- map movement keys to dvorak
vim.keymap.set({"n","v","o"}, "h", "h")
vim.keymap.set({"n","v","o"}, "t", "j")
vim.keymap.set({"n","v","o"}, "n", "k")
vim.keymap.set({"n","v","o"}, "s", "l")

-- fix dt, dT, ct, cT, etc. (df, dF, etc. is inclusive - not like this)
vim.keymap.set("o", "t", "t", { noremap = true, desc = "Till character (operator-pending)" })
vim.keymap.set("o", "T", "T", { noremap = true, desc = "Till character (operator-pending)" })

-- move highlighted code - try it
vim.keymap.set("v", "T", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "N", ":m '<-2<CR>gv=gv")
-- qwerty
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- let the cursor stay put while appending with 'T'
vim.keymap.set("n", "T", "mzJ`z")
-- qwerty
vim.keymap.set("n", "J", "mzJ`z")

-- split the rest of the line with 'N'
vim.keymap.set("n", "N", 'mz"xd$o<ESC>p`z')
-- dont add qwerty as 'K' is used for hover & man

-- keep cursor in middle when doing half page jumps
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- preserve clipboard when replacing and deleting
vim.keymap.set("x", "<leader>x", [["_dP]],
    { desc = "preserve clip. replace (void reg.)" })
vim.keymap.set({"n", "v"}, "<leader>d", [["_d]],
    { desc = "preserve clip. delete (void reg.)" })

-- yank to system clipboard
vim.keymap.set({"n", "v"}, "<leader>y", [["+y]],
    { desc = "yank to system clipboard" })
vim.keymap.set("n", "<leader>Y", [["+Y]],
    { desc = "yank line to system clipboard" })

-- system clipboard normal functions (<C-c> & <C-v>)
vim.keymap.set({"v"}, "<C-c>", [["+y]],
    { desc = "yank to system clipboard" })
vim.keymap.set({"i", "c"}, "<C-v>", "<C-r>+",
    { desc = "paste from system clipboard (no format)" })
-- select all
vim.keymap.set({"n"}, "<C-a>", "ggVG",
    { desc = "select all lines" })

-- replace all of current word in file
vim.keymap.set(
    "n",
    "<leader>r",
    [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]],
    { desc = "replace all current word in file" }
)

vim.keymap.set("n", "<leader><leader>",
    function()
        local ft = vim.bo.filetype
        if ft == "vim" or ft == "lua" then
            vim.cmd("source")
            print("Sourced " .. vim.fn.expand("%"))
        else
            print("Not a Vim/Lua file; Nothing sourced")
        end
    end,
    { desc = "reload current nvim config file" }
)

-- Replaced with conform.nvim due to external formatter compat
-- Formatting (maintains cursor position)
-- vim.keymap.set("n", "<C-F>", "mz v%=% `z",
--     { desc = "format within scope" }
-- )
-- vim.keymap.set("n", "gF", "mz ggVG= `z",
--     { desc = "format file" }
-- )
-- Format on paste
-- vim.keymap.set("n", "p", "p`[v`]=",
--     { desc = "paste and format" }
-- )

-- Folding map - rebind for use in which-key organization help
vim.keymap.set("n", "<leader>ff", "zf")
vim.keymap.set("n", "<leader>fa", "za")
vim.keymap.set("n", "<leader>fA", "zA")
vim.keymap.set("n", "<leader>fo", "zo")
vim.keymap.set("n", "<leader>fO", "zO")
vim.keymap.set("n", "<leader>fc", "zc")
vim.keymap.set("n", "<leader>fC", "zC")
vim.keymap.set("n", "<leader>fr", "zr")
vim.keymap.set("n", "<leader>fR", "zR")
vim.keymap.set("n", "<leader>fm", "zm")
vim.keymap.set("n", "<leader>fM", "zM")
vim.keymap.set("n", "<leader>fn", "zn")
vim.keymap.set("n", "<leader>fN", "zN")
vim.keymap.set("n", "<leader>fi", "zi")
vim.keymap.set("n", "<leader>fx", "zx")
