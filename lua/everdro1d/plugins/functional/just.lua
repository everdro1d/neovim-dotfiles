return {
    "al1-ce/just.nvim",
    dependencies = {
        'nvim-lua/plenary.nvim', -- async jobs
        'j-hui/fidget.nvim',     -- task progress (optional)
    },
    opts = function()
        vim.keymap.set('n', '<leader>j', function()
            require('just').run_task_select()
        end, { desc = 'Open the just task selector' })
    end,
}
