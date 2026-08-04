-- LSP setup for clangd, tailored for PlatformIO projects

local M = {}

-- Shared server config. `root_markers` (modern API) and `root_dir` (legacy)
-- are added per-branch below.
local server_config = {
  cmd = { 'clangd', '--background-index', '--clang-tidy' }, -- Optimized for embedded
  filetypes = { 'c', 'cpp' }, -- Covers .ino via filetype detection
  settings = {
    clangd = {
      compilationDatabasePath = '.pio/build', -- PlatformIO build dir for accurate indexing
      fallbackFlags = { '-std=c++11' }, -- Common for ESP/Arduino
    },
  },
}

local on_attach = function(client, bufnr)
  -- LSP mappings for embedded dev (legacy nvim-lspconfig path only;
  -- the modern API registers keymaps via an LspAttach autocmd instead)
  local opts = { buffer = bufnr, desc = 'LSP: ' }
  vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, vim.tbl_extend('force', opts, { desc = 'Go to Declaration' }))
  vim.keymap.set('n', 'gd', vim.lsp.buf.definition, vim.tbl_extend('force', opts, { desc = 'Go to Definition' }))
  vim.keymap.set('n', 'K', vim.lsp.buf.hover, vim.tbl_extend('force', opts, { desc = 'Hover Docs' }))
  vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, vim.tbl_extend('force', opts, { desc = 'Signature Help' }))
  vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, vim.tbl_extend('force', opts, { desc = 'Rename Symbol' }))
  vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, vim.tbl_extend('force', opts, { desc = 'Code Actions' }))
  vim.keymap.set('n', 'gr', vim.lsp.buf.references, vim.tbl_extend('force', opts, { desc = 'Find References' }))
  vim.keymap.set('n', '<leader>f', function()
    vim.lsp.buf.format { async = true }
  end, vim.tbl_extend('force', opts, { desc = 'Format Code' }))
end

function M.setup()
  -- Check for clangd
  if vim.fn.executable 'clangd' ~= 1 then
    vim.notify('clangd not found. Install for C/C++ LSP support.', vim.log.levels.WARN)
    return
  end

  if vim.lsp.config then
    -- Neovim 0.11+ / nvim-lspconfig v2+: modern vim.lsp.config API.
    -- Keymaps are registered by the user via an LspAttach autocmd.
    vim.lsp.config(
      'clangd',
      vim.tbl_extend('force', server_config, {
        root_markers = { 'platformio.ini', '.git' },
      })
    )
    vim.lsp.enable 'clangd'
  else
    -- Legacy nvim-lspconfig (pre-v2): lspconfig.clangd.setup
    local lspconfig = require 'lspconfig'
    lspconfig.clangd.setup(vim.tbl_extend('force', server_config, {
      root_dir = lspconfig.util.root_pattern('platformio.ini', '.git'),
      on_attach = on_attach,
    }))
  end
end

return M
