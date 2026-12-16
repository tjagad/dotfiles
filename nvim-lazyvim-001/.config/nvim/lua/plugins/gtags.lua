return {
  "wsdjeg/gtags.nvim",
  dependencies = {
    "wsdjeg/notify.nvim",
    "wsdjeg/job.nvim",
    "wsdjeg/logger.nvim",
  },
  event = "VeryLazy",
  keys = {
    { "<leader>tg", "<cmd>Gtags<cr>", desc = "Gtags definition" },
    { "<leader>tr", function() vim.cmd("Gtags -r " .. vim.fn.expand("<cword>")) end, desc = "Gtags references under cursor" },
    { "<leader>ts", function() vim.cmd("Gtags -s " .. vim.fn.expand("<cword>")) end, desc = "Gtags symbol under cursor" },
  },
  config = function()
    require("gtags").setup()
  end,
}
