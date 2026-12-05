-- REQUIRED SYSTEM DEPS (install before opening nvim or the luarocks build will fail):
--   1. npm install -g tree-sitter-cli
--   2. luarocks install luarocks-build-treesitter-parser
-- rest.nvim depends on tree-sitter-http, which is built from source via LuaRocks.
-- It needs the `tree-sitter` CLI to compile the parser grammar, and the
-- luarocks-build-treesitter-parser build backend to be globally accessible.
return {
  'rest-nvim/rest.nvim',

  init = function()
    vim.g.rest_nvim = {
      ui = {
        winbar = true,
        keybinds = {
          prev = 'I',
          next = 'O',
        },
      },
    }
  end,

  config = function()
    local format_augroup = vim.api.nvim_create_augroup('mhc-rest-formatprg', { clear = true })

    vim.api.nvim_create_autocmd('FileType', {
      group = format_augroup,
      pattern = 'json',
      callback = function(args)
        vim.bo[args.buf].formatprg = 'jq'
      end,
    })

    vim.api.nvim_create_autocmd('FileType', {
      group = format_augroup,
      pattern = 'html',
      callback = function(args)
        vim.bo[args.buf].formatprg = 'tidy -q -indent'
      end,
    })

    local map = vim.keymap.set

    map('n', '<leader>ar', '<cmd>Rest run<cr>', { desc = '[A]ction: API [R]un Under Cursor' })
    map('n', '<leader>aa', function()
      local name = vim.fn.input 'Run API name: '
      if name ~= '' then
        vim.cmd('Rest run ' .. name)
      else
        print 'Cancelled'
      end
    end, { desc = '[A]ction: API Run By N[a]me' })
  end,
}
