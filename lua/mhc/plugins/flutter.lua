local function run_flutter_commands()
  local ok, telescope = pcall(require, 'telescope')
  local flutter_ext = ok and telescope.extensions and telescope.extensions.flutter
  if flutter_ext then
    return flutter_ext.commands()
  end
  vim.notify('Flutter: Telescope extension is not available', vim.log.levels.WARN)
end

return {
  'nvim-flutter/flutter-tools.nvim',
  ft = 'dart',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'stevearc/dressing.nvim', -- optional for vim.ui.select
  },
  config = function()
    require('flutter-tools').setup {
      flutter_path = '/home/mhc/fvm/default/bin/flutter',
    }

    local map = vim.keymap.set
    map('n', '<leader>fF', run_flutter_commands, { desc = '[F]ind [F]lutter Command to Run' })
    map('n', '<leader>;', run_flutter_commands, { desc = '[F]ind [F]lutter Command to Run' })
  end,
}
