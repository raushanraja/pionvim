-- Example integration with Neovim 0.12+ built-in plugin manager (vim.pack).
-- Add to your ~/.config/nvim/init.lua and restart Neovim.

vim.pack.add {
  'https://github.com/raushanraja/pionvim',

  -- Pin a version (requires semver tags, e.g. v1.0.0, on the repo):
  -- { src = 'https://github.com/raushanraja/pionvim', version = vim.version.range('1.0') },

  -- Or pin a branch / tag / commit:
  -- { src = 'https://github.com/raushanraja/pionvim', version = 'main' },
}

-- During init.lua sourcing vim.pack does not source plugin/ files by default,
-- so call setup explicitly. Code is usable directly after add().
require('pionvim').setup_all()

-- Update later with: :packupdate
-- Remove with:        :packdel pionvim
-- Track nvim-pack-lock.json in your config repo to sync machines.
