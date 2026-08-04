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

-- Update later:     vim.pack.update({ 'pionvim' }, { force = true })   (0.12.x)
--                   :packupdate pionvim                                (0.13+)
-- Remove:           vim.pack.del({ 'pionvim' })                        (0.12.x)
--                   :packdel pionvim                                   (0.13+)
-- Track nvim-pack-lock.json in your config repo to sync machines.
