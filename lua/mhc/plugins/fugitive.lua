return {
  'tpope/vim-fugitive',
  config = function()
    local map = vim.keymap.set

    local function resolve_conflict(choice)
      if choice ~= 'left' and choice ~= 'right' and choice ~= 'both' then
        vim.notify('Invalid conflict resolution choice: ' .. tostring(choice), vim.log.levels.ERROR)
        return
      end
      if not vim.bo.modifiable then
        vim.notify('Buffer is not modifiable', vim.log.levels.WARN)
        return
      end

      local cur = vim.api.nvim_win_get_cursor(0)[1]
      local total = vim.api.nvim_buf_line_count(0)
      local lines = vim.api.nvim_buf_get_lines(0, 0, total, false)

      local start_line
      for l = cur, 1, -1 do
        if lines[l]:match '^<<<<<<<' then
          start_line = l
          break
        end
        if l < cur and lines[l]:match '^>>>>>>>' then
          break
        end
      end
      if not start_line then
        vim.notify('No conflict block under cursor', vim.log.levels.WARN)
        return
      end

      local base_line, sep_line, end_line
      for l = start_line + 1, total do
        local text = lines[l]
        if not sep_line and not base_line and text:match '^|||||||' then
          base_line = l
        elseif not sep_line and text:match '^=======' then
          sep_line = l
        elseif sep_line and text:match '^>>>>>>>' then
          end_line = l
          break
        end
      end
      if not sep_line or not end_line then
        vim.notify('Incomplete conflict markers', vim.log.levels.WARN)
        return
      end

      local left_end = (base_line or sep_line) - 1
      local replacement = {}
      if choice == 'left' or choice == 'both' then
        for l = start_line + 1, left_end do
          table.insert(replacement, lines[l])
        end
      end
      if choice == 'right' or choice == 'both' then
        for l = sep_line + 1, end_line - 1 do
          table.insert(replacement, lines[l])
        end
      end

      vim.api.nvim_buf_set_lines(0, start_line - 1, end_line, false, replacement)
      local new_total = vim.api.nvim_buf_line_count(0)
      vim.api.nvim_win_set_cursor(0, { math.min(start_line, new_total), 0 })
      if vim.wo.diff then
        vim.cmd 'diffupdate'
      end
    end

    map('n', '<leader>hm', '<cmd>Gvdiffsplit!<CR>', { desc = '[M]erge 3-way split' })
    map('n', '<leader>hh', function()
      resolve_conflict 'left'
    end, { desc = 'Choose Left (//2) [h]' })
    map('n', '<leader>hl', function()
      resolve_conflict 'right'
    end, { desc = 'Choose Right (//3) [l]' })
    map('n', '<leader>ha', function()
      resolve_conflict 'both'
    end, { desc = 'Choose Both ([a]ll)' })
    map('n', '<leader>hw', '<cmd>Gwrite<CR>', { desc = '[W]rite & stage' })
  end,
  -- Commands reference:
  --
  -- :Git / :G             → interactive status buffer (stage/unstage/commit files)
  --   inside status buffer:
  --     s                 → stage file/hunk under cursor
  --     u                 → unstage file/hunk under cursor
  --     =                 → toggle inline diff for file under cursor
  --     cc                → commit staged changes (opens commit message buffer)
  --     ca                → amend last commit
  --     X                 → discard changes under cursor
  --     dd                → :Gdiffsplit on file under cursor
  --
  -- :Gdiffsplit           → diff current file vs index (staged), side by side
  -- :Gdiffsplit HEAD      → diff current file vs last commit
  -- :Gdiffsplit HEAD~     → diff current file vs commit before last
  --   (equivalent to gitsigns: <leader>hd and <leader>hD)
  --
  -- :Git blame            → full blame split; press Enter on a line to jump to that commit
  --   (equivalent to gitsigns: <leader>hb)
  --
  -- :Git log              → browse commit history
  -- :Git log --follow %   → history of current file
  --   (equivalent to telescope: <leader>fc)
  --
  -- :GBrowse              → open current file/line on GitHub or GitLab in browser
  --
  -- :Git push             → push (any git subcommand works after :Git)
  -- :Git pull
  -- :Git rebase -i HEAD~3
}
