return {
  'iamcco/markdown-preview.nvim',
  cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
  build = 'cd app && yarn install',
  ft = { 'markdown' },
  keys = {
    { '<leader>ap', '<cmd>MarkdownPreviewToggle<cr>', ft = 'markdown', desc = '[A]ction: [P]review Markdown' },
  },
  init = function()
    vim.g.mkdp_filetypes = { 'markdown' }
    vim.g.mkdp_auto_close = 0
  end,
  config = function()
    vim.g.mkdp_preview_options = vim.tbl_extend('force', vim.g.mkdp_preview_options or {}, {
      disable_sync_scroll = 1,
    })
  end,
}
