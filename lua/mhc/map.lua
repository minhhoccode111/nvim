local map = vim.keymap.set
local nomap = vim.keymap.del

--[[ KEYS ]]

-- Enter Normal mode from Insert mode
map('i', 'jj', '<esc>', { desc = 'Enter Normal mode from Insert mode' })

-- Visual mode JK to mode selected text
-- Copy from The Prime Agen, work like magic
map('x', '<a-j>', ":m '>+1<CR>gv=gv", { desc = 'Hold Alt Move Line' })
map('x', '<a-k>', ":m '<-2<CR>gv=gv", { desc = 'Hold Alt Move Line' })
-- Normal mode auto enter visual and exit after getting things done
map('n', '<a-j>', "V:m '>+1<CR>gv=gv<esc>", { desc = 'Hold Alt Move Line' })
map('n', '<a-k>', "V:m '<-2<CR>gv=gv<esc>", { desc = 'Hold Alt Move Line' })

-- Join line below but keep cursor position the same
map('n', 'J', 'mzJ`z', { desc = 'Join line below and keep cursor position the same' })

-- Center cursor after moving screen
map('n', 'n', 'nzzzv', { desc = 'Center cursor after moving screen' })
map('n', 'N', 'Nzzzv', { desc = 'Center cursor after moving screen' })

-- Basic movement and jumping
map({ 'n', 'o', 'v' }, 'H', '^', { desc = 'Jump to start of line' })
map({ 'n', 'o', 'v' }, 'L', '$', { desc = 'Jump to end of line' })
-- no Visual since it is used to move line up and down
map({ 'n', 'o', 'v' }, 'K', '%', { desc = 'Jump between braces' })

-- Insert new line below and stay in Normal mode
map('n', 'O', 'o<esc>', { desc = 'New line below' })

-- Paste over selected text without losing current clipboard
map('x', '<leader>p', '"_dP', { desc = 'Paste without losing clipboard' })

-- Native multi-cursor: clear all cursors (default <C-l> clashes with tmux-navigator)
-- Builtin <C-l> clear is n-mode-only, so call the extmark API directly for n/i/x.
-- See :help mcursor-clear
map({ 'n', 'i', 'x' }, '<C-q>', function()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace 'nvim.multicursor', 0, -1)
end, { desc = 'Multi-cursor: clear all cursors' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
-- <esc><esc>
map('t', 'jj', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- TIP: Disable arrow keys in normal mode
-- map('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
-- map('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
-- map('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
-- map('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

-- better default
map('c', '%s/', '%s/\\v', { desc = 'Very magic regex' })
map('n', '/', '/\\v', { desc = 'Default magic regex' })
map('n', '?', '?\\v', { desc = 'Default magic regex' })

--[[ COMMANDS ]]

-- Replace regex string current file
map('n', '<leader>rr', [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = '[R]eplace [R]egex String' })
-- Replace variable name using inc-rename.nvim
map('n', '<leader>rn', function()
  return ':IncRename ' .. vim.fn.expand '<cword>'
end, { expr = true, desc = '[R]eplace Var [N]ame' })

-- Toggle small things -- `!` stand for toggle action
map('n', '<leader>tn', '<cmd>set nu!<cr>', { desc = '[T]oggle [N]umber Line' })
map('n', '<leader>tr', '<cmd>set rnu!<cr>', { desc = '[T]oggle [R]elative Number Line' })
map('n', '<leader>tw', '<cmd>set wrap!<cr>', { desc = '[T]oggle [W]rap Line' })
map('n', '<leader>td', function()
  vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = '[T]oggle [D]iagnostic Warning' })

-- toggle gj, gk movement
local isMovementEnabled = false
map('n', '<leader>tM', function()
  if isMovementEnabled then
    isMovementEnabled = false
    pcall(nomap, { 'n', 'x' }, 'j')
    pcall(nomap, { 'n', 'x' }, 'k')
  else
    isMovementEnabled = true
    map({ 'n', 'x' }, 'j', 'gj', { desc = 'Enable keymap for j' })
    map({ 'n', 'x' }, 'k', 'gk', { desc = 'Enable keymap for k' })
  end
end, { desc = '[T]oggle [M]ovement gj, gk' })

-- Close window
map('n', '<leader>xx', '<cmd> q <cr>', { desc = '[X]Close w/ :q' })
map('n', '<leader>xa', '<cmd> qa <cr>', { desc = '[X]Close w/ :q[a]' })
map('n', '<leader>xf', '<cmd> qa! <cr>', { desc = '[X]Close [F]orce w/ :qa!' })

-- Change window Width
map('n', '<a-,>', '<c-w><', { desc = 'Decrease Window Width' })
map('n', '<a-.>', '<c-w>>', { desc = 'Increase Window Width' })

-- Change window Height
map('n', '<a-->', '<c-w>-', { desc = 'Decrease Window Height' })
map('n', '<a-=>', '<c-w>+', { desc = 'Increase Window Height' })

-- Split window
map('n', '<leader>_', '<cmd> sp <cr>', { desc = '[_] Horizontal Window' })
map('n', '<leader>|', '<cmd> vsp <cr>', { desc = '[|] Vertical Window' })

-- Cycle through files in current buffer
map('n', '<c-o>', '<cmd> bn <cr>', { desc = 'Next Buffer', silent = true })
map('n', '<c-i>', '<cmd> bp <cr>', { desc = 'Prev Buffer', silent = true })
-- the default ones but use Alt because i rarely use it, and for me `i` is back and `o` is forth
-- map('n', '<A-[>', '<C-o>', { desc = 'Go to older position in jump list' })
-- map('n', '<A-]>', '<C-i>', { desc = 'Go to newer position in jump list' })
map('n', '<A-p>', '<C-o>', { desc = 'Go to previous position in jump list' })
map('n', '<A-n>', '<C-i>', { desc = 'Go to next position in jump list' })

-- Print current filepath
map('n', '<leader>no', function()
  local filepath = vim.fn.fnamemodify(vim.fn.expand '%', ':~:.')
  vim.fn.setreg('+', filepath) -- '+' is the system clipboard register
  print(filepath)
end, { desc = '[N][o] current file path' })

map('n', '<leader>nO', function()
  local filepath = vim.fn.expand '%:p'
  vim.fn.setreg('+', filepath)
  print(filepath)
end, { desc = '[N][O] current file absolute path' })

-- Diagnostic keymaps
map('n', '<leader>k', function()
  vim.diagnostic.jump { count = -1 }
end, { desc = '[D]iagnostic: [k]Previous message' })
map('n', '<leader>j', function()
  vim.diagnostic.jump { count = 1 }
end, { desc = '[D]iagnostic: [j]Next message' })
map('n', '<leader>e', vim.diagnostic.open_float, { desc = '[D]iagnostic: [E]rror messages show' })
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = '[D]iagnostic: [Q]uickfix list open' })

-- Managers
map('n', '<leader>mm', '<cmd>Mason<cr>', { desc = '[M]anager [M]ason' })
map('n', '<leader>ml', '<cmd>Lazy<cr>', { desc = '[M]anager [L]azy' })
map('n', '<leader>mh', '<cmd>checkhealth<cr>', { desc = '[M]anager check [H]ealth' })
map('n', '<leader>ms', function()
  require('telescope.builtin').colorscheme()
end, { desc = '[M]anager Select [S]cheme' })
