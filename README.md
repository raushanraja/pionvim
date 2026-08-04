# pionvim — PlatformIO Neovim Integration

A minimal Neovim plugin for [PlatformIO](https://platformio.org/) development
(Arduino, ESP32, ESP8266, ...). It is designed around Neovim's **built-in
plugin manager** (`vim.pack`, Neovim 0.12+) and classic native packages
(Neovim 0.8+), and remains compatible with
[lazy.nvim](https://github.com/folke/lazy.nvim).

## Features

- `:PIOBuild`, `:PIOUpload`, `:PIOMonitor`, `:PIOClean`, `:PIODBGen` user commands
- Filetype detection: `.ino` → `cpp`, `platformio.ini` → `dosini`
- Insert-mode snippets for Arduino/ESP code and `platformio.ini` configuration
- clangd LSP configuration tuned for embedded projects
- Automatic `.clangd` file creation in PlatformIO project roots

## Table of Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Usage](#usage)
- [Clangd Integration](#clangd-integration)
- [Configuration](#configuration)
- [Project Structure](#project-structure)
- [Development](#development)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## Requirements

| Dependency      | Version            | Notes                                        |
| --------------- | ------------------ | -------------------------------------------- |
| Neovim          | 0.8+               | Uses `vim.filetype.add` and `vim.keymap.set` |
| Neovim `vim.pack` | 0.12+            | Only for the built-in plugin manager (Option 1) |
| PlatformIO Core | latest (any recent)| `pip install platformio`; must be in `$PATH` |
| clangd          | any recent         | Only required for LSP support                |
| nvim-lspconfig  | latest             | Only required for LSP support                |

## Installation

### Option 1: Built-in Plugin Manager `vim.pack` (Recommended, Neovim 0.12+)

Neovim 0.12 ships a built-in plugin manager ([`vim.pack`](https://neovim.io/doc/user/pack/#vim.pack),
still experimental but stable for daily use). Add the plugin to your
`init.lua` — see also [examples/vim_pack.lua](examples/vim_pack.lua):

```lua
vim.pack.add({
  'https://github.com/raushanraja/pionvim',
})

-- During init.lua sourcing vim.pack does not source plugin/ files by
-- default, so call setup explicitly. Code is usable directly after add().
require('pionvim').setup_all()
```

Restart Neovim (or run `:restart`) to install. Plugin management:

- Update all plugins: `:packupdate` (Neovim 0.13+/nightly) or
  `:lua vim.pack.update()` on 0.12.x (add `{ force = true }` to skip the
  confirmation buffer)
- Update only this plugin: `:packupdate pionvim` or
  `:lua vim.pack.update({ 'pionvim' }, { force = true })`
- Remove it from disk: `:packdel pionvim` or `:lua vim.pack.del({ 'pionvim' })`
- Check for pending updates: `vim.pack.get()`

To pin a version, the repo must publish semver tags (e.g. `v1.0.0`):

```lua
vim.pack.add({
  { src = 'https://github.com/raushanraja/pionvim', version = vim.version.range('1.0') },
})
```

The managed plugins are stored under `site/pack/core/opt/` in the data
directory, with the state tracked in `nvim-pack-lock.json`. Commit that
lockfile in your config repository to synchronize plugin revisions across
machines (see [vim.pack docs](https://neovim.io/doc/user/pack/#vim.pack-examples)).

### Option 2: Classic Native Packages (Neovim 0.8+)

Clone into `pack/*/start/` so the plugin loads automatically on startup:

```bash
# Linux / macOS (standard data directory)
git clone <this-repo-url> ~/.local/share/nvim/site/pack/vendor/start/pionvim

# Windows (PowerShell)
# git clone <this-repo-url> $env:LOCALAPPDATA\nvim\pack\vendor\start\pionvim
```

The `plugin/pionvim.lua` script runs automatically and calls
`require('pionvim').setup_all()`. If `pio` is not installed, setup is skipped
with a warning instead of erroring.

To load the plugin on demand instead, clone into `pack/*/opt/` and enable it
from your config:

```lua
-- init.lua
vim.cmd 'packadd pionvim'
```

### Option 3: Manual Setup

```lua
-- In your init.lua
require('pionvim').setup()      -- commands, filetype detection, keymaps
require('pionvim').setup_lsp()  -- clangd LSP

-- or both at once:
-- require('pionvim').setup_all()
```

`setup_lsp()` uses the modern `vim.lsp.config` / `vim.lsp.enable` API on
Neovim 0.11+ with nvim-lspconfig v2, and falls back to the legacy
`lspconfig.clangd.setup` on older versions. On the modern path, LSP keymaps
are not registered by the plugin — add them via an `LspAttach` autocmd.

### Option 4: lazy.nvim

See [examples/lazy.lua](examples/lazy.lua) for a spec you can drop into your
lazy plugin configuration.

## Usage

### Commands

| Command       | Action                                              |
| ------------- | --------------------------------------------------- |
| `:PIOBuild`   | `pio run`                                           |
| `:PIOUpload`  | `pio run --target upload`                           |
| `:PIOMonitor` | `pio device monitor`                                |
| `:PIOClean`   | `pio run --target clean`                            |
| `:PIODBGen`   | `pio run --target compiledb` (generates `compile_commands.json`) |

### Key Mappings

The leader prefix defaults to `\` (or whatever `vim.g.platformio_leader` is
set to; see [Configuration](#configuration)).

#### PlatformIO Commands (Normal Mode)

| Mapping       | Action                                      |
| ------------- | ------------------------------------------- |
| `<leader>pb`  | Build the project (`:PIOBuild`)             |
| `<leader>pu`  | Upload to the board (`:PIOUpload`)          |
| `<leader>pm`  | Open the serial monitor (`:PIOMonitor`)     |
| `<leader>pc`  | Clean the build (`:PIOClean`)               |
| `<leader>pd`  | Generate `compile_commands.json` (`:PIODBGen`) |

#### Arduino / C++ Snippets (Insert Mode, `cpp` Buffers)

| Mapping       | Action                          |
| ------------- | ------------------------------- |
| `<leader>as`  | Insert a `void setup()` block   |
| `<leader>al`  | Insert a `void loop()` block    |
| `<leader>ia`  | Insert `#include <Arduino.h>`   |

#### `platformio.ini` Snippets (Insert Mode, `dosini` Buffers)

| Mapping       | Action                                 |
| ------------- | -------------------------------------- |
| `<leader>pe`  | Insert an ESP32 `[env]` section        |
| `<leader>ps`  | Insert an ESP8266 `[env]` section      |
| `<leader>pl`  | Insert a `lib_deps` section            |

#### LSP Mappings (Normal Mode, When clangd Is Attached)

| Mapping         | Action                |
| --------------- | --------------------- |
| `gD`            | Go to declaration     |
| `gd`            | Go to definition      |
| `K`             | Hover documentation   |
| `<C-k>`         | Signature help        |
| `<leader>rn`    | Rename symbol         |
| `<leader>ca`    | Code actions          |
| `gr`            | Find references       |
| `<leader>f`     | Format buffer         |

## Clangd Integration

### Compile Commands Generation

`:PIODBGen` (or `<leader>pd`) runs `pio run -t compiledb` to generate
`compile_commands.json` in the project root. clangd needs this file to
understand the project's build configuration, so run it once in any new
PlatformIO project before starting LSP features.

### Automatic `.clangd` File Creation

When you enter a buffer inside a PlatformIO project root (a directory
containing `platformio.ini`), the plugin creates a `.clangd` file if it does
not already exist. It suppresses common embedded C++ diagnostics
(unused variables, ESP32/Arduino-specific warnings, missing headers) and
removes incompatible compile flags.

The reference template lives in [templates/.clangd](templates/.clangd) and is
also embedded in `lua/pionvim/init.lua`; keep the two in sync when editing.

Disable this feature with `vim.g.platformio_auto_clangd = false`.

## Configuration

| Variable                        | Default     | Description                                        |
| ------------------------------- | ----------- | -------------------------------------------------- |
| `vim.g.platformio_leader`       | `<leader>`  | Leader prefix for all key mappings                 |
| `vim.g.platformio_auto_clangd`  | `true`      | Auto-create `.clangd` in PlatformIO project roots  |
| `vim.g.pionvim_auto_setup`      | `true`      | Auto-setup when installed as a native `start` package |

Set these **before** the plugin loads:

```lua
vim.g.platformio_leader = '<space>'          -- change the leader prefix
vim.g.platformio_auto_clangd = false         -- disable .clangd auto-creation
vim.g.pionvim_auto_setup = false             -- disable auto-setup; call setup_all() manually
```

## Project Structure

```
.
├── .github/workflows/stylua.yml  CI: Lua formatting check
├── .gitignore
├── .stylua.toml                  Stylua configuration
├── LICENSE
├── Makefile                      Development tasks: `make fmt`, `make check`
├── README.md
├── examples/
│   ├── lazy.lua                  Example lazy.nvim plugin spec
│   └── vim_pack.lua              Example vim.pack (built-in) integration
├── ftplugin/
│   ├── cpp.lua                   Auto-loaded for cpp/.ino buffers (snippets)
│   └── dosini.lua                Auto-loaded for platformio.ini buffers (snippets)
├── lua/pionvim/
│   ├── init.lua                  Entry point: setup(), setup_lsp(), setup_all()
│   └── lsp.lua                   clangd LSP configuration
├── plugin/
│   └── pionvim.lua               Auto-setup for native packages (start/)
└── templates/
    └── .clangd                   Reference .clangd template
```

## Development

### Formatting

Lua code is formatted with [Stylua](https://github.com/JohnnyMorganz/Stylua)
(configuration in `.stylua.toml`). CI pins Stylua `0.20.0`; install the same
version locally for reproducible results.

```bash
# Install stylua 0.20.0 (if not already installed)
cargo install stylua --version 0.20.0

# Format all Lua files
make fmt

# Check formatting without modifying files
make check
```

### Smoke Test

```bash
nvim --headless -u NONE --cmd "set rtp+=$PWD" -c "lua require('pionvim').setup_all()" -c 'q!'
```

## Troubleshooting

1. **File types not detected** — make sure `require('pionvim').setup()` ran;
   the `vim.filetype.add` calls live in `lua/pionvim/init.lua`.
2. **Commands not found** — ensure PlatformIO is installed and in `$PATH`.
3. **LSP not working** — verify that clangd and nvim-lspconfig are installed,
   then run `:PIODBGen` to generate `compile_commands.json`.
4. **`.clangd` file not created** — check that `vim.g.platformio_auto_clangd`
   is not `false`, and that the project directory is writable.
5. **Key mapping conflicts** — customize the leader prefix with
   `vim.g.platformio_leader`.
6. **`vim.pack` plugin not installed** — confirm Neovim 0.12+, restart after
   editing `vim.pack.add()`, and run `:packupdate` to sync.
7. **Native package not loading** — confirm the clone is in `pack/*/start/`
   (auto-load) or that `packadd pionvim` runs for `pack/*/opt/`.

## Contributing

Contributions are welcome! Please feel free to submit issues and pull requests.

## License

MIT — see [LICENSE](LICENSE).
