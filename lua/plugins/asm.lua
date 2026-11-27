return {
  -- Tree-sitter
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "asm" } },
  },

  -- LSP
  {
    "neovim/nvim-lspconfig",
    ---@class PluginLspOpts
    opts = {
      servers = {
        asm_lsp = {},
      },
    },
  },
}
