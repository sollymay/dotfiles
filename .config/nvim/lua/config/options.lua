require("config.remote_clipboard").setup()
-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.opt.pumblend = 0
vim.opt.shiftwidth = 4 -- how many spaces the tab is
vim.opt.tabstop = 4 -- where the tabstop is
vim.opt.splitbelow = true -- split below by default
vim.opt.splitright = true -- opens a split to the right instead of left
vim.opt.clipboard = "unnamed,unnamedplus" -- allows to paste from clipboard
