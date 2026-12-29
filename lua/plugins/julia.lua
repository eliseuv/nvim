return {
  -- Extends lazyvim.plugins.extras.lang.julia
  {
    "neovim/nvim-lspconfig",
    dependencies = { "JuliaEditorSupport/julia-vim" },
    opts = {
      servers = {
        -- LanguageServer.jl needs SymbolServer, which does not precompile on Julia 1.13
        julials = { enabled = false },
        -- Installed in ~/.julia/bin by julia-env-update (dotfiles)
        jetls = { mason = false },
      },
    },
  },
}
