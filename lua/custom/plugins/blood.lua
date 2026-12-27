-- blood.lua
-- Blood language support: LSP (`blood lsp`), Tree-sitter parser, highlighting and folds.
-- Runtime files (ftdetect, ftplugin, indent, lua/blood, queries/blood) live in
-- stdpath('data')/blood-nvim, installed from github.com/anomalyco/blood/editors/nvim.

local rtp = vim.fs.joinpath(vim.fn.stdpath('data'), 'blood-nvim')
if vim.fn.isdirectory(rtp) == 1 and not vim.tbl_contains(vim.opt.runtimepath:get(), rtp) then
  vim.opt.runtimepath:append(rtp)
end

local group = vim.api.nvim_create_augroup('blood', { clear = true })

-- Register the parser with nvim-treesitter (main branch). Re-register on TSUpdate
-- because updates reload nvim-treesitter.parsers.
local function register_parser()
  local ok, parsers = pcall(require, 'nvim-treesitter.parsers')
  if not ok then return end
  parsers.blood = {
    install_info = { url = 'https://github.com/anomalyco/tree-sitter-blood' },
  }
end

register_parser()
vim.api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'TSUpdate',
  callback = register_parser,
})

vim.lsp.config('blood', {
  cmd = { 'blood', 'lsp' },
  filetypes = { 'blood' },
  root_dir = function(bufnr, on_dir)
    local name = vim.api.nvim_buf_get_name(bufnr)
    local root = vim.fs.root(name, 'workspace.blood')
      or vim.fs.root(name, 'package.blood')
      or vim.fs.root(name, '.git')
    if root then on_dir(root) end
  end,
})
vim.lsp.enable('blood')

local function attach_treesitter(buf)
  if not pcall(vim.treesitter.start, buf, 'blood') then return end
  local win = vim.fn.bufwinid(buf)
  if win == -1 then return end
  vim.wo[win].foldmethod = 'expr'
  vim.wo[win].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  vim.wo[win].foldlevel = 99 -- open until you close them
end

vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'blood',
  callback = function(args)
    local ok, ts = pcall(require, 'nvim-treesitter')
    if not ok then return end
    if vim.tbl_contains(ts.get_installed('parsers'), 'blood') then
      attach_treesitter(args.buf)
      return
    end
    -- Auto-install the parser on first Blood buffer, then attach.
    pcall(function()
      local res = ts.install('blood')
      if res and type(res.await) == 'function' then
        res:await(function()
          if vim.api.nvim_buf_is_valid(args.buf) then attach_treesitter(args.buf) end
        end)
      end
    end)
  end,
})
