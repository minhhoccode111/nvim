require 'mhc.autoread'
require 'mhc.set'
require 'mhc.map'
require 'mhc.build'
require 'mhc.ui'

return {
  -- require 'mhc.plugins.blink',
  -- require 'mhc.plugins.dashboard',
  -- require 'mhc.plugins.flutter', -- NOTE: turn on extension in telescope too
  -- require 'mhc.plugins.git_conflict',
  -- require 'mhc.plugins.lint', -- NOTE: linters_by_ft is empty in lint.lua
  -- require 'mhc.plugins.markdown_render',
  -- require 'mhc.plugins.noice',
  -- require 'mhc.plugins.php',
  -- require 'mhc.plugins.supermaven',
  -- require 'mhc.plugins.tabnine',
  -- require 'mhc.plugins.terminal',
  require 'mhc.plugins.aerial',
  require 'mhc.plugins.autopairs',
  require 'mhc.plugins.autotag',
  require 'mhc.plugins.bufferline',
  require 'mhc.plugins.colorizer',
  require 'mhc.plugins.comment',
  require 'mhc.plugins.conform',
  require 'mhc.plugins.context',
  require 'mhc.plugins.copilot',
  require 'mhc.plugins.dadbod',
  require 'mhc.plugins.debugger',
  require 'mhc.plugins.fugitive',
  require 'mhc.plugins.gitsigns',
  require 'mhc.plugins.go',
  require 'mhc.plugins.harpoon',
  require 'mhc.plugins.inc_rename',
  require 'mhc.plugins.indent_blankline',
  require 'mhc.plugins.lspconfig',
  require 'mhc.plugins.markdown_preview',
  require 'mhc.plugins.mini',
  require 'mhc.plugins.neotree',
  require 'mhc.plugins.nvimcmp', -- NOTE: active completion (switch by enabling blink.lua above)
  require 'mhc.plugins.rest',
  require 'mhc.plugins.roslyn',
  require 'mhc.plugins.sleuth',
  require 'mhc.plugins.snacks',
  require 'mhc.plugins.telescope',
  require 'mhc.plugins.themes',
  require 'mhc.plugins.tmux_navigator',
  require 'mhc.plugins.todo_comments',
  require 'mhc.plugins.treesitter',
  require 'mhc.plugins.whichkey',
}
