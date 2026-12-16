return {
  {
    "milanglacier/minuet-ai.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("minuet").setup({
        provider = 'openai_fim_compatible',
        n_completions = 1, -- recommend for local model for resource saving
        -- I recommend beginning with a small context window size and incrementally
        -- expanding it, depending on your local computing power. A context window
        -- of 512, serves as an good starting point to estimate your computing
        -- power. Once you have a reliable estimate of your local computing power,
        -- you should adjust the context window to a larger value.
        context_window = 4096,
        provider_options = {
          openai_fim_compatible = {
            api_key = 'TERM',
            name = 'local',
            end_point = 'http://ether.local:8080/v1/completions',
            model = 'local',
            optional = {
              max_tokens = 56,
              top_p = 0.9,
            },
            -- Llama.cpp does not support the `suffix` option in FIM completion.
            -- Therefore, we must disable it and manually populate the special
            -- tokens required for FIM completion.
            template = {
              prompt = function(context_before_cursor, context_after_cursor, _)
                return '<|fim_prefix|>'
                  .. context_before_cursor
                  .. '<|fim_suffix|>'
                  .. context_after_cursor
                  .. '<|fim_middle|>'
              end,
              suffix = false,
            },
          },
          lsp = {
            enabled_ft = { 'toml', 'lua', 'cpp', 'c', 'S' },
            completion = {
              -- Enables automatic completion triggering using `vim.lsp.completion.enable`
              enabled_auto_trigger_ft = { 'cpp', 'lua', 'c', 'S' },
            },
          }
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
