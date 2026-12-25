-- Moves between splits with vim-tmux-navigator, which only knows how to leave
-- Neovim in tmux. In zellij and herdr, a move that stayed in the same window
-- was at the edge, so the multiplexer takes it from there.
local function navigate(command)
  local direction = command.args
  local window = vim.api.nvim_get_current_win()
  vim.cmd("TmuxNavigate" .. direction)
  if vim.env.TMUX or vim.api.nvim_get_current_win() ~= window then
    return
  end
  if vim.env.ZELLIJ then
    vim.system({ "zellij", "action", "move-focus", direction:lower() })
  elseif vim.env.HERDR_PANE_ID then
    local herdr = vim.env.HERDR_BIN_PATH or "herdr"
    vim.system({ herdr, "pane", "focus", "--pane", vim.env.HERDR_PANE_ID, "--direction", direction:lower() })
  end
end

return {

  -- Integrate nvim pane navigation with the terminal multiplexer
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
      "TmuxNavigatorProcessList",
    },
    keys = {
      { mode = "n", "<c-h>", "<cmd>MuxNavigate Left<cr>", desc = "Pane Left" },
      { mode = "n", "<c-j>", "<cmd>MuxNavigate Down<cr>", desc = "Pane Down" },
      { mode = "n", "<c-k>", "<cmd>MuxNavigate Up<cr>", desc = "Pane Up" },
      { mode = "n", "<c-l>", "<cmd>MuxNavigate Right<cr>", desc = "Pane Right" },
      { mode = "n", "<c-;>", "<cmd>TmuxNavigatePrevious<cr>" },
      { mode = "t", "<c-h>", "<C-w><cmd>MuxNavigate Left<cr>" },
      { mode = "t", "<c-j>", "<C-w><cmd>MuxNavigate Down<cr>" },
      { mode = "t", "<c-k>", "<C-w><cmd>MuxNavigate Up<cr>" },
      { mode = "t", "<c-l>", "<C-w><cmd>MuxNavigate Right<cr>" },
      { mode = "t", "<c-;>", "<C-w><cmd>TmuxNavigatePrevious<cr>" },
    },
    init = function()
      -- Disable default mappings to make it work in terminal mode
      vim.g.tmux_navigator_no_mappings = 1
      vim.api.nvim_create_user_command("MuxNavigate", navigate, { nargs = 1 })
    end,
  },
}
