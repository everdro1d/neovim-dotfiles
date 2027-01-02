local function cmd_alias(lhs, rhs)
  vim.keymap.set("ca", lhs, function()
    if vim.fn.getcmdtype() ~= ":" then
      return lhs
    end
    local before_cursor = vim.fn.getcmdline():sub(1, vim.fn.getcmdpos() - 1)
    if before_cursor:match("^%s*['<>%d,%$%.%%+-]*%s*" .. vim.pesc(lhs) .. "$") then
      return rhs
    end
    return lhs
  end, { expr = true })
end

-- alias ':W' ':Wq' to lower versions (too fast will hit this)
cmd_alias("W", "w")
cmd_alias("Q", "q")
cmd_alias("Wq", "wq")
cmd_alias("WQ", "wq")

