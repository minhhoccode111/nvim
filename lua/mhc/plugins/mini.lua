-- Collection of various small independent plugins/modules
return {
  'echasnovski/mini.nvim',
  config = function()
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
          local location = statusline.section_location()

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
