-- Filetype-specific for platformio.ini, with config helpers

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'dosini',
  callback = function()
    -- Helpers for PlatformIO config
    vim.keymap.set('i', '<leader>pe', '[env]\nplatform = espressif32\nboard = esp32dev\nframework = arduino\n', { buffer = true, desc = 'Insert ESP32 env' })
    vim.keymap.set(
      'i',
      '<leader>ps',
      '[env]\nplatform = espressif8266\nboard = nodemcuv2\nframework = arduino\n',
      { buffer = true, desc = 'Insert ESP8266 env' }
    )
    vim.keymap.set('i', '<leader>pl', 'lib_deps =\n  # Add libraries here\n', { buffer = true, desc = 'Insert lib_deps section' })
  end,
})
