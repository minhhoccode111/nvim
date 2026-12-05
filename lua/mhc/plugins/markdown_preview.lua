return {
  'iamcco/markdown-preview.nvim',
  cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
  build = 'cd app && yarn install',
  init = function()
    vim.g.mkdp_filetypes = { 'markdown' }
    vim.g.mkdp_auto_close = 0
    local map = vim.keymap.set
    map('n', '<leader>ap', '<cmd>:MarkdownPreviewToggle<cr>', { desc = '[A]ction: [P]review Markdown' })
  end,
  config = function()
    vim.g.mkdp_preview_options = vim.tbl_extend('force', vim.g.mkdp_preview_options or {}, {
      disable_sync_scroll = 1,
    })
  end,
  ft = { 'markdown' },
}
