# Minimal PlatformIO Neovim Integration

This directory contains the minimal Lua configuration needed to integrate PlatformIO development into an existing Neovim setup.

## Files Overview

- `init.lua` - Main configuration with file type detection and PlatformIO commands
- `ftplugin/cpp.lua` - Settings for C/C++ files (including .ino files)
- `ftplugin/dosini.lua` - Settings for PlatformIO INI files
- `lsp.lua` - LSP configuration for clangd (C/C++ language server)

## Integration Steps

### 1. Copy Files to Your Neovim Config

Copy the contents of this directory to your Neovim configuration directory:

```bash
# Assuming your Neovim config is at ~/.config/nvim/
cp -r platformio_nvim_minimal/* ~/.config/nvim/
```

### 2. Source the Configuration

Add the following to your main `init.lua`:

```lua
-- PlatformIO integration
require('platformio_nvim_minimal.init')
require('platformio_nvim_minimal.lsp')
```

Or if you prefer to source the files directly:

```lua
-- Source PlatformIO config
vim.cmd('source ~/.config/nvim/platformio_nvim_minimal/init.lua')
vim.cmd('source ~/.config/nvim/platformio_nvim_minimal/lsp.lua')
```

### 3. Install Required Dependencies

Make sure you have the following installed:

- **PlatformIO**: `pip install platformio`
- **clangd**: For C/C++ LSP support
- **Neovim LSP support**: If not already configured

### 4. Key Mappings

The configuration provides these key mappings (using `<leader>` which defaults to `\`):

#### PlatformIO Commands
- `<leader>pb` - Build project (`:PIOBuild`)
- `<leader>pu` - Upload project (`:PIOUpload`)
- `<leader>pm` - Start serial monitor (`:PIOMonitor`)
- `<leader>pc` - Clean project (`:PIOClean`)

#### File Type Specific
- `<leader>as` - Insert Arduino setup() function (in .ino/.cpp files)
- `<leader>al` - Insert Arduino loop() function (in .ino/.cpp files)
- `<leader>ia` - Include Arduino.h (in .ino/.cpp files)
- `<leader>pe` - Insert environment section (in platformio.ini)
- `<leader>pl` - Insert lib_deps section (in platformio.ini)
- `<leader>pe` - Insert ESP32 config (in platformio.ini)
- `<leader>ps` - Insert ESP8266 config (in platformio.ini)

#### LSP (when clangd is attached)
- `gD` - Go to declaration
- `gd` - Go to definition
- `K` - Hover documentation
- `<C-k>` - Signature help
- `<leader>rn` - Rename symbol
- `<leader>ca` - Code actions
- `gr` - Find references
- `<leader>f` - Format code

## Customization

### Change Leader Key
If you use a different leader key, update the key mappings in the files accordingly.

### LSP Configuration
The LSP setup assumes you have basic LSP infrastructure. If you use a different LSP manager (like lsp-zero, mason, etc.), integrate the clangd configuration accordingly.

### File Paths
Update any hardcoded paths in the configuration to match your setup.

## Requirements

- Neovim 0.8+
- PlatformIO Core
- clangd language server
- Basic Neovim LSP configuration

## Troubleshooting

1. **File types not detected**: Ensure the `vim.filetype.add` calls are executed
2. **Commands not found**: Make sure PlatformIO is installed and in PATH
3. **LSP not working**: Verify clangd is installed and LSP is properly configured
4. **Key mappings conflict**: Check for conflicts with existing mappings

## Advanced Usage

For more advanced features, consider:
- Installing additional plugins like `nvim-cmp` for completion
- Adding more board configurations
- Integrating with debugging tools
- Setting up project templates

This minimal setup provides the core functionality needed for PlatformIO development in Neovim.
