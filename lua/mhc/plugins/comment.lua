return {
  'numToStr/Comment.nvim',
  opts = {},
  config = function(_, opts)
    require('Comment').setup(opts)

    local map = vim.keymap.set
    local api = require 'Comment.api'

    -- gc/gb stay active via setup(); keep <C-/> (and <C-_> for tmux) linewise toggles
    for _, key in ipairs { '<C-/>', '<C-_>' } do
      map('n', key, api.toggle.linewise.current, { desc = 'Comment Toggle' })
      map('i', key, '<esc><cmd>lua require("Comment.api").toggle.linewise.current()<cr>==A ', { desc = 'Comment Toggle' })
      map('x', key, function()
        local esc = vim.api.nvim_replace_termcodes('<ESC>', true, false, true)
        vim.api.nvim_feedkeys(esc, 'nx', false)
        api.toggle.linewise(vim.fn.visualmode())
      end, { desc = 'Comment Toggle' })
    end
  end,
}
