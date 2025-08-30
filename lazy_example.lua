-- Example Lazy.nvim spec for PlatformIO Neovim Integration
-- Add this to your ~/.config/nvim/lua/plugins.lua or equivalent

return {
  {
    'your-username/platformio_nvim_minimal', -- Replace with your actual GitHub username/repo
    -- Remove 'dir' when using GitHub repo (Lazy will clone it automatically)
    ft = { 'cpp', 'dosini' }, -- Lazy load on filetype (e.g., .ino as cpp, platformio.ini as dosini)
    cmd = { 'PIOBuild', 'PIOUpload', 'PIOMonitor', 'PIOClean' }, -- Lazy load on commands
    config = function()
      require('platformio_nvim_minimal.core').setup()
      require('platformio_nvim_minimal.lsp_setup').setup()
    end,
    dependencies = {
      -- Optional: Add if using Mason for LSP
      { 'williamboman/mason.nvim', optional = true },
      { 'williamboman/mason-lspconfig.nvim', optional = true },
    },
    -- Optional: Conditionally load based on PlatformIO availability
    cond = function()
      return vim.fn.executable 'pio' == 1
    end,
  },
}
