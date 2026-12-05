local M = {}

local realpath_cache = {}
local list_cache = nil
local dirty = true

local function canonical_path(path)
  if not path or path == '' then
    return ''
  end

  local cached = realpath_cache[path]
  if cached ~= nil then
    return cached
  end

  local norm = vim.fs.normalize(vim.uv.fs_realpath(path) or path)
  realpath_cache[path] = norm
  return norm
end

---Invalidate cached Harpoon path and slot lookups.
function M.invalidate()
  dirty = true
  realpath_cache = {}
end

---Resolve a Harpoon list root directory safely, falling back to `cwd`.
---@param list? table
---@param fallback_cwd? string
---@return string
function M.get_root(list, fallback_cwd)
  local get_root = list and list.config and list.config.get_root_dir
  if type(get_root) == 'function' then
    local ok_root, root = pcall(get_root)
    if ok_root and type(root) == 'string' and root ~= '' then
      return root
    end
  end
  return fallback_cwd or vim.uv.cwd() or ''
end

---Resolve a Harpoon entry value (relative to project root, tilde, or absolute) to a normalized path.
---@param root string
---@param value string
---@return string
function M.resolve_path(root, value)
  if value == '~' or value:sub(1, 2) == '~/' or value:sub(1, 1) == '/' then
    return vim.fs.normalize(value)
  end
  return vim.fs.normalize(root .. '/' .. value)
end

local function get_list_index()
  local ok, harpoon = pcall(require, 'harpoon')
  if not ok then
    return nil
  end

  local cwd = vim.uv.cwd()
  if not cwd or cwd == '' then
    return nil
  end

  local ok_list, list = pcall(harpoon.list, harpoon)
  if not ok_list or not list then
    return nil
  end

  local len = list:length()
  if len == 0 then
    list_cache = nil
    dirty = false
    return nil
  end

  if
    not dirty
    and list_cache
    and list_cache.cwd == cwd
    and list_cache.list == list
    and list_cache.len == len
  then
    return list_cache
  end

  local root = M.get_root(list, cwd)

  local slots = {}
  local by_path = {}
  for i = 1, len do
    local item = list:get(i)
    if item and item.value and item.value ~= '' then
      local key = canonical_path(M.resolve_path(root, item.value))
      if key ~= '' and not by_path[key] then
        by_path[key] = i
      end
      table.insert(slots, i)
    end
  end

  list_cache = {
    cwd = cwd,
    list = list,
    len = len,
    slots = slots,
    by_path = by_path,
  }
  dirty = false
  return list_cache
end

---Return the pinned Harpoon slot index for `bufnr`, if any.
---@param bufnr integer
---@return integer?
function M.get_slot(bufnr)
  local idx_data = get_list_index()
  if not idx_data then
    return nil
  end

  local target = (not bufnr or bufnr == 0) and vim.api.nvim_get_current_buf() or bufnr
  if not vim.api.nvim_buf_is_valid(target) then
    return nil
  end

  local buf_name = vim.api.nvim_buf_get_name(target)
  if buf_name == '' then
    return nil
  end

  return idx_data.by_path[canonical_path(buf_name)]
end

---Return pinned Harpoon slot numbers and the matching slot index for `bufnr`, if any.
---@param bufnr integer
---@return integer[] slots
---@return integer? current_idx
function M.get_slots(bufnr)
  local idx_data = get_list_index()
  if not idx_data then
    return {}, nil
  end

  return idx_data.slots, M.get_slot(bufnr)
end

local function find_loaded_buf(target_canon)
  if target_canon == '' then
    return nil
  end

  for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(bufnr) then
      local name = vim.api.nvim_buf_get_name(bufnr)
      if name ~= '' and canonical_path(name) == target_canon then
        return bufnr
      end
    end
  end

  return nil
end

---Return whether `item`'s target file currently has a loaded Neovim buffer.
---@param list? table
---@param item? table
---@return boolean
function M.is_item_loaded(list, item)
  if not item or not item.value or item.value == '' then
    return false
  end

  local target = canonical_path(M.resolve_path(M.get_root(list), item.value))
  return find_loaded_buf(target) ~= nil
end

---Pin `abs_path` to the active Harpoon list without reading a sidebar window's cursor.
---@param abs_path string
---@return integer? slot_idx
---@return boolean added
function M.add_path(abs_path)
  if not abs_path or abs_path == '' then
    return nil, false
  end

  local ok, harpoon = pcall(require, 'harpoon')
  if not ok then
    return nil, false
  end

  local cwd = vim.uv.cwd()
  if not cwd or cwd == '' then
    return nil, false
  end

  local ok_list, list = pcall(harpoon.list, harpoon)
  if not ok_list or not list then
    return nil, false
  end

  local norm_abs = vim.fs.normalize(abs_path)
  local target_canon = canonical_path(norm_abs)
  local idx_data = get_list_index()
  if idx_data and idx_data.by_path[target_canon] then
    return idx_data.by_path[target_canon], false
  end

  local root = M.get_root(list, cwd)
  local rel_path = require('plenary.path'):new(norm_abs):make_relative(root)

  local pos = { 1, 0 }
  local loaded_buf = find_loaded_buf(target_canon)
  if loaded_buf then
    local winid = vim.fn.bufwinid(loaded_buf)
    if winid ~= -1 then
      pos = vim.api.nvim_win_get_cursor(winid)
    end
  end

  list:add {
    value = rel_path,
    context = {
      row = pos[1],
      col = pos[2],
    },
  }

  local _, idx = list:get_by_value(rel_path)
  return idx, true
end

return M
