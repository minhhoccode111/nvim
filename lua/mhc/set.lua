vim.filetype.add { extension = { templ = 'templ', week = 'markdown' } }

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed
vim.g.have_nerd_font = true

-- [[ Setting options ]]
-- See `:help vim.opt`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Make line numbers default
vim.opt.number = true
-- You can also add relative line numbers, to help with jumping.
--  Experiment for yourself to see if you like it!
vim.opt.relativenumber = true -- false

-- Add the g flag to search/replace by default
vim.opt.gdefault = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- things like hover
vim.opt.mousemoveevent = true

-- mine
-- fat cursor
vim.opt.guicursor = ''

-- line wrap, combine with relative number to jump faster
vim.opt.wrap = false

-- Don't show startup message
vim.opt.shortmess:append 'I'

-- Show the current mode in the command line
vim.opt.showmode = true

-- Enable 24-bit RGB
vim.opt.termguicolors = true

-- disply a line at column 80
vim.opt.colorcolumn = '80'

-- mine

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.opt.clipboard = 'unnamedplus'

-- Enable break indent
vim.opt.breakindent = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 50 -- 250

-- Decrease mapped sequence wait time
-- Displays which-key popup sooner
vim.opt.timeoutlen = 250

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 5 -- 10

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.hl.hl_op()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Delete unused empty [No Name] buffers when entering a named file buffer
vim.api.nvim_create_autocmd('BufEnter', {
  desc = 'Delete unused empty [No Name] buffers when opening a file',
  group = vim.api.nvim_create_augroup('mhc-clean-empty-buf', { clear = true }),
  callback = function(args)
    local cur = args.buf
    if not vim.api.nvim_buf_is_valid(cur) or vim.bo[cur].buftype ~= '' or vim.api.nvim_buf_get_name(cur) == '' then
      return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if
        buf ~= cur
        and vim.api.nvim_buf_is_valid(buf)
        and vim.bo[buf].buflisted
        and vim.bo[buf].buftype == ''
        and not vim.bo[buf].modified
        and vim.api.nvim_buf_get_name(buf) == ''
        and #vim.fn.win_findbuf(buf) == 0
      then
        local lines = vim.api.nvim_buf_get_lines(buf, 0, 2, false)
        if #lines <= 1 and (lines[1] or '') == '' then
          pcall(vim.api.nvim_buf_delete, buf, { force = false })
        end
      end
    end
  end,
})

-- disable some default providers
vim.g['loaded_node_provider'] = 0
vim.g['loaded_python3_provider'] = 0
vim.g['loaded_perl_provider'] = 0
vim.g['loaded_ruby_provider'] = 0
