local function tab_or_copilot()
  local suggestion = require 'copilot.suggestion'

  if suggestion.is_visible() and vim.fn.pumvisible() == 0 and not vim.b.copilot_suggestion_hidden then
    suggestion.accept()
    return '<Ignore>'
  end

  return '<Tab>'
end

return {
  'zbirenbaum/copilot.lua',
  cmd = 'Copilot',
  event = 'InsertEnter',
  keys = {
    {
      '<leader>tC',
      function()
        local client = require 'copilot.client'
        local command = require 'copilot.command'
        if client.is_disabled() then
          command.enable()
          vim.notify 'Copilot inline suggestion enabled'
        else
          command.disable()
          vim.notify 'Copilot inline suggestion disabled'
        end
      end,
      desc = '[T]oggle [C]opilot inline suggestion',
    },
  },
  opts = {
    panel = { enabled = false },
    filetypes = { markdown = true },
    suggestion = {
      enabled = true,
      auto_trigger = true,
      trigger_on_accept = false,
      -- Neovim debounces textDocument/didChange by ~150ms. Ask Copilot
      -- later than that, otherwise it can query a document that doesn't
      -- contain the line we just created with <Enter> yet.
      debounce = 200,
      keymap = {
        -- Disable Copilot's own accept mapping. Its passthrough fallback
        -- breaks after Copilot is toggled off/on, because restoring the
        -- previous mapping drops the `expr` flag and swallows <Tab>.
        accept = false,
      },
    },
  },
  config = function(_, opts)
    -- copilot.lua reports `b:changedtick` as the document version, but the
    -- Copilot server only knows the version sent with textDocument/didOpen
    -- and didChange (vim.lsp.util.buf_versions). When the buffer is modified
    -- before Copilot attaches, those versions diverge and the server
    -- silently returns no completions. Send the version Neovim actually
    -- gave the server.
    local util = require 'copilot.util'
    if not util._copilot_version_patch then
      util._copilot_version_patch = true
      local get_doc = util.get_doc
      util.get_doc = function()
        local doc = get_doc()
        doc.version = (vim.lsp.util.buf_versions or {})[vim.api.nvim_get_current_buf()] or 0
        return doc
      end
    end

    require('copilot').setup(opts)

    local NO_SUGGESTION_DELAY_MS = 1000
    local FLASH_DURATION_MS = 1500

    -- Feedback that is actually visible in insert mode: echo/vim.notify
    -- messages are hidden behind the mode indicator while inserting.
    local flash_win
    local flash_buf
    local flash_id = 0

    local function close_flash()
      if flash_win and vim.api.nvim_win_is_valid(flash_win) then
        vim.api.nvim_win_close(flash_win, true)
      end
      flash_win = nil
      if flash_buf and vim.api.nvim_buf_is_valid(flash_buf) then
        vim.api.nvim_buf_delete(flash_buf, { force = true })
      end
      flash_buf = nil
    end

    local function flash(msg)
      close_flash()
      flash_id = flash_id + 1
      local id = flash_id

      -- +2 for horizontal padding; nvim_open_win's width excludes the border.
      local width = math.min(#msg + 2, math.max(vim.o.columns - 4, 10))
      local buf = vim.api.nvim_create_buf(false, true)
      vim.api.nvim_buf_set_lines(buf, 0, -1, false, { msg })
      local win = vim.api.nvim_open_win(buf, false, {
        relative = 'editor',
        row = math.max(vim.o.lines - 4, 0),
        col = math.max(vim.o.columns - width - 2, 0),
        width = width,
        height = 1,
        style = 'minimal',
        border = 'rounded',
        focusable = false,
        noautocmd = true,
      })
      flash_win, flash_buf = win, buf

      vim.defer_fn(function()
        if id == flash_id then
          close_flash()
        end
      end, FLASH_DURATION_MS)
    end

    local blink_group = vim.api.nvim_create_augroup('mhc-copilot-blink', { clear = true })
    vim.api.nvim_create_autocmd('User', {
      group = blink_group,
      pattern = 'BlinkCmpMenuOpen',
      callback = function()
        require('copilot.suggestion').dismiss()
        vim.b.copilot_suggestion_hidden = true
      end,
    })
    vim.api.nvim_create_autocmd('User', {
      group = blink_group,
      pattern = 'BlinkCmpMenuClose',
      callback = function()
        vim.b.copilot_suggestion_hidden = false
      end,
    })

    if not (package.loaded['blink.cmp'] or require('lazy.core.config').plugins['blink.cmp']) then
      vim.keymap.set('i', '<Tab>', tab_or_copilot, {
        desc = 'Accept Copilot suggestion or indent',
        expr = true,
        replace_keycodes = true,
        silent = true,
      })
    end

    -- Manually request/cycle inline suggestions with the arrow keys.
    -- Do NOT call dismiss() first: it throws away Copilot's cached
    -- completions, so the fresh request just returns the same first
    -- suggestion again (looks like nothing changed).
    local trigger_id = 0

    local function copilot_manual(direction)
      if require('copilot.client').is_disabled() then
        return
      end

      local suggestion = require 'copilot.suggestion'
      if direction > 0 then
        suggestion.next()
      else
        suggestion.prev()
      end

      trigger_id = trigger_id + 1
      local id = trigger_id
      local bufnr = vim.api.nvim_get_current_buf()
      local tick = vim.b.changedtick

      vim.defer_fn(function()
        if
          id == trigger_id
          and vim.api.nvim_get_current_buf() == bufnr
          and vim.b.changedtick == tick
          and vim.fn.mode():match '^[iR]'
          and not suggestion.is_visible()
        then
          flash 'Copilot: no suggestion available here'
        end
      end, NO_SUGGESTION_DELAY_MS)
    end

    local function arrow_or_copilot(key, direction)
      local blink = package.loaded['blink.cmp']
      local blink_visible = blink and type(blink.is_visible) == 'function' and blink.is_visible()
      if vim.fn.pumvisible() ~= 0 or vim.b.copilot_suggestion_hidden or blink_visible or require('copilot.client').is_disabled() then
        -- Let the completion menu handle the arrow, or fall back to normal
        -- cursor movement when Copilot is hidden or toggled off.
        return key
      end
      copilot_manual(direction)
      return '<Ignore>'
    end

    vim.keymap.set('i', '<Right>', function()
      return arrow_or_copilot('<Right>', 1)
    end, { expr = true, replace_keycodes = true, desc = 'Copilot: next suggestion', silent = true })

    vim.keymap.set('i', '<Left>', function()
      return arrow_or_copilot('<Left>', -1)
    end, { expr = true, replace_keycodes = true, desc = 'Copilot: previous suggestion', silent = true })
  end,
}
