vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Python host lives in a dedicated venv (wilder.nvim and vim-dadbod-completion
-- ship Python remote plugins); no plugin needs the Node, Perl, or Ruby hosts.
vim.g.python3_host_prog = vim.fn.stdpath("data") .. "/python3-venv/bin/python"
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

local lazy = require("lazy")

require("config.mason_tool")

lazy.setup({
  { import = "plugins" },
}, {
  rocks = { enabled = false },
  -- Keep the lockfile per-host (outside the repo) so plugin updates on one
  -- machine don't create git churn/conflicts on the others.
  lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
})
require('options')
-- require('config.dadbod')
require('config.edit_text')
require('config.keymap_utils')
require("config.keymaps")
require("config.highlight_yank")
require("config.format_on_save")
require("config.toggle_eslint")
require("config.rotate_windows")
require("config.resize_windows")
require("config.vertical_help")
require("config.edit_text")
