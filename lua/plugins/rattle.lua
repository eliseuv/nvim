-- Rattle (.rt), and AnTT (.antt), the proof assistant that its contracts are written in.
-- Rattle has no tree-sitter grammar or language server: see syntax/rattle.vim.

local repo = vim.fs.normalize("~/Projects/forks/rattle")
local grammar = repo .. "/antt/editors/tree-sitter"

local function antt()
  -- The bootstrap's stage 0 leaves a static binary here, so it runs outside the FHS environment.
  local built = repo .. "/rattle/build/cargo/release/antt"
  return vim.fn.executable("antt") == 0 and vim.fn.executable(built) == 1 and built or "antt"
end

return {
  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      vim.filetype.add({ extension = { rt = "rattle", antt = "antt" } })
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").antt = {
            install_info = {
              path = grammar,
              -- Neither the parser nor grammar.json is checked in.
              generate = true,
              generate_from_json = false,
              queries = "queries",
            },
          }
        end,
      })
    end,
    -- Without the checkout, AnTT falls back to syntax/antt.vim.
    opts = { ensure_installed = vim.uv.fs_stat(grammar) and { "antt" } or {} },
  },

  {
    "neovim/nvim-lspconfig",
    ---@class PluginLspOpts
    opts = {
      servers = {
        antt = {
          cmd = { antt(), "lsp" },
          filetypes = { "antt" },
          root_markers = { "antt-project.json" },
          -- The specs and proofs of a Rattle crate have no project file, and the server only
          -- reports that. `bazel run //PACKAGE:NAME.dev` checks those.
          workspace_required = true,
        },
      },
    },
  },

  -- Unicode input, such as `\to` for `→`: ftplugin/antt.lua and ftplugin/rattle.lua turn it on.
  -- Lean's abbreviations have nearly every sign that AnTT's libraries use, and these are the rest,
  -- or shorter names for common ones. They work in Lean files too.
  {
    "Julian/lean.nvim",
    opts = {
      abbreviations = {
        extra = {
          ["_"] = "◌",
          [";"] = "⨾",
          [";;"] = "⨟",
          [".."] = "∙",
          ["lvl"] = "𝓁",
          ["heavyx"] = "✕",
          ["pre="] = "⪯",
        },
      },
    },
  },
}
