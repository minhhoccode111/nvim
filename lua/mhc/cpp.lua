-- Build and run single-file C++ programs.
--
-- Output binary is `out` next to the source file, matching cpp-practice's
-- existing layout and .gitignore.
local runner = require 'mhc.runner'

local M = {}

local args = { 'g++', '-std=c++20', '-g', '-O0', '-Wall', '-Wextra', '-Wpedantic' }

local function has_main(src)
  local f = io.open(src, 'r')
  if not f then
    return false
  end
  local text = f:read '*a'
  f:close()
  return text:match '%f[%w_]main%s*%(' ~= nil
end

local function binary(src)
  return vim.fn.fnamemodify(src, ':h') .. '/out'
end

local function compile_args(src)
  local cmd = vim.list_extend({}, args)
  vim.list_extend(cmd, { src, '-o', binary(src) })
  return cmd
end

function M.build()
  local src = runner.current_source('C++', 'cpp')
  if not src or not runner.save 'C++' then
    return
  end
  runner.open_terminal('C++', runner.shell_command(compile_args(src)), vim.fn.fnamemodify(src, ':h'))
end

function M.run()
  local src = runner.current_source('C++', 'cpp')
  if not src or not runner.save 'C++' then
    return
  end
  if not has_main(src) then
    vim.notify('C++: no main() in file, cannot run', vim.log.levels.WARN)
    return
  end
  local cmd = runner.shell_command(compile_args(src)) .. ' && ' .. vim.fn.shellescape(binary(src))
  runner.open_terminal('C++', cmd, vim.fn.fnamemodify(src, ':h'))
end

return M
