-- Example spec for users who still manage plugins with lazy.nvim.
-- Requires: 'your-username/pionvim' as the repo.
-- For Neovim's built-in package manager, see README.md instead.

return {
  {
    'your-username/pionvim', -- Replace with your actual GitHub username/repo
    -- Remove 'dir' when using GitHub repo (Lazy will clone it automatically)
    ft = { 'cpp', 'dosini' }, -- Lazy load on filetype (e.g., .ino as cpp, platformio.ini as dosini)
    cmd = { 'PIOBuild', 'PIOUpload', 'PIOMonitor', 'PIOClean', 'PIODBGen' }, -- Lazy load on commands
    config = function()
      require('pionvim').setup_all()
    end,
    dependencies = {
      -- Optional: required for LSP setup; skipped gracefully when missing
      { 'neovim/nvim-lspconfig' },
      -- Optional: Add if using Mason for LSP installation
      { 'williamboman/mason.nvim', optional = true },
      { 'williamboman/mason-lspconfig.nvim', optional = true },
    },
    -- Optional: Conditionally load based on PlatformIO availability
    cond = function()
      return vim.fn.executable 'pio' == 1
    end,
  },
}
