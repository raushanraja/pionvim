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
  vim.api.nvim_create_user_command('PIODBGen', function()
    safe_run 'pio run --target compiledb'
    vim.notify('compile_commands.json generated (for clangd)', vim.log.levels.INFO)
  end, { desc = 'Generate compile_commands.json for clangd' })

  -- Key mappings (customizable via vim.g.platformio_leader)
  local leader = vim.g.platformio_leader or '<leader>'
  vim.keymap.set('n', leader .. 'pb', ':PIOBuild<CR>', { desc = 'PlatformIO Build' })
  vim.keymap.set('n', leader .. 'pu', ':PIOUpload<CR>', { desc = 'PlatformIO Upload' })
  vim.keymap.set('n', leader .. 'pm', ':PIOMonitor<CR>', { desc = 'PlatformIO Monitor' })
  vim.keymap.set('n', leader .. 'pc', ':PIOClean<CR>', { desc = 'PlatformIO Clean' })
  vim.keymap.set('n', leader .. 'pd', ':PIODBGen<CR>', { desc = 'PlatformIO Generate compile_commands.json' })

  -- Auto-create .clangd file (configurable via vim.g.platformio_auto_clangd, default: true)
  local auto_clangd = vim.g.platformio_auto_clangd
  if auto_clangd == nil or auto_clangd then
    local clangd_content = [[
Diagnostics:
  Suppress:
    # Common C++ warnings
    - "unused-parameter"
    - "unused-variable"
    - "unused-but-set-variable"
    - "unused-function"
    - "deprecated-declarations"
    - "sign-compare"
    - "enum-conversion"
    - "implicit-int-conversion"
    - "shorten-64-to-32"

    # Lambda and template issues
    - "typecheck_nonviable_condition"        # Your main lambda issue
    - "no-viable-conversion"
    - "ovl_no_viable_member_function_in_call"
    - "ovl_no_matching_member_function_call"

    # ESP32/Arduino compiler-specific
    - "drv_unknown_argument_with_suggestion"
    - "drv_unknown_argument"
    - "unknown-warning-option"
    - "ignored-optimization-argument"

    # Header and include issues
    - "pp_file_not_found"                    # Missing ESP32 headers
    - "pp_including_mainfile_in_preamble"
    - "include_next_outside_header"
    - "pragma_include_instead_of_import"

    # Arduino/FreeRTOS specific
    - "macro-redefined"
    - "builtin-macro-redefined"
    - "gnu-designator"
    - "c99-designator"
    - "gnu-zero-variadic-macro-arguments"

    # Type conversion warnings common in embedded
    - "conversion"
    - "float-conversion"
    - "double-promotion"
    - "format-nonliteral"
    - "format-security"

  ClangTidy:
    Remove: "*"                              # Disable all clang-tidy
    Add: []



  UnusedIncludes: None                       # Don't complain about includes


CompileFlags:
  Remove:
    - "-mlongcalls"
    - "-fno-tree-switch-conversion"
    - "-fstrict-volatile-bitfields"
]]

    vim.api.nvim_create_autocmd('BufEnter', {
      callback = function()
        local pio_ini = vim.fn.findfile('platformio.ini', vim.fn.getcwd() .. ';')
        if pio_ini ~= '' then
          local project_dir = vim.fn.fnamemodify(pio_ini, ':h')
          local clangd_file = project_dir .. '/.clangd'
          if vim.fn.filereadable(clangd_file) == 0 then
            local success = vim.fn.writefile(vim.split(clangd_content, '\n'), clangd_file)
            if success == 0 then
              vim.notify('.clangd file created in ' .. project_dir, vim.log.levels.INFO)
            else
              vim.notify('Failed to create .clangd file in ' .. project_dir, vim.log.levels.ERROR)
            end
          end
        end
      end,
    })
  end
end

function M.setup_lsp()
  require('pionvim.lsp').setup()
end

function M.setup_all()
  M.setup()
  if pcall(require, 'lspconfig') then
    M.setup_lsp()
  end
end

return M
