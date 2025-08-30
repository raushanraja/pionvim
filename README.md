# Mi## Files Overview

- `lua/platformio_nvim_minimal/core.lua` - Core setup with filetype detection and PlatformIO commands
- `lua/platformio_nvim_minimal/lsp_setup.lua` - LSP configuration for clangd
- `lua/platformio_nvim_minimal/ft_cpp.lua` - Filetype-specific settings for C/C++ (.ino files)
- `lua/platformio_nvim_minimal/ft_dosini.lua` - Filetype-specific settings for platformio.ini
- `lazy_example.lua` - Example Lazy plugin spec
- `.stylua.toml` - Lua code formatting configuration
- `.github/workflows/stylua.yml` - GitHub Actions workflow for code formatting checks
- `LICENSE` - MIT license
- `.gitignore` - Git ignore rules
- `LICENSE` - MIT license
- `.gitignore` - Git ignore ruleslatformIO Neovim Integration

This directory contains the minimal Lua configuration needed to integrate PlatformIO development into an existing Neovim setup, now compatible with [Lazy.nvim](https://github.com/folke/lazy.nvim) for lazy loading and modular management.

## Files Overview

- `lua/platformio_nvim_minimal/core.lua` - Core setup with filetype detection and PlatformIO commands
- `lua/platformio_nvim_minimal/lsp_setup.lua` - LSP configuration for clangd
- `lua/platformio_nvim_minimal/ft_cpp.lua` - Filetype-specific settings for C/C++ (.ino files)
- `lua/platformio_nvim_minimal/ft_dosini.lua` - Filetype-specific settings for platformio.ini
- `lazy_example.lua` - Example Lazy.nvim plugin spec

## Integration Steps

### Option 1: Lazy.nvim Integration (Recommended)

1. **Copy Files to Your Neovim Config** (for local development):
   ```bash
   cp -r platformio_nvim_minimal/* ~/.config/nvim/
   ```

2. **Add to Lazy Config**:
   Add the spec from `lazy_example.lua` to your `~/.config/nvim/lua/plugins.lua`:
   ```lua
   return {
     {
       "your-username/platformio_nvim_minimal",  -- Replace with your actual GitHub username/repo
       -- Remove 'dir' when using GitHub repo (Lazy will clone it automatically)
       ft = { "cpp", "dosini" },
       cmd = { "PIOBuild", "PIOUpload", "PIOMonitor", "PIOClean", "PIODBGen" },
       config = function()
         require("platformio_nvim_minimal.core").setup()
         require("platformio_nvim_minimal.lsp_setup").setup()
       end,
       dependencies = {
         { "williamboman/mason.nvim", optional = true },
         { "williamboman/mason-lspconfig.nvim", optional = true },
       },
       cond = function()
         return vim.fn.executable("pio") == 1
       end,
     },
   }
   ```

3. **Sync Lazy**:
   Run `:Lazy sync` in Neovim to install and load the plugin.

#### Hosting on GitHub

To share this plugin on GitHub:

1. **Create a GitHub Repository**:
   ```bash
   # Initialize git repo
   cd pio_setup/config/platformio_nvim_minimal
   git init
   git add .
   git commit -m "Initial commit: PlatformIO Neovim integration"
   
   # Create GitHub repo and push
   # Replace 'your-username' with your actual GitHub username
   git remote add origin https://github.com/your-username/platformio_nvim_minimal.git
   git push -u origin main
   ```

2. **Update Lazy Spec for GitHub**:
   Users would then use your GitHub repo in their Lazy config:
   ```lua
   return {
     {
       "your-username/platformio_nvim_minimal",  -- Your GitHub repo
       ft = { "cpp", "dosini" },
       cmd = { "PIOBuild", "PIOUpload", "PIOMonitor", "PIOClean", "PIODBGen" },
       config = function()
         require("platformio_nvim_minimal.core").setup()
         require("platformio_nvim_minimal.lsp_setup").setup()
       end,
       dependencies = {
         { "williamboman/mason.nvim", optional = true },
         { "williamboman/mason-lspconfig.nvim", optional = true },
       },
       cond = function()
         return vim.fn.executable("pio") == 1
       end,
     },
   }
   ```

3. **Add GitHub Release** (Optional):
   Create a GitHub release for versioned releases:
   ```bash
   git tag v1.0.0
   git push origin v1.0.0
   ```
   Then users can pin to specific versions: `"your-username/platformio_nvim_minimal@v1.0.0"`

### Option 2: Manual Integration (Without Lazy)

If you prefer not to use Lazy, you can source the modules manually:

```lua
-- In your init.lua
require('platformio_nvim_minimal.core').setup()
require('platformio_nvim_minimal.lsp_setup').setup()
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
- `<leader>pd` - Generate compile_commands.json (`:PIODBGen`)

## Clangd Integration

This plugin provides enhanced clangd support for PlatformIO projects:

### Compile Commands Generation
- **Command**: `:PIODBGen` or `<leader>pd`
- **Purpose**: Generates `compile_commands.json` using `pio run -t compiledb`
- **Usage**: Run this command in your PlatformIO project root to create the compile commands file needed for clangd LSP to understand your project's build configuration.

### Automatic .clangd File Creation
- **Feature**: Automatically creates a `.clangd` configuration file in PlatformIO project roots if it doesn't exist.
- **Configuration**: Suppresses common warnings and errors for embedded development (ESP32, Arduino, etc.).
- **Customization**: Disable this feature by setting `vim.g.platformio_auto_clangd = false` in your Neovim config.
- **Default**: Enabled by default.

The `.clangd` file includes:
- Suppressed diagnostics for common C++ warnings
- Disabled clang-tidy checks
- Removed problematic compile flags for embedded platforms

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
If you use a different leader key, set it before loading the plugin:

```lua
-- In your init.lua or before the Lazy spec
vim.g.platformio_leader = "<space>"  -- Change to your preferred leader
```

### Disable Auto .clangd Creation
To disable automatic creation of `.clangd` files in PlatformIO projects:

```lua
-- In your init.lua or before the Lazy spec
vim.g.platformio_auto_clangd = false  -- Disable auto .clangd creation
```

### LSP Configuration
The LSP setup assumes you have basic LSP infrastructure. If you use a different LSP manager (like lsp-zero, mason, etc.), integrate the clangd configuration accordingly.

### File Paths
Update any hardcoded paths in the configuration to match your setup.

## Requirements

- Neovim 0.8+
- PlatformIO Core
- clangd language server
- Lazy.nvim plugin manager (for lazy loading)
- Basic Neovim LSP configuration (optional, but recommended)

## Troubleshooting

1. **File types not detected**: Ensure the `vim.filetype.add` calls are executed in `core.lua`
2. **Commands not found**: Make sure PlatformIO is installed and in PATH
3. **LSP not working**: Verify clangd is installed and LSP is properly configured in `lsp_setup.lua`. Run `:PIODBGen` to generate `compile_commands.json` if needed.
4. **.clangd file not created**: Check if `vim.g.platformio_auto_clangd` is not set to `false`. Ensure write permissions in the project directory.
5. **Key mappings conflict**: Check for conflicts with existing mappings; customize via `vim.g.platformio_leader`
6. **Lazy loading issues**: Ensure the Lazy spec is correctly added and `:Lazy sync` has been run

## Code Formatting

This project uses [Stylua](https://github.com/JohnnyMorganz/Stylua) for Lua code formatting. The configuration is defined in `.stylua.toml`:

- **Column width**: 160 characters
- **Indentation**: 2 spaces
- **Line endings**: Unix
- **Quote style**: Auto-prefer single quotes
- **Call parentheses**: None

### Formatting Commands

To format the code locally:
```bash
# Install stylua (if not already installed)
cargo install stylua

# Format all Lua files
stylua lua/

# Check formatting without modifying files
stylua --check lua/
```

The GitHub Actions workflow will automatically check formatting on pull requests.

## Contributing

Contributions are welcome! Please feel free to submit issues and pull requests on GitHub.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
