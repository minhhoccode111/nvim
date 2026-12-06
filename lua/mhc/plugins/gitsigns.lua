return {
  'lewis6991/gitsigns.nvim',
  opts = {
    signs = {
      add = { text = '+' },
      change = { text = '~' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
    },
    -- mine
    on_attach = function(bufnr)
      -- basic setup
      local gitsigns = require 'gitsigns'
      local function map(mode, l, r, opts)
        local map_opts = vim.tbl_extend('force', { buffer = bufnr, desc = 'No description set.' }, opts or {})
        vim.keymap.set(mode, l, r, map_opts)
      end

      local function nav_hunk(dir, diff_key)
        return function()
          if vim.wo.diff then
            vim.cmd.normal { diff_key, bang = true }
          else
            gitsigns.nav_hunk(dir)
          end
        end
      end

      -- Navigation
      map('n', '<leader>hj', nav_hunk('next', ']c'), { desc = 'Next Hunk [j]' })
      map('n', '<leader>hk', nav_hunk('prev', '[c'), { desc = 'Prev Hunk [k]' })

      -- navigation but quicker
      map('n', '<leader>J', nav_hunk('next', ']c'), { desc = 'Next Hunk [j]' })
      map('n', '<leader>K', nav_hunk('prev', '[c'), { desc = 'Prev Hunk [k]' })

      -- setup keymaps
      map('n', '<leader>hs', gitsigns.stage_hunk, { desc = '[S]tage Hunk' })
      map('n', '<leader>hr', gitsigns.reset_hunk, { desc = '[R]eset Hunk' })
      map('v', '<leader>hs', function()
        gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
      end, { desc = '[S]tage Hunk' })
      map('v', '<leader>hr', function()
        gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
      end, { desc = '[R]eset Hunk' })
      map('n', '<leader>hS', gitsigns.stage_buffer, { desc = '[S]tage Buffer' })
      map('n', '<leader>hu', gitsigns.stage_hunk, { desc = '[U]ndo Stage Hunk' })
      map('n', '<leader>hR', gitsigns.reset_buffer, { desc = '[R]eset Buffer' })
      map('n', '<leader>hp', gitsigns.preview_hunk, { desc = '[P]review Hunk' })
      map('n', '<leader>hb', function()
        gitsigns.blame_line { full = true }
      end, { desc = '[B]lame Line' })
      map('n', '<leader>hd', gitsigns.diffthis, { desc = '[d]iff This (vs staged)' })
      map('n', '<leader>hD', function()
        gitsigns.diffthis '~'
      end, { desc = '[D]iff ~ (vs last commit)' })
      map('n', '<leader>tB', gitsigns.toggle_current_line_blame, { desc = '[T]oggle Gitsigns [B]lame Line' })
      map('n', '<leader>tD', gitsigns.preview_hunk_inline, { desc = '[T]oggle Gitsigns [D]eleted Line' })
    end,
  },
}
