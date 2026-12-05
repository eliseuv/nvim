-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Disable mouse
vim.opt.mouse = ""

-- Spacing and indentaion
vim.opt.tabstop = 4 -- Number of spaces tabs count for
vim.opt.shiftwidth = 4 -- Size of an indent
vim.opt.wrap = true

-- Preview on split
vim.opt.inccommand = "split"

-- Spelling
vim.opt.spell = true
vim.opt.spelllang = { "en_us" }

-- Python
vim.g.lazyvim_python_lsp = "basedpyright"
