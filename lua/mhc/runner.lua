-- Shared buffer guard, file-save, and split-terminal runner for single-language build/run modules.
local M = {}

local run_win

---Return the current buffer's file path if saved and matching `filetype`, else warn and return `nil`.
---@param label string
---@param filetype string
---@return string?
function M.current_source(label, filetype)
  local src = vim.api.nvim_buf_get_name(0)
  if src == '' then
    vim.notify(label .. ': save the file first', vim.log.levels.WARN)
    return nil
  end
  if vim.bo.filetype ~= filetype then
    vim.notify(label .. ': current buffer is not a ' .. label .. ' file', vim.log.levels.WARN)
    return nil
  end
  return src
end

---Shell-escape an argv list into a command string.
---@param cmd string[]
---@return string
function M.shell_command(cmd)
  return table.concat(vim.tbl_map(vim.fn.shellescape, cmd), ' ')
end

---Write the current buffer before building/running.
---@param label string
---@return boolean
function M.save(label)
  local ok, err = pcall(vim.cmd, 'write')
  if not ok then
    vim.notify(label .. ': could not write file: ' .. err, vim.log.levels.ERROR)
    return false
  end
  return true
end

---Open a bottom split terminal running `cmd` in `cwd`, closing any prior runner split.
---@param label string
---@param cmd string
---@param cwd string
function M.open_terminal(label, cmd, cwd)
  local tabpage = vim.api.nvim_get_current_tabpage()
  local wins = vim.api.nvim_tabpage_list_wins(tabpage)
  if run_win and vim.api.nvim_win_is_valid(run_win) and vim.api.nvim_win_get_tabpage(run_win) == tabpage and #wins > 1 then
    vim.api.nvim_win_close(run_win, true)
  end

  -- `new`, not `split`: `split` reuses the source buffer, and the terminal job
  -- would then replace the code in both windows with the terminal.
  vim.cmd 'botright 12new'
  run_win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].bufhidden = 'wipe'

  local job = vim.fn.jobstart({ vim.o.shell, '-c', cmd }, { cwd = cwd, term = true })
  if job <= 0 then
    vim.notify(label .. ': could not start terminal', vim.log.levels.ERROR)
    if vim.api.nvim_win_is_valid(run_win) then
      vim.api.nvim_win_close(run_win, true)
    end
    run_win = nil
    return
  end
  vim.cmd 'startinsert'
end

return M
