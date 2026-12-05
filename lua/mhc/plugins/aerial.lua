return {
  'stevearc/aerial.nvim',
  dependencies = {
    'nvim-treesitter/nvim-treesitter',
    'nvim-tree/nvim-web-devicons',
  },
  opts = {
    backends = { 'treesitter', 'lsp', 'markdown', 'asciidoc', 'man' },
    on_attach = function(bufnr)
      vim.keymap.set('n', '<leader>ak', '<cmd>AerialPrev<CR>', { buffer = bufnr, desc = 'Aerial: Previous symbol' })
      vim.keymap.set('n', '<leader>aj', '<cmd>AerialNext<CR>', { buffer = bufnr, desc = 'Aerial: Next symbol' })
    end,
  },
  config = function(_, opts)
    require('aerial').setup(opts)
    vim.keymap.set('n', '<leader>to', '<cmd>AerialToggle right<CR>', { desc = '[T]oggle [O]utline (Aerial)' })
  end,
}
