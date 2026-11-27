return {
  {
    "mrcjkb/haskell-tools.nvim",
    keys = {
      -- Overrides the extra's `<cmd>HlsEvalAll<cr>`: haskell-tools only
      -- provides the `:Hls evalAll` subcommand.
      {
        "<localleader>e",
        "<cmd>Hls evalAll<cr>",
        ft = "haskell",
        desc = "Evaluate All",
      },
    },
  },
}
