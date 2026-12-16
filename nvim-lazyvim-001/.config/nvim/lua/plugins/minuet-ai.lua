return {
  {
    "milanglacier/minuet-ai.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("minuet").setup({
        provider = "openai_fim_compatible",
        n_completions = 1,
        context_window = 4096,
        provider_options = {
          openai_fim_compatible = {
            api_key = "TERM",
            name = "Llama.cpp",
            end_point = "http://localhost:8080/v1/completions",
            model = "local",
            optional = {
              max_tokens = 128,
              top_p = 0.9,
            },
          },
        },
        virtualtext = {
          auto_trigger_ft = {}, -- Keep automatic virtual text disabled
        },
      })
    end,
  },
  {
    "saghen/blink.cmp",
    optional = true,
    opts = function(_, opts)
      -- 1. Register the minuet provider (do NOT add to sources.default so it stays manual-only)
      opts.sources = opts.sources or {}
      opts.sources.providers = vim.tbl_deep_extend("force", opts.sources.providers or {}, {
        minuet = {
          name = "minuet",
          module = "minuet.blink",
          async = true,
          timeout_ms = 5000, -- Slightly higher timeout for on-demand requests
          score_offset = 50,
        },
      })

      -- 2. Bind <A-y> in insert mode to manually trigger ONLY the minuet source
      opts.keymap = vim.tbl_deep_extend("force", opts.keymap or {}, {
        ["<A-y>"] = {
          function(cmp)
            cmp.show({ providers = { "minuet" } })
          end,
        },
      })
    end,
  },
}
