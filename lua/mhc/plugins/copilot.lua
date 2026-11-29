return {
  'zbirenbaum/copilot.lua',
  cmd = 'Copilot',
  event = 'InsertEnter',
  keys = {
    {
      '<leader>tC',
      function()
        local client = require 'copilot.client'
        local command = require 'copilot.command'
        if client.is_disabled() then
          command.enable()
          vim.notify 'Copilot inline suggestion enabled'
        else
          command.disable()
          vim.notify 'Copilot inline suggestion disabled'
        end
      end,
      desc = '[T]oggle [C]opilot inline suggestion',
    },
  },
  opts = {
    panel = { enabled = false },
    filetypes = { markdown = true },
    suggestion = {
      enabled = true,
      auto_trigger = true,
      trigger_on_accept = false,
      keymap = {
        accept = '<Tab>',
      },
    },
  },
}
