return {
  'stevearc/conform.nvim',
  lazy = false,
  keys = {
    {
      '<leader>tf',
      function()
        vim.g.format_on_save_enabled = not vim.g.format_on_save_enabled
        vim.notify('Format on save: ' .. (vim.g.format_on_save_enabled and 'enabled' or 'disabled'))
      end,
      mode = 'n',
      desc = '[T]oggle [F]ormat on Save',
    },
  },
  opts = {
    notify_on_error = true,
    format_on_save = function()
      if not vim.g.format_on_save_enabled then
        return nil
      end
      return {
        timeout_ms = 1000,
        lsp_format = 'fallback',
      }
    end,
    formatters_by_ft = {
      lua = { 'stylua' },
      c = { 'clang-format' },
      cpp = { 'clang-format' },
      cs = { 'csharpier' },
      go = { 'gofumpt', 'goimports', 'golines' },
      typescript = { 'prettierd' },
      javascript = { 'prettierd' },
      javascriptreact = { 'prettierd' },
      typescriptreact = { 'prettierd' },

      css = { 'prettierd' },
      json = { 'prettierd' },
      html = { 'prettierd' },
      markdown = { 'prettierd' },
      templ = { 'templ' },
    },
  },
  init = function()
    vim.g.format_on_save_enabled = true
  end,
}
