return {
  'nvim-telescope/telescope.nvim',
  version = '*',
  dependencies = {
    'nvim-lua/plenary.nvim',
    {
      'nvim-telescope/telescope-fzf-native.nvim',
      build = "make CFLAGS='-O3 -Wall -fpic -std=gnu99 -shared'",
      cond = function()
        return vim.fn.executable 'make' == 1
      end,
    },
    'nvim-telescope/telescope-ui-select.nvim',

    -- Useful for getting pretty icons, but requires a Nerd Font.
    { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
  },
  config = function()
    local actions = require 'telescope.actions'

    require('telescope').setup {
      defaults = {
        -- this set live_grep and grep_string include hidden files by default
        vimgrep_arguments = {
          'rg',
          '--color=never',
          '--no-heading',
          '--with-filename',
          '--line-number',
          '--column',
          '--smart-case',
          '--hidden',
          '--no-ignore',

          '--glob',
          '!.git/', -- exclude git dir

          '--glob',
          '!dist/', -- exclude js

          '--glob',
          '!build/', -- exclude js

          '--glob',
          '!node_modules/', -- exclude js

          '--glob',
          '!.next/', -- exclude js

          '--glob',
          '!obj/', -- exclude c#

          '--glob',
          '!bin/', -- exclude c#

          '--glob',
          '!*.lock', -- exclude *.lock files

          '--glob',
          '!*.lockb', -- exclude bun.lockb

          '--glob',
          '!*-lock.*', -- exclude lockfiles such as package-lock.json / pnpm-lock.yaml

          '--glob',
          '!*ca.crt*', -- exclude cert files

          -- '--glob', '!exclude_dir/', -- add more rules if needed
        },
        mappings = {
          i = {
            ['<c-u>'] = false,
            ['<c-enter>'] = 'to_fuzzy_refine',
            ['<tab>'] = actions.select_default,
          },
          -- n = { ['<tab>'] = require('telescope.actions').select_default },
        },
      },
      -- pickers = {}
      extensions = {
        ['ui-select'] = {
          require('telescope.themes').get_dropdown(),
        },
      },
    }

    local telescope = require 'telescope'
    for _, ext in ipairs { 'fzf', 'ui-select', 'aerial' } do
      if vim.api.nvim_get_runtime_file('lua/telescope/_extensions/' .. ext .. '.lua', false)[1] then
        local ok, err = pcall(telescope.load_extension, ext)
        if not ok then
          vim.notify(('Telescope extension %q failed to load: %s'):format(ext, err), vim.log.levels.WARN)
        end
      end
    end
    -- pcall(telescope.load_extension, 'flutter') -- NOTE: turn on the plugin in mhc/init.lua too

    -- See `:help telescope.builtin`
    -- mine
    local builtin = require 'telescope.builtin'
    local map = vim.keymap.set
    map('n', '<leader>fh', builtin.help_tags, { desc = '[F]ind [H]elp' })
    map('n', '<leader>fk', builtin.keymaps, { desc = '[F]ind [K]eymaps' })
    map('n', '<leader>ff', function()
      builtin.fd {
        follow = true,
        file_ignore_patterns = {
          'frontend', -- ignore nested frontend project
        },
      }
    end, { desc = '[F]ind [F]iles' })
    map('n', '<leader>fS', builtin.builtin, { desc = '[F]ind [S]elect Telescope' })
    map('n', '<leader>fw', builtin.grep_string, { desc = '[F]ind Current [W]ord' })
    map('n', '<leader>fg', function()
      local input = vim.fn.input 'rg > '
      if input == '' then
        return
      end
      builtin.grep_string { search = input }
    end, { desc = '[F]ind [G]rep String' })
    map('n', '<leader>fd', builtin.diagnostics, { desc = '[F]ind [D]iagnostics' })
    map('n', '<leader>fo', builtin.oldfiles, { desc = '[F]ind [O]ld (Opened) Files' })
    map('n', '<leader>fb', builtin.buffers, { desc = '[F]ind Current [B]uffers' })
    map('n', '<leader>fc', function()
      local root_res = vim.system({ 'git', 'rev-parse', '--show-toplevel' }, { text = true }):wait(3000)
      if root_res.code ~= 0 then
        vim.notify('Not inside a git repository', vim.log.levels.WARN)
        return
      end
      local root = vim.trim(root_res.stdout)
      local diff_res = vim.system({ 'git', 'diff', '--name-only', '--diff-filter=U' }, { cwd = root, text = true }):wait(3000)
      if diff_res.code ~= 0 then
        vim.notify('Failed to list git conflicts', vim.log.levels.WARN)
        return
      end
      local files = vim.split(diff_res.stdout or '', '\n', { trimempty = true })
      if #files == 0 then
        vim.notify('No git conflicts found', vim.log.levels.INFO)
        return
      end

      local pickers = require 'telescope.pickers'
      local finders = require 'telescope.finders'
      local conf = require('telescope.config').values
      local action_state = require 'telescope.actions.state'

      pickers
        .new({}, {
          prompt_title = 'Git Conflicts',
          finder = finders.new_table { results = files },
          sorter = conf.generic_sorter {},
          previewer = conf.file_previewer { cwd = root },
          attach_mappings = function(prompt_bufnr, picker_map)
            local function open_conflict()
              local entry = action_state.get_selected_entry()
              actions.close(prompt_bufnr)
              if not entry then
                return
              end
              local path = vim.fs.joinpath(root, entry[1])
              vim.cmd('tabedit ' .. vim.fn.fnameescape(path))
              vim.cmd 'Gvdiffsplit!'
            end

            picker_map({ 'i', 'n' }, '<CR>', open_conflict)
            return true
          end,
        })
        :find()
    end, { desc = '[F]ind Git [C]onflicts' })
    map('n', '<leader>fs', builtin.git_status, { desc = '[F]ind Git [S]tatus' })
    map('n', '<c-p>', builtin.resume, { desc = '[F]ind [R]esume' })
    map('n', '<leader>fa', function()
      builtin.fd {
        no_ignore = true,
        hidden = true,
        follow = true,
        file_ignore_patterns = {
          '.git/',
          'node_modules/',
          'frontend/',
          '.next/',
          'obj/',
          'bin/',
          'build/',
          'dist/',
          'public/',
        },
      }
    end, { desc = '[F]ind [A]ll files' })

    -- Slightly advanced example of overriding default behavior and theme
    map('n', '<leader>/', function()
      -- You can pass additional configuration to Telescope to change the theme, layout, etc.
      builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
        winblend = 10,
        previewer = false,
      })
    end, { desc = '[/] Fuzzily search in current buffer' })

    -- It's also possible to pass additional configuration options.
    --  See `:help telescope.builtin.live_grep()` for information about particular keys
    map('n', '<leader>f/', function()
      builtin.live_grep {
        grep_open_files = true,
        prompt_title = 'Live Grep',
      }
    end, { desc = '[F]ind [/] in Open Files' })
  end,
}
