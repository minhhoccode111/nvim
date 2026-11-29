local function tab_or_copilot()
  local suggestion = require 'copilot.suggestion'

  if
    suggestion.is_visible()
    and vim.fn.pumvisible() == 0
    and not vim.b.copilot_suggestion_hidden
  then
    suggestion.accept()
    return '<Ignore>'
  end

  -- Keep Neovim's built-in snippet jumping behavior for <Tab>.
  if vim.snippet.active { direction = 1 } then
    return '<Cmd>lua vim.snippet.jump(1)<CR>'
  end

  return '<Tab>'
end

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
        -- Disable Copilot's own accept mapping. Its passthrough fallback
        -- breaks after Copilot is toggled off/on, because restoring the
        -- previous mapping drops the `expr` flag and swallows <Tab>.
        accept = false,
      },
    },
  },
  config = function(_, opts)
    require('copilot').setup(opts)

    vim.keymap.set('i', '<Tab>', tab_or_copilot, {
      desc = 'Accept Copilot suggestion or indent',
      expr = true,
      replace_keycodes = true,
      silent = true,
    })
  end,
}
