vim.bo.commentstring = "-- %s"
vim.bo.comments = ":--"
vim.bo.expandtab = true
vim.bo.suffixesadd = ".antt"
vim.b.undo_ftplugin = "setlocal commentstring< comments< expandtab< suffixesadd<"

require("util.antt_input").enable(vim.api.nvim_get_current_buf())
