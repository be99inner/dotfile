-- Bootstrap lazy.nvim when this dotfile is installed on a fresh machine.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

local lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json"

-- Load core config before plugins so plugin specs can read global defaults.
require("config.options")
require("config.notifications")
require("config.bigfile")
require("config.languages")
require("config.keymaps")
require("config.autocmds")

-- Plugin specs live in lua/plugins/*.lua and are imported as one module group.
require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  lockfile = lockfile,
  -- Missing plugins are cloned on startup; lazy checks out the commits pinned in the lockfile.
  install = {
    missing = true,
    colorscheme = { "habamax" },
  },
  checker = { enabled = true, notify = false },
  change_detection = { notify = false },
  performance = {
    cache = { enabled = true },
    -- Disable built-in plugins that are unused here to reduce startup work.
    rtp = {
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
