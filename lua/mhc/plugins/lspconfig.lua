return {
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
        -- { path = 'luvit-meta/library', words = { 'vim%.uv' } },
      },
    },
  },

  { -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      {
        'williamboman/mason.nvim',
        -- roslyn for dotnet lsp
        opts = {
          registries = {
            'github:mason-org/mason-registry',
            'github:Crashdummyy/mason-registry',
          },
        },
      },
      'williamboman/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      'j-hui/fidget.nvim',
    },
    config = function()
      local highlight_augroup = vim.api.nvim_create_augroup('mhc-lsp-highlight', { clear = true })

      vim.api.nvim_create_autocmd('LspDetach', {
        group = vim.api.nvim_create_augroup('mhc-lsp-detach', { clear = true }),
        callback = function(event)
          for _, c in ipairs(vim.lsp.get_clients { bufnr = event.buf }) do
            if c.id ~= event.data.client_id and c:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
              return
            end
          end
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds { group = highlight_augroup, buffer = event.buf }
        end,
      })

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('mhc-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = '[L]SP: ' .. desc })
          end

          map('<leader>ld', function()
            require('telescope.builtin').lsp_definitions()
          end, 'Goto [D]efinition')

          map('<leader>lr', function()
            require('telescope.builtin').lsp_references()
          end, 'Goto [R]eferences')

          -- `:LspRestart` from nvim-lspconfig no longer exists: the plugin skips
          -- defining its commands when Neovim provides `:lsp` (0.13+). The built-in
          -- `:lsp restart` restarts the clients attached to the current buffer.
          map('<leader>lR', '<cmd>lsp restart<CR>', '[R]estart')

          map('<leader>li', function()
            require('telescope.builtin').lsp_implementations()
          end, 'Goto [I]mplementation')

          map('<leader>lt', function()
            require('telescope.builtin').lsp_type_definitions()
          end, '[T]ype Definition')

          map('<leader>lSd', function()
            require('telescope.builtin').lsp_document_symbols()
          end, '[S]ymbols [D]ocument')

          map('<leader>lSw', function()
            require('telescope.builtin').lsp_dynamic_workspace_symbols()
          end, '[S]ymbols [W]orkspace ')

          map('<leader>la', vim.lsp.buf.code_action, 'Code [A]ction')

          map('<leader>lk', vim.lsp.buf.hover, '[K]eyword Documentation')
          map('<leader>ls', vim.lsp.buf.signature_help, '[S]ignature Help')
          map('<leader>lD', vim.lsp.buf.declaration, 'Goto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight, event.buf) then
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })
          end

          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
            map('<leader>lh', function()
              local filter = { bufnr = event.buf }
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
            end, 'Toggle Inlay [H]ints')
          end
        end,
      })

      vim.diagnostic.config {
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = '󰅚 ',
            [vim.diagnostic.severity.WARN] = '󰀪 ',
            [vim.diagnostic.severity.INFO] = '󰋽 ',
            [vim.diagnostic.severity.HINT] = '󰌶 ',
          },
        } or {
          text = {
            [vim.diagnostic.severity.ERROR] = 'E ',
            [vim.diagnostic.severity.WARN] = 'W ',
            [vim.diagnostic.severity.INFO] = 'I ',
            [vim.diagnostic.severity.HINT] = 'H ',
          },
        },
        virtual_text = {
          source = 'if_many',
          spacing = 2,
        },
      }

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok_cmp, cmp_lsp = pcall(require, 'cmp_nvim_lsp')
      if ok_cmp then
        capabilities = vim.tbl_deep_extend('force', capabilities, cmp_lsp.default_capabilities())
      else
        local ok_blink, blink = pcall(require, 'blink.cmp')
        if ok_blink and blink.get_lsp_capabilities then
          capabilities = blink.get_lsp_capabilities(capabilities)
        end
      end
      vim.lsp.config('*', { capabilities = capabilities })

      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              completion = { callSnippet = 'Replace' },
              diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
        clangd = {},
        gopls = {
          -- Neovim advertises didChangeWatchedFiles.dynamicRegistration only on
          -- macOS and Windows (see the TODO in runtime/lua/vim/lsp/protocol.lua,
          -- refs neovim#27807). On Linux that leaves gopls with no file watchers,
          -- so it never hears about files created or changed outside Neovim
          -- unless a buffer for them is open. Diagnostics that depend on those
          -- files stay broken until :LspRestart, which is why restarting "fixes"
          -- the LSP.
          --
          -- Advertising the capability makes gopls register its watchers and
          -- Neovim send workspace/didChangeWatchedFiles. Scoped to gopls so the
          -- other servers do not put inotify watches over their whole workspace.
          --
          -- Caveat: the Linux watcher walks directories that already exist. A
          -- brand new directory with a file inside it can still be missed until
          -- the next restart.
          capabilities = {
            workspace = {
              didChangeWatchedFiles = { dynamicRegistration = true },
            },
          },
        },
        emmet_language_server = {
          filetypes = {
            'html',
            'templ',
            'css',
            'scss',
            'less',
            'javascript',
            'typescript',
            'javascriptreact',
            'typescriptreact',
            'xml',
            'svelte',
          },
        },
        templ = {},
      }

      for server_name, server_config in pairs(servers) do
        vim.lsp.config(server_name, server_config)
      end

      -- htmx-lsp never answers hover, which hangs `vim.lsp.buf.hover` (it waits for
      -- every hover client). Svelte never uses htmx, so keep it out of svelte buffers.
      local htmx = vim.lsp.config['htmx']
      if htmx and htmx.filetypes then
        vim.lsp.config('htmx', {
          filetypes = vim.tbl_filter(function(ft)
            return ft ~= 'svelte'
          end, htmx.filetypes),
        })
      end

      local ensure_installed = vim.tbl_keys(servers)
      vim.list_extend(ensure_installed, {
        'clang-format',
        'csharpier',
        'stylua',
        'delve',
        'netcoredbg',
        'gofumpt',
        'goimports',
        'golangci-lint',
        'golines',
      })

      require('mason-tool-installer').setup { ensure_installed = ensure_installed }
      require('mason-lspconfig').setup {
        automatic_enable = {
          exclude = { 'stylua', 'emmet_ls' },
        },
      }
    end,
  },
}
