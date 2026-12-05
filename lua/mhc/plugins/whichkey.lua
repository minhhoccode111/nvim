return {
  'folke/which-key.nvim',
  event = 'VimEnter',
  config = function()
    require('which-key').setup()

    require('which-key').add {
      { '<leader>a', group = '[A]ction' },
      { '<leader>b', group = '[B]uild' },
      { '<leader>d', group = '[D]ebug' },
      { '<leader>f', group = '[F]ind' },
      { '<leader>h', group = 'Gitsign [H]unk' },
      { '<leader>l', group = '[L]SP' },
      { '<leader>ls', group = '[L]SP: [S]ymbols' },
      { '<leader>m', group = '[M]anagers' },
      { '<leader>n', group = '[N]eotree / Paths' },
      { '<leader>o', group = 'Harp[o]on' },
      { '<leader>r', group = '[R]eplace' },
      { '<leader>t', group = '[T]oggle' },
      { '<leader>x', group = '[X]Close' },
    }
  end,
}
