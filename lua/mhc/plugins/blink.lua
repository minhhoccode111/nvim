return {
  'saghen/blink.cmp',
  event = 'VimEnter',
  version = '1.*',
  build = 'cargo build --release',
  dependencies = {
    {
      'L3MON4D3/LuaSnip',
      version = '2.*',
      build = (function()
        return 'make install_jsregexp'
      end)(),
      dependencies = {
        {
          'rafamadriz/friendly-snippets',
          config = function()
            require('luasnip.loaders.from_vscode').lazy_load()
          end,
        },
      },
      opts = {},
    },
    'folke/lazydev.nvim',
  },
  --- @module 'blink.cmp'
  opts = {
    keymap = {
      preset = 'none',
      ['<C-n>'] = { 'select_next', 'fallback' },
      ['<C-p>'] = { 'select_prev', 'fallback' },
      ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
      ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
      ['<C-y>'] = {
        'select_and_accept',
        function()
          local ok, ls = pcall(require, 'luasnip')
          if ok and ls.expandable() then
            vim.schedule(ls.expand)
            return true
          end
        end,
        'fallback',
      },
      ['<Tab>'] = {
        function(cmp)
          local ok, suggestion = pcall(require, 'copilot.suggestion')
          if ok and suggestion.is_visible() and vim.fn.pumvisible() == 0 and not vim.b.copilot_suggestion_hidden then
            suggestion.accept()
            return true
          end
          return cmp.accept()
        end,
        'fallback',
      },
      ['<C-Space>'] = { 'show', 'show_documentation', 'hide_documentation' },
      ['<C-o>'] = { 'snippet_forward', 'fallback' },
      ['<C-i>'] = { 'snippet_backward', 'fallback' },
      ['<C-e>'] = { 'hide', 'fallback' },
    },

    appearance = {
      nerd_font_variant = 'mono',
    },

    completion = {
      documentation = { auto_show = true, auto_show_delay_ms = 100 },
      trigger = { prefetch_on_insert = false },
    },

    sources = {
      default = {
        'lazydev',
        'lsp',
        'snippets',
        'path',
        'buffer',
      },
      per_filetype = {
        sql = { 'dadbod', 'lsp', 'snippets', 'buffer' },
        mysql = { 'dadbod', 'lsp', 'snippets', 'buffer' },
        plsql = { 'dadbod', 'lsp', 'snippets', 'buffer' },
      },
      providers = {
        lsp = {
          async = true,
        },
        lazydev = {
          module = 'lazydev.integrations.blink',
          score_offset = 100,
        },
        dadbod = {
          name = 'dadbod',
          module = 'vim_dadbod_completion.blink',
        },
      },
    },

    snippets = { preset = 'luasnip' },

    -- Blink.cmp includes an optional, recommended rust fuzzy matcher,
    -- which automatically downloads a prebuilt binary when enabled.
    --
    -- By default, we use the Lua implementation instead, but you may enable
    -- the rust implementation via `'prefer_rust_with_warning'`
    --
    -- See :h blink-cmp-config-fuzzy for more information
    fuzzy = {
      -- implementation = 'lua',
      implementation = 'prefer_rust', -- change to 'rust' when it's stable :)
      -- implementation = 'prefer_rust_with_warning',
    },

    -- Shows a signature help window while you type arguments for a function
    -- signature = { enabled = true },
  },
}
