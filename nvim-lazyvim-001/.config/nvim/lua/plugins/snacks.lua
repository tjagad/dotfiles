return {
  {
    "folke/snacks.nvim",
    opts = {
      scroll = {
        enabled = true,
        filter = function(buf)
          if vim.g.snacks_scroll == false or vim.b[buf].snacks_scroll == false then
            return false
          end
          local bo = vim.bo[buf]
          if bo.buftype == "terminal" or bo.buftype == "prompt" then
            return false
          end
          if bo.filetype and bo.filetype:match("^snacks_picker") then
            return false
          end
          -- Check if the current window belongs to a snacks picker (including preview windows)
          local win = vim.api.nvim_get_current_win()
          if vim.w[win].snacks_picker or vim.w[win].snacks_picker_preview then
            return false
          end
          local cfg = vim.api.nvim_win_get_config(win)
          if cfg.relative ~= "" and bo.buftype == "nofile" then
            return false
          end
          return true
        end,
      },
    },
  },
}
