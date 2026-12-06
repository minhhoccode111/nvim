return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  opts = {
    bigfile = { enabled = true }, -- disable expensive features on large files
    input = { enabled = true }, -- prettier vim.ui.input prompts (replaces dressing.nvim)
    indent = { enabled = true }, -- indent guides (replaces indent-blankline)
    lazygit = {
      enabled = true,
      win = {
        keys = {
          term_normal = false, -- keep <Esc><Esc> inside lazygit popups
        },
        on_buf = function(self)
          -- shadow global `t` mode `jj` mapping so `j` has no timeoutlen lag
          vim.keymap.set('t', 'j', 'j', { buffer = self.buf, nowait = true })
        end,
      },
    },
    -- scope = { enabled = true }, -- treesitter/indent-based scope detection
    quickfile = { enabled = true }, -- fast file rendering before plugins load
    -- scroll = { enabled = true },      -- smooth scrolling / scrollbar animator
    notifier = { enabled = true }, -- pretty vim.notify messages
    -- statuscolumn = { enabled = true },-- richer fold/sign/line-number column
    -- animate  = { enabled = true },    -- easing animations (library)
    bufdelete = { enabled = true }, -- buffer delete without breaking layout
    -- dashboard = { enabled = true },   -- startup dashboard screen
    -- debug    = { enabled = true },    -- pretty inspect & backtraces
    -- dim = { enabled = true }, -- dim code outside active scope
    -- explorer  = { enabled = true },   -- file explorer (picker-based)
    -- gh       = { enabled = true },    -- GitHub CLI integration
    -- git      = { enabled = true },    -- git utilities (blame, etc.)
    -- gitbrowse = { enabled = true },   -- open repo/file in browser
    -- image    = { enabled = true },    -- render images (kitty/wezterm/ghostty)
    -- layout   = { enabled = true },    -- window layout management
    -- picker   = { enabled = true },    -- fuzzy finder (like Telescope)
    profiler = { enabled = true }, -- Lua profiler for Neovim
    rename = { enabled = true }, -- LSP-integrated file renaming
    -- scratch  = { enabled = true },    -- scratch buffers with persistence
    terminal = { enabled = true }, -- toggle floating/split terminals
    -- toggle   = { enabled = true },    -- toggle keymaps with which-key icons
    words = { enabled = true }, -- highlight cursor word + LSP references
    zen = { enabled = true }, -- distraction-free zen mode
  },
  keys = {
    {
      '<leader>;',
      function()
        require('snacks').lazygit()
      end,
      desc = 'LazyGit',
    },
    {
      '<leader>xb',
      function()
        require('snacks').bufdelete()
      end,
      desc = '[X]Close [B]uffer (keep layout)',
    },
    {
      '<leader>nd',
      function()
        require('snacks').notifier.hide()
      end,
      desc = 'Dismiss Notifications',
    },
    {
      '<leader>nh',
      function()
        require('snacks').notifier.show_history()
      end,
      desc = 'Notification History',
    },
    {
      ']]',
      function()
        local words = require('snacks').words
        if words.is_enabled() then
          words.jump(vim.v.count1)
        else
          vim.cmd.normal { vim.v.count1 .. ']]', bang = true }
        end
      end,
      desc = 'Next Reference',
    },
    {
      '[[',
      function()
        local words = require('snacks').words
        if words.is_enabled() then
          words.jump(-vim.v.count1)
        else
          vim.cmd.normal { vim.v.count1 .. '[[', bang = true }
        end
      end,
      desc = 'Prev Reference',
    },
    {
      '<leader>tz',
      function()
        require('snacks').zen()
      end,
      desc = '[T]oggle [Z]en Mode',
    },
    {
      '<leader><space>',
      function()
        require('snacks').terminal()
      end,
      desc = 'Toggle Terminal',
    },
  },
}
