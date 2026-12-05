-- Collection of various small independent plugins/modules
-- Replaces: Comment.nvim, nvim-autopairs, indent-blankline, bufferline, todo-comments

return {
  'echasnovski/mini.nvim',
  config = function()
    local map = vim.keymap.set

    ----------------------------------------
    -- mini.ai — Better Around/Inside textobjects
    --
    -- Examples:
    --  - va)  - [V]isually select [A]round [)]paren
    --  - yinq - [Y]ank [I]nside [N]ext [']quote
    --  - ci'  - [C]hange [I]nside [']quote
    require('mini.ai').setup { n_lines = 500 }

    ----------------------------------------
    -- mini.surround — Add/delete/replace surroundings
    --
    -- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
    -- - sd'   - [S]urround [D]elete [']quotes
    -- - sr)'  - [S]urround [R]eplace [)] [']
    require('mini.surround').setup {
      n_lines = 500,
      custom_surroundings = {
        ['('] = { output = { left = '(', right = ')' } },
        ['{'] = { output = { left = '{', right = '}' } },
        ['['] = { output = { left = '[', right = ']' } },
        ['<'] = { output = { left = '<', right = '>' } },
      },
    }

    -- ----------------------------------------
    -- -- mini.bufremove — Safe buffer deletion (replaces :bd)
    -- require('mini.bufremove').setup()

    -- -- Buffer management keymaps
    -- map('n', '<leader>xb', function()
    --   require('mini.bufremove').delete()
    -- end, { desc = '[X]Close [B]uffer' })

    -- map('n', '<leader>xp', function()
    --   local current = vim.api.nvim_get_current_buf()
    --   local buffers = vim.fn.getbufinfo { buflisted = 1 }
    --   local items = {}
    --   for _, buf in ipairs(buffers) do
    --     if buf.bufnr ~= current then
    --       table.insert(items, buf)
    --     end
    --   end
    --   if #items == 0 then
    --     vim.notify('No other buffers to close', vim.log.levels.WARN)
    --     return
    --   end
    --   vim.ui.select(items, {
    --     prompt = 'Pick buffer to close:',
    --     format_item = function(item)
    --       return (item.name and item.name ~= '' and vim.fn.fnamemodify(item.name, ':t')) or '[No Name]'
    --     end,
    --   }, function(choice)
    --     if choice then
    --       require('mini.bufremove').delete(choice.bufnr)
    --     end
    --   end)
    -- end, { desc = '[X]Close [P]ick Buffer' })

    -- map('n', '<leader>xo', function()
    --   local current = vim.api.nvim_get_current_buf()
    --   local buffers = vim.fn.getbufinfo { buflisted = 1 }
    --   for _, buf in ipairs(buffers) do
    --     if buf.bufnr ~= current then
    --       pcall(require('mini.bufremove').delete, buf.bufnr, false)
    --     end
    --   end
    -- end, { desc = '[X]Close [O]ther Buffers' })

    -- map('n', '<leader>xl', function()
    --   local current = vim.api.nvim_get_current_buf()
    --   local buffers = vim.fn.getbufinfo { buflisted = 1 }
    --   for _, buf in ipairs(buffers) do
    --     if buf.bufnr == current then
    --       break
    --     end
    --     pcall(require('mini.bufremove').delete, buf.bufnr, false)
    --   end
    -- end, { desc = '[X]Close Buffers to [L]eft' })

    -- map('n', '<leader>xr', function()
    --   local current = vim.api.nvim_get_current_buf()
    --   local buffers = vim.fn.getbufinfo { buflisted = 1 }
    --   local found = false
    --   for _, buf in ipairs(buffers) do
    --     if found then
    --       pcall(require('mini.bufremove').delete, buf.bufnr, false)
    --     end
    --     if buf.bufnr == current then
    --       found = true
    --     end
    --   end
    -- end, { desc = '[X]Close Buffers to [R]ight' })

    -- ----------------------------------------
    -- -- mini.hipatterns — Highlight patterns (replaces todo-comments.nvim)
    -- require('mini.hipatterns').setup {
    --   highlighters = {
    --     fixme = { pattern = 'FIXME', group = 'DiagnosticError' },
    --     todo = { pattern = 'TODO', group = 'DiagnosticWarn' },
    --     hack = { pattern = 'HACK', group = 'DiagnosticWarn' },
    --     warn = { pattern = 'WARN', group = 'DiagnosticWarn' },
    --     perf = { pattern = 'PERF', group = 'DiagnosticHint' },
    --     note = { pattern = 'NOTE', group = 'DiagnosticInfo' },
    --     test = { pattern = 'TEST', group = 'DiagnosticHint' },
    --     bug = { pattern = 'BUG', group = 'DiagnosticError' },
    --     fix = { pattern = 'FIX', group = 'DiagnosticError' },
    --   },
    -- }

    ----------------------------------------
    -- mini.statusline — Minimal statusline
    local statusline = require 'mini.statusline'

    local function section_harpoon(args)
      if statusline.is_truncated(args.trunc_width) or vim.bo.buftype ~= '' then
        return ''
      end

      local slots, current = require('mhc.harpoon_util').get_slots(0)
      if #slots == 0 then
        return ''
      end

      local parts = {}
      for _, idx in ipairs(slots) do
        table.insert(parts, idx == current and ('[' .. idx .. ']') or tostring(idx))
      end

      local icon = vim.g.have_nerd_font and '󰛢' or 'H'
      return icon .. ' ' .. table.concat(parts, ' ')
    end

    statusline.setup {
      use_icons = vim.g.have_nerd_font,
      content = {
        active = function()
          local mode, mode_hl = statusline.section_mode { trunc_width = 120 }
          local git = statusline.section_git { trunc_width = 40 }
          local diff = statusline.section_diff { trunc_width = 75 }
          local diagnostics = statusline.section_diagnostics { trunc_width = 75 }
          local lsp = statusline.section_lsp { trunc_width = 75 }
          local filename = statusline.section_filename { trunc_width = 140 }
          local harpoon_sec = section_harpoon { trunc_width = 75 }
          local fileinfo = statusline.section_fileinfo { trunc_width = 120 }
          local search = statusline.section_searchcount { trunc_width = 75 }
          local location = statusline.section_location { trunc_width = 75 }

          return statusline.combine_groups {
            { hl = mode_hl, strings = { mode } },
            { hl = 'MiniStatuslineDevinfo', strings = { git, diff, diagnostics, lsp } },
            '%<',
            { hl = 'MiniStatuslineFilename', strings = { filename } },
            '%=',
            { hl = 'MiniStatuslineFileinfo', strings = { harpoon_sec, fileinfo } },
            { hl = mode_hl, strings = { search, location } },
          }
        end,
      },
    }

    ---@diagnostic disable-next-line: duplicate-set-field
    statusline.section_location = function()
      return '%2l:%-2v'
    end
  end,
}
