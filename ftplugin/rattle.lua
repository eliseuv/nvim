vim.bo.commentstring = "// %s"
vim.bo.comments = "s0:/*!,ex:*/,s1:/*,mb:*,ex:*/,:///,://!,://"
vim.bo.expandtab = true
vim.bo.suffixesadd = ".rt"
vim.b.undo_ftplugin = "setlocal commentstring< comments< expandtab< suffixesadd<"

require("util.antt_input").enable_in_clauses(vim.api.nvim_get_current_buf())
