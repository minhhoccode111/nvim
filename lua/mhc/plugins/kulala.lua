local function run_by_name()
  require('kulala.db').set_current_buffer()
  local requests = require('kulala.parser.document').get_document()
  if not requests or #requests == 0 then
    vim.notify('Kulala: no requests found in buffer', vim.log.levels.WARN)
    return
  end

  vim.ui.select(requests, {
    prompt = 'Run API request:',
    format_item = function(req)
      return req.name or ((req.method or '') .. ' ' .. (req.url or ''))
    end,
  }, function(choice)
    if choice and choice.start_line then
      require('kulala.ui'):open_all(choice.start_line)
    elseif choice then
      vim.notify('Kulala: request has no start line', vim.log.levels.WARN)
    end
  end)
end

return {
  'mistweaverco/kulala.nvim',
  version = '5.*',
  submodules = false,
  ft = { 'http', 'rest' },
  keys = {
    {
      '<leader>ar',
      function()
        require('kulala').run()
      end,
      ft = { 'http', 'rest' },
      desc = '[A]ction: API [R]un Under Cursor',
    },
    {
      '<leader>aa',
      run_by_name,
      ft = { 'http', 'rest' },
      desc = '[A]ction: API Run By N[a]me',
    },
    {
      '<leader>aA',
      function()
        require('kulala').run_all()
      end,
      ft = { 'http', 'rest' },
      desc = '[A]ction: API Run [A]ll',
    },
    {
      '<leader>ae',
      function()
        require('kulala').set_selected_env()
      end,
      ft = { 'http', 'rest' },
      desc = '[A]ction: Select [E]nv File',
    },
  },
  opts = {
    global_keymaps = false,
  },
  config = function(_, opts)
    require('kulala').setup(opts)

    local format_augroup = vim.api.nvim_create_augroup('mhc-kulala-formatprg', { clear = true })
    local formatprgs = {
      json = { exe = 'jq', cmd = 'jq' },
      html = { exe = 'tidy', cmd = 'tidy -q -indent' },
    }
    for ft, spec in pairs(formatprgs) do
      vim.api.nvim_create_autocmd('FileType', {
        group = format_augroup,
        pattern = ft,
        callback = function(args)
          if vim.fn.executable(spec.exe) == 1 then
            vim.bo[args.buf].formatprg = spec.cmd
          end
        end,
      })
    end
  end,
}
