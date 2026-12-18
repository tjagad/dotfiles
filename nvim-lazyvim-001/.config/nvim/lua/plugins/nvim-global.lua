local function prompt_cmd(cmd, label)
  vim.ui.input({ prompt = label .. ": ", default = vim.fn.expand("<cword>") }, function(input)
    if input == nil or input == "" then
      return
    end
    vim.cmd({ cmd = cmd, args = { input } })
  end)
end

-- Prompt for a pattern and run a query through the new query layer.
local function prompt_query(mode, label)
  vim.ui.input({ prompt = label .. ": ", default = vim.fn.expand("<cword>") }, function(input)
    if input == nil or input == "" then
      return
    end
    require("nvim-global").query({
      mode = mode,
      pattern = input,
      result = (mode ~= "path") and "grep" or nil,
      title = label .. ": " .. input,
    })
  end)
end

return {
  "tjagad/nvim-global",
  dependencies = {
    -- "nvim-telescope/telescope.nvim",
    "folke/trouble.nvim",
  },
  config = function()
    require("nvim-global").setup({
      Trouble = true, -- set to true if you want results in Trouble instead of quickfix
    })
  end,
  keys = {
    { "<leader>m", group = "Global (gtags)" },

    -- word under cursor
    { "<leader>md", "<cmd>Global current_project_definitions_smart_cword<cr>", desc = "Definitions (cword)" },
    { "<leader>mr", "<cmd>Global current_project_references_cword<cr>", desc = "References (cword)" },

    -- query results with real locations (file:line:text)
    { "<leader>mq", function() prompt_cmd("GlobalQuery", "Definitions") end, desc = "Definitions (prompt)" },
    { "<leader>mQ", function() prompt_query("references", "References") end, desc = "References (prompt, locations)" },
    { "<leader>mg", function() prompt_cmd("GlobalGrep", "Grep") end, desc = "Grep project" },
    { "<leader>mp", function() prompt_query("path", "Path search") end, desc = "Path search" },
    {
      "<leader>mf",
      function()
        local file = vim.fn.expand("%")
        if file ~= "" then
          vim.cmd({ cmd = "GlobalFileTags", args = { file } })
        end
      end,
      desc = "Tags in current file",
    },

    -- browse / other projects
    { "<leader>mD", "<cmd>Global current_project_definitions_smart<cr>", desc = "All symbols" },
    { "<leader>mo", "<cmd>Global other_project_definitions_smart<cr>", desc = "Definitions in other projects" },
    { "<leader>mO", "<cmd>Global all_project_definitions<cr>", desc = "Definitions in all projects" },
    { "<leader>mP", "<cmd>GlobalShowProjects<cr>", desc = "Show projects" },

    -- maintenance
    { "<leader>mu", "<cmd>GlobalUpdateTags<cr>", desc = "Update tags" },
    {
      "<leader>mA",
      function()
        local dir = vim.fn.input("Project directory: ", "", "dir")
        if dir ~= "" then
          vim.cmd({ cmd = "GlobalAddProject", args = { dir } })
        end
      end,
      desc = "Add project",
    },
  },
}
