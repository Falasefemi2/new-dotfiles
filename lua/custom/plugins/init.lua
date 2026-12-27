-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See the kickstart.nvim README for more information

-- Explicit plugin manifest with deterministic loading. Individual modules defer
-- expensive setup with first-use, VimEnter, or FileType hooks; the modules
-- themselves load here so their autocmds are registered before startup files
-- emit FileType events.
local plugins = {
  'blood',
  'bufferline',
  'color-terminal',
  'colorizer',
  'dashboard',
  'diff',
  'effect-tsgo',
  'flash',
  'go',
  'grapple',
  'harpoon',
  'http',
  'iron',
  'lualine',
  'latex',
  'markdown-preview',
  'node',
  'noice',
  'pretty-ts-errors',
  'python',
  'render-markdown',
  'search-replace',
  'session',
  'smear-cursor',
  'statuscolumn',
  'tiny-inline-diagnostic',
  'treesitter-context',
  'trouble',
  'ufo',
  'wakatime',
}

local function load_plugins()
  local failures = {}
  for _, name in ipairs(plugins) do
    local ok, err = pcall(require, 'custom.plugins.' .. name)
    if not ok then
      failures[#failures + 1] = { name = name, error = err }
      vim.notify(('Failed to load custom.plugins.%s: %s'):format(name, err), vim.log.levels.ERROR)
    end
  end
  vim.g.custom_plugin_load_failures = failures
  if #failures > 0 then
    vim.notify(('Neovim loaded with %d plugin configuration error(s); run :checkhealth custom'):format(#failures), vim.log.levels.ERROR)
  end
end

load_plugins()
