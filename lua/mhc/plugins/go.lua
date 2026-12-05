return {
  'maxandron/goplements.nvim',
  ft = 'go',
  opts = {},
  config = function(_, opts)
    local goplements = require 'goplements'
    goplements.setup(opts)

    vim.keymap.set('n', '<leader>tg', goplements.toggle, { desc = '[T]oggle [G]oplements interface/struct implements' })
  end,
}
