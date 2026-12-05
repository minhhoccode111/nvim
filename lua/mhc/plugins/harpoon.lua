return {
  'ThePrimeagen/harpoon',
  branch = 'harpoon2',
  dependencies = {
    'nvim-lua/plenary.nvim',
    'nvim-telescope/telescope.nvim',
  },
  opts = {
    settings = {
      save_on_toggle = true,
      sync_on_ui_close = true,
    },
  },
  config = function(_, opts)
    local harpoon = require 'harpoon'
    local harpoon_util = require 'mhc.harpoon_util'
    harpoon:setup(opts)

    local function redraw_bars()
      vim.schedule(function()
        vim.cmd.redrawstatus()
        vim.cmd.redrawtabline()
      end)
    end

    local function on_list_change()
      harpoon_util.invalidate()
      redraw_bars()
    end

    local pending_restore = nil

    -- HarpoonList:select does not update list._index in harpoon2 (commit 87b1a35),
    -- and default.select skips cursor restoration when a :bdelete'd buffer still
    -- has a buffer number (loaded=false). Track unloaded items in SELECT and
    -- restore their saved cursor position in NAVIGATE.
    harpoon:extend {
      SELECT = function(cx)
        pending_restore = nil
        if cx and cx.list and cx.idx then
          cx.list._index = cx.idx
        end
        if cx and cx.item and cx.item.context and not harpoon_util.is_item_loaded(cx.list, cx.item) then
          pending_restore = cx.item
        end
        redraw_bars()
      end,
      NAVIGATE = function(cx)
        local item = pending_restore
        pending_restore = nil
        if not item or not item.context or type(item.context.row) ~= 'number' then
          return
        end

        local bufnr = (cx and cx.buffer) or vim.api.nvim_get_current_buf()
        if not vim.api.nvim_buf_is_valid(bufnr) or vim.api.nvim_get_current_buf() ~= bufnr then
          return
        end

        local lines = vim.api.nvim_buf_line_count(bufnr)
        local row = math.max(1, math.min(item.context.row, lines))
        local line_text = vim.api.nvim_buf_get_lines(bufnr, row - 1, row, false)[1] or ''
        local col = math.max(0, math.min(item.context.col or 0, #line_text))

        vim.api.nvim_win_set_cursor(0, { row, col })
        if row ~= item.context.row or col ~= (item.context.col or 0) then
          item.context.row = row
          item.context.col = col
        end
      end,
      ADD = on_list_change,
      REMOVE = on_list_change,
      REORDER = on_list_change,
      REPLACE = on_list_change,
      LIST_CHANGE = on_list_change,
    }

    local map = vim.keymap.set
    map('n', '<leader>oa', function()
      harpoon:list():add()
    end, { desc = 'Harp[o]on: [A]dd file' })

    map('n', '<leader>oo', function()
      harpoon.ui:toggle_quick_menu(harpoon:list(), {
        border = 'rounded',
        title_pos = 'center',
      })
    end, { desc = 'Harp[o]on: [O]pen quick menu' })

    map('n', '<leader>of', function()
      local conf = require('telescope.config').values
      local pickers = require 'telescope.pickers'
      local finders = require 'telescope.finders'
      local actions = require 'telescope.actions'
      local action_state = require 'telescope.actions.state'

      local function make_finder()
        local harpoon_list = harpoon:list()
        local root = harpoon_util.get_root(harpoon_list)
        local results = {}
        for i = 1, harpoon_list:length() do
          local item = harpoon_list:get(i)
          if item and item.value and item.value ~= '' then
            table.insert(results, {
              idx = i,
              value = item.value,
              path = harpoon_util.resolve_path(root, item.value),
              lnum = item.context and item.context.row or nil,
            })
          end
        end

        return finders.new_table {
          results = results,
          entry_maker = function(entry)
            return {
              value = entry,
              display = string.format('[%d] %s', entry.idx, entry.value),
              ordinal = entry.idx .. ' ' .. entry.value,
              path = entry.path,
              lnum = type(entry.lnum) == 'number' and entry.lnum > 0 and entry.lnum or nil,
            }
          end,
        }
      end

      pickers
        .new({}, {
          prompt_title = 'Harpoon',
          finder = make_finder(),
          previewer = conf.file_previewer {},
          sorter = conf.generic_sorter {},
          attach_mappings = function(prompt_bufnr, picker_map)
            actions.select_default:replace(function()
              local selection = action_state.get_selected_entry()
              actions.close(prompt_bufnr)
              if selection and selection.value then
                harpoon:list():select(selection.value.idx)
              end
            end)

            picker_map({ 'i', 'n' }, '<C-d>', function()
              local selection = action_state.get_selected_entry()
              if not selection or not selection.value then
                return
              end
              harpoon:list():remove_at(selection.value.idx)
              harpoon:sync()
              action_state.get_current_picker(prompt_bufnr):refresh(make_finder(), { reset_prompt = false })
            end, { desc = 'Harpoon: Delete pinned file' })

            return true
          end,
        })
        :find()
    end, { desc = 'Harp[o]on: [F]ind in Telescope' })

    local function nav_next()
      harpoon:list():next { ui_nav_wrap = true }
    end
    local function nav_prev()
      harpoon:list():prev { ui_nav_wrap = true }
    end

    for _, lhs in ipairs { '<leader>oj', '<leader>on' } do
      map('n', lhs, nav_next, { desc = 'Harp[o]on: Next file' })
    end
    for _, lhs in ipairs { '<leader>ok', '<leader>op' } do
      map('n', lhs, nav_prev, { desc = 'Harp[o]on: Previous file' })
    end

    for i = 1, 9 do
      map('n', '<leader>o' .. i, function()
        harpoon:list():select(i)
      end, { desc = 'Harp[o]on: File ' .. i })
    end
  end,
}
