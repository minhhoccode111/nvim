-- Build and run Go packages.
local runner = require 'mhc.runner'

local M = {}

local function is_main(src)
  local f = io.open(src, 'r')
  if not f then
    return false
  end
  for line in f:lines() do
    if line:match '^%s*package%s+main%s*$' then
      f:close()
      return true
    end
  end
  f:close()
  return false
end

function M.build()
  local src = runner.current_source('Go', 'go')
  if not src or not runner.save 'Go' then
    return
  end
  local dir = vim.fn.fnamemodify(src, ':h')
  local has_mod = vim.fn.filereadable(dir .. '/go.mod') == 1
  local fname = vim.fn.fnamemodify(src, ':t')
  local cmd
  if is_main(src) then
    cmd = has_mod and 'go build -o out .' or ('go build -o out ' .. vim.fn.shellescape(fname))
  else
    cmd = has_mod and 'go build .' or ('go vet ' .. vim.fn.shellescape(fname))
  end
  runner.open_terminal('Go', cmd, dir)
end

function M.run()
  local src = runner.current_source('Go', 'go')
  if not src or not runner.save 'Go' then
    return
  end
  if not is_main(src) then
    vim.notify('Go: current package is not `main`, cannot run', vim.log.levels.WARN)
    return
  end
  local dir = vim.fn.fnamemodify(src, ':h')
  local has_mod = vim.fn.filereadable(dir .. '/go.mod') == 1
  local fname = vim.fn.fnamemodify(src, ':t')
  local cmd = has_mod and 'go run .' or ('go run ' .. vim.fn.shellescape(fname))
  runner.open_terminal('Go', cmd, dir)
end

return M
