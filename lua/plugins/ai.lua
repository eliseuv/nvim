return {
  -- The LazyVim extra only loads the plugin from its keys, so its commands
  -- don't exist until one of those is pressed
  {
    "coder/claudecode.nvim",
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeOpen",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
    },
  },
}
