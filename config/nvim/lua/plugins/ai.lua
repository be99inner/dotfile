return {
  -- Claude Code integration: Claude opens its proposed edits as native Neovim
  -- diffs, so each change is reviewed and accepted or denied before it is written.
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = {
      "ClaudeCode",
      "ClaudeCodeFocus",
      "ClaudeCodeAdd",
      "ClaudeCodeSend",
      "ClaudeCodeSelectModel",
      "ClaudeCodeDiffAccept",
      "ClaudeCodeDiffDeny",
    },
    keys = {
      { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Toggle Claude" },
      { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Focus Claude" },
      { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Resume Claude" },
      { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Continue Claude" },
      { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Select Claude model" },
      { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Add current buffer" },
      { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Send selection to Claude" },
      { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Accept Claude diff" },
      { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Deny Claude diff" },
    },
    opts = {
      diff_opts = {
        layout = "vertical",
        -- Review each proposed change in its own tab so the working layout stays intact.
        open_in_new_tab = true,
        keep_terminal_focus = false,
      },
    },
  },

  -- Review what any agent (Claude Code, Codex, Aider, ...) changed on disk.
  {
    "sindrets/diffview.nvim",
    optional = true,
    keys = {
      { "<leader>av", "<cmd>DiffviewOpen HEAD<cr>", desc = "Review all uncommitted changes" },
      { "<leader>aq", "<cmd>DiffviewClose<cr>", desc = "Close review" },
    },
  },
}
