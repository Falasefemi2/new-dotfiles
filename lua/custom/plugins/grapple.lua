-- grapple.lua
-- Persistent, unlimited per-project bookmarks. Grapple is intentionally kept
-- separate from Harpoon: Harpoon is the small four-file hot list, while these
-- marks are the longer-lived project index. Setup is deferred until a mark is
-- used.
vim.pack.add { 'https://github.com/cbochs/grapple.nvim' }

local grapple
local function get_grapple()
  if grapple then return grapple end
  grapple = require 'grapple'
  grapple.setup { scope = 'git' }
  return grapple
end

local function grapple_command(command)
  return function()
    get_grapple()
    vim.cmd('Grapple ' .. command)
  end
end

-- <leader>m = [M]arks
vim.keymap.set('n', '<leader>mt', grapple_command 'toggle', { desc = '[M]ark: [T]oggle project bookmark' })
vim.keymap.set('n', '<leader>mT', grapple_command 'toggle_tags', { desc = '[M]ark: open project bookmarks' })
vim.keymap.set('n', '<leader>m]', grapple_command 'cycle_tags next', { desc = '[M]ark: next project bookmark' })
vim.keymap.set('n', '<leader>m[', grapple_command 'cycle_tags prev', { desc = '[M]ark: previous project bookmark' })
