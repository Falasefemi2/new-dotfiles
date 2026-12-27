local M = {}

local function executable(name, required)
  if vim.fn.executable(name) == 1 then
    vim.health.ok(('Found executable: %s'):format(name))
  elseif required then
    vim.health.error(('Missing required executable: %s'):format(name))
  else
    vim.health.warn(('Optional executable not found: %s'):format(name))
  end
end

function M.check()
  vim.health.start 'custom Neovim configuration'

  if vim.g.custom_plugin_load_failures and #vim.g.custom_plugin_load_failures > 0 then
    for _, failure in ipairs(vim.g.custom_plugin_load_failures) do
      vim.health.error(('Plugin config %s failed: %s'):format(failure.name, failure.error))
    end
  else
    vim.health.ok 'All custom plugin configuration modules loaded successfully'
  end

  vim.health.start 'Core tools'
  executable('git', true)
  for _, name in ipairs { 'rg', 'make' } do executable(name, false) end

  vim.health.start 'Language and workflow tools'
  for _, name in ipairs { 'node', 'npm', 'python', 'go', 'curl' } do executable(name, false) end

  vim.health.start 'Optional formatters, linters, and LaTeX tools'
  for _, name in ipairs { 'stylua', 'prettier', 'eslint_d', 'golangci-lint', 'latexmk', 'tectonic' } do executable(name, false) end
end

return M
