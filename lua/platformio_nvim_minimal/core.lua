-- Core setup for PlatformIO integration: filetype detection and commands

local M = {}

function M.setup()
  -- Check for PlatformIO
  if vim.fn.executable 'pio' ~= 1 then
    vim.notify('PlatformIO not found in PATH. Install with: pip install platformio', vim.log.levels.WARN)
    return
  end

  -- Filetype detection for embedded files
  vim.filetype.add {
    extension = { ino = 'cpp' }, -- Treat .ino as C++ for Arduino/ESP
    filename = { ['platformio.ini'] = 'dosini' }, -- INI for config
  }

  -- Define PlatformIO commands with error handling
  local function safe_run(cmd)
    local ok, err = pcall(vim.cmd, '!' .. cmd)
    if not ok then
      vim.notify('Command failed: ' .. cmd .. ' - ' .. err, vim.log.levels.ERROR)
    end
  end

  vim.api.nvim_create_user_command('PIOBuild', function()
    safe_run 'pio run'
  end, { desc = 'Build PlatformIO project' })
  vim.api.nvim_create_user_command('PIOUpload', function()
    safe_run 'pio run --target upload'
  end, { desc = 'Upload to board' })
  vim.api.nvim_create_user_command('PIOMonitor', function()
    safe_run 'pio device monitor'
  end, { desc = 'Start serial monitor' })
  vim.api.nvim_create_user_command('PIOClean', function()
    safe_run 'pio run --target clean'
  end, { desc = 'Clean build' })

  -- Key mappings (customizable via vim.g.platformio_leader)
  local leader = vim.g.platformio_leader or '<leader>'
  vim.keymap.set('n', leader .. 'pb', ':PIOBuild<CR>', { desc = 'PlatformIO Build' })
  vim.keymap.set('n', leader .. 'pu', ':PIOUpload<CR>', { desc = 'PlatformIO Upload' })
  vim.keymap.set('n', leader .. 'pm', ':PIOMonitor<CR>', { desc = 'PlatformIO Monitor' })
  vim.keymap.set('n', leader .. 'pc', ':PIOClean<CR>', { desc = 'PlatformIO Clean' })
end

return M
