-- vim.g.mapleader = " "

-- Yank current line to system clipboard
vim.keymap.set("n", "<leader>y", '"+yy', { desc = "Yank line to clipboard" })

-- Yank visual selection to system clipboard
vim.keymap.set("v", "<leader>y", '"+y', { desc = "Yank selection to clipboard" })

-- Move between split windows with Ctrl-h/j/k/l instead of Ctrl-w h/j/k/l
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to window below" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to window above" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Clear search highlight
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>", { desc = "Clear search highlight" })

-- Record macros with Q (Qq starts, Q stops), so a stray q does nothing. Plugin windows that close
-- with q still do: their own mappings win.
vim.keymap.set({ "n", "x" }, "q", "<Nop>", { desc = "Unused (Q records macros)" })
vim.keymap.set({ "n", "x" }, "Q", "q", { desc = "Record macro (Q again stops)" })
