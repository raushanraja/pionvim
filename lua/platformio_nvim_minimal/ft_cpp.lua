-- Filetype-specific for C/C++ (.ino files), with Arduino/ESP snippets

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'cpp',
  callback = function()
    -- Snippets for embedded dev
    vim.keymap.set('i', '<leader>as', 'void setup() {\n  // Setup code\n}\n', { buffer = true, desc = 'Insert setup() for Arduino' })
    vim.keymap.set('i', '<leader>al', 'void loop() {\n  // Loop code\n}\n', { buffer = true, desc = 'Insert loop() for Arduino' })
    vim.keymap.set('i', '<leader>ia', '#include <Arduino.h>\n', { buffer = true, desc = 'Include Arduino.h' })
    -- Add ESP-specific if needed (e.g., via project detection)
  end,
})
