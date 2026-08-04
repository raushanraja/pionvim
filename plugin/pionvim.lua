-- Auto-setup for Neovim's built-in package manager (native packages).
-- Sourced automatically on startup when installed in pack/*/start/.
-- Disable with: vim.g.pionvim_auto_setup = false

if vim.g.pionvim_auto_setup ~= false then
  local ok, err = pcall(require('pionvim').setup_all)
  if not ok then
    vim.notify('pionvim: setup failed: ' .. err, vim.log.levels.ERROR)
  end
end
