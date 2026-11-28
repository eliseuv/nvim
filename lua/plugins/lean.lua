return {
  -- Extends lazyvim.plugins.extras.lang.lean
  {
    "Julian/lean.nvim",
    opts = {
      infoview = {
        orientation = "vertical",
      },
    },
    -- lean.nvim removed `setup()` and reads `vim.g.lean_config` from its
    -- `plugin/` files, so the merged opts must be published before it loads.
    -- PATCH(lean-nvim-setup-removed): removal condition in ~/dotfiles/PATCHES.md.
    init = function(plugin)
      vim.g.lean_config = require("lazy.core.plugin").values(plugin, "opts", false)
    end,
    config = function() end,
  },
}
