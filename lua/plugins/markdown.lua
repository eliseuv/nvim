-- otter mirrors each injected chunk at column 0 of its row, and a later chunk on
-- the same row overwrites the earlier one. That suits fenced blocks but breaks
-- inline `$…$` math: LSP positions land on the wrong column and only the last
-- equation of a line survives. This pads mid-line typst chunks to their real
-- column and joins chunks sharing a row, so the hidden buffer is column-exact
-- and no offset translation is needed.
-- NOTE: overrides an otter internal (keeper.extract_code_chunks); re-check this
-- if otter changes how it builds the hidden buffer.
local function patch_otter_inline_chunks()
  local keeper = require("otter.keeper")
  local extract = keeper.extract_code_chunks
  keeper.extract_code_chunks = function(...)
    local all_chunks = extract(...)
    local chunks = all_chunks.typst
    if not chunks then
      return all_chunks
    end
    local joined = {}
    for _, chunk in ipairs(chunks) do
      local start_row, start_col = chunk.range.from[1], chunk.range.from[2]
      local previous = joined[#joined]
      if chunk.leading_offset ~= 0 or #chunk.text == 0 then
        table.insert(joined, chunk)
      elseif previous and previous.leading_offset == 0 and previous.range.to[1] == start_row and #previous.text > 0 then
        local last_line = previous.text[#previous.text]
        previous.text[#previous.text] = last_line
          .. string.rep(" ", math.max(start_col - #last_line, 0))
          .. chunk.text[1]
        vim.list_extend(previous.text, chunk.text, 2)
        previous.range.to = chunk.range.to
      else
        chunk.text[1] = string.rep(" ", start_col) .. chunk.text[1]
        table.insert(joined, chunk)
      end
    end
    all_chunks.typst = joined
    return all_chunks
  end
end

return {
  -- Disable in favor of peek.nvim (markdown-preview needs yarn/node; peek.nvim
  -- only needs deno).
  { "iamcco/markdown-preview.nvim", enabled = false },

  -- Preview
  {
    "toppair/peek.nvim",
    ft = "markdown",
    build = "deno task --quiet build:fast",
    keys = {
      {
        "<leader>cp",
        function()
          local peek = require("peek")
          if peek.is_open() then
            peek.close()
          else
            peek.open()
          end
        end,
        ft = "markdown",
        desc = "Markdown Preview",
      },
    },
    -- The default "webview" app is a prebuilt .so linked against FHS paths
    -- (webkit2gtk, gtk3, glib), so on NixOS it exits with code 1 silently.
    opts = { app = "browser" },
  },

  -- Format with `deno fmt` instead of prettier: prettier only treats `$x$`
  -- (no inner spaces) as math, so it escapes `_` in typst display math `$ x_1 $`.
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft.markdown = { "deno_fmt", "markdownlint-cli2", "markdown-toc" }
    end,
  },

  -- LSP inside embedded typst math: mirrors injected `$…$` (and ```typst
  -- fences) into a hidden .typ buffer with tinymist attached, and proxies its
  -- completion/hover/diagnostics back to the markdown buffer.
  {
    "jmbuhr/otter.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {},
    config = function(_, opts)
      local otter = require("otter")
      otter.setup(opts)
      patch_otter_inline_chunks()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "markdown",
        group = vim.api.nvim_create_augroup("otter_typst_math", { clear = true }),
        callback = function()
          otter.activate({ "typst" })
        end,
      })
      -- The autocmd above is registered after the first markdown buffer's
      -- FileType fired (that event is what loaded this plugin).
      if vim.bo.filetype == "markdown" then
        otter.activate({ "typst" })
      end
    end,
  },

  -- Re-enable checkbox icons: disabled by LazyVim's markdown extra by
  -- default, but wanted here to pair with autolist.nvim's checkbox toggling.
  -- LaTeX rendering is off because `$…$` is typst here (see
  -- queries/markdown_inline/injections.scm), rendered by snacks.image instead.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      checkbox = {
        enabled = true,
      },
      latex = {
        enabled = false,
      },
    },
  },

  -- Inline images and typst math rendering (kitty graphics protocol).
  {
    "folke/snacks.nvim",
    opts = {
      image = {
        enabled = true,
        doc = {
          max_width = 120,
          max_height = 60,
        },
      },
    },
  },

  -- List editing: auto-continue/renumber bullets and numbers, toggle checkboxes.
  {
    "gaoDean/autolist.nvim",
    ft = { "markdown" },
    config = function()
      require("autolist").setup()
      vim.keymap.set("i", "<CR>", "<CR><cmd>AutolistNewBullet<cr>", { buffer = true })
      vim.keymap.set("i", "<Tab>", "<cmd>AutolistTab<cr>", { buffer = true })
      vim.keymap.set("i", "<S-Tab>", "<cmd>AutolistShiftTab<cr>", { buffer = true })
      vim.keymap.set("n", "o", "o<cmd>AutolistNewBullet<cr>", { buffer = true })
      vim.keymap.set("n", "O", "O<cmd>AutolistNewBulletBefore<cr>", { buffer = true })
      vim.keymap.set("n", "<C-r>", "<cmd>AutolistRecalculate<cr>", { buffer = true })
      vim.keymap.set("n", "<leader>mc", "<cmd>AutolistToggleCheckbox<cr>", { buffer = true, desc = "Toggle Checkbox" })
    end,
  },

  -- Table editing: auto-align pipes while typing.
  {
    "dhruvasagar/vim-table-mode",
    ft = "markdown",
    init = function()
      -- Disable the plugin's own <leader>tm default mapping; define our own below.
      vim.g.table_mode_no_mappings = 1
    end,
    keys = {
      { "<leader>mt", "<cmd>TableModeToggle<cr>", ft = "markdown", desc = "Toggle Table Mode" },
    },
  },
}
