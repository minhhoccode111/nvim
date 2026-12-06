return {
  'brianhuster/live-preview.nvim',
  cmd = { 'LivePreview' },
  ft = { 'markdown', 'html', 'svg', 'asciidoc' },
  keys = {
    {
      '<leader>ap',
      function()
        if require('livepreview').is_running() then
          vim.cmd 'LivePreview close'
        else
          vim.cmd 'LivePreview start'
        end
      end,
      ft = { 'markdown', 'html', 'svg', 'asciidoc' },
      desc = '[A]ction: [P]review Toggle',
    },
  },
  opts = {
    sync_scroll = false,
  },
  config = function(_, opts)
    require('livepreview.config').set(opts)
  end,
}
