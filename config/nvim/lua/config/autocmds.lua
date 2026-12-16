-- Create consistently named augroups for this config.
local function augroup(name)
  return vim.api.nvim_create_augroup("dotfile_" .. name, { clear = true })
end

-- Reload files changed outside Neovim (for example by an AI agent) after
-- focus/terminal changes and while idle, so edits show up without a manual :e.
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave", "BufEnter", "CursorHold" }, {
  group = augroup("checktime"),
  callback = function()
    -- checktime errors in the command-line window and while a command is pending.
    if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})

-- Tell the user when a buffer was replaced from disk, so agent edits are not silent.
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = augroup("reload_notice"),
  callback = function(args)
    vim.notify("Reloaded from disk: " .. vim.fn.fnamemodify(args.file, ":~:."), vim.log.levels.INFO)
  end,
})

-- Briefly highlight yanked text for feedback.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- Keep split sizes balanced after terminal or GUI resize.
vim.api.nvim_create_autocmd("VimResized", {
  group = augroup("resize_splits"),
  callback = function()
    local current_tab = vim.api.nvim_get_current_tabpage()
    vim.cmd("tabdo wincmd =")
    vim.api.nvim_set_current_tabpage(current_tab)
  end,
})

-- Temporary/help-like windows should not appear in buffer lists and close with q.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = {
    "checkhealth",
    "help",
    "lspinfo",
    "man",
    "qf",
    "query",
    "startuptime",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})

-- Text-oriented files should wrap naturally and enable spell checking.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("wrap_spell"),
  pattern = { "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Terminal buffers use a clean editing surface and start in insert mode.
vim.api.nvim_create_autocmd("TermOpen", {
  group = augroup("terminal"),
  callback = function(args)
    vim.bo[args.buf].buflisted = false
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
    vim.opt_local.spell = false
    vim.cmd("startinsert")
  end,
})
