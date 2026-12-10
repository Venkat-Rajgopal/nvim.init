-- Markdown configuration
vim.g.vim_markdown_folding_disabled = 1
vim.g.vim_markdown_conceal = 0
vim.g.vim_markdown_conceal_code_blocks = 0
vim.g.vim_markdown_math = 1
vim.g.vim_markdown_frontmatter = 1
vim.g.vim_markdown_strikethrough = 1
vim.g.vim_markdown_autowrite = 1
vim.g.vim_markdown_edit_url_in = "tab"
vim.g.vim_markdown_follow_anchor = 1

-- Markdown preview settings
vim.g.mkdp_auto_start = 0
vim.g.mkdp_auto_close = 1
vim.g.mkdp_refresh_slow = 0
vim.g.mkdp_browser = ""
vim.g.mkdp_preview_options = {
  maid = {
    sequence = { useMaxWidth = true },
  },
}

-- Custom Markdown keymaps
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    -- Soft-wrap long lines at the window edge, breaking between words;
    -- wrapped list items keep their indent. The file itself is unchanged.
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true

    -- j/k move by screen line on wrapped text; with a count (5j) they still
    -- move by real line, so relative line numbers keep working
    vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { buffer = true, expr = true, desc = "Down (screen line)" })
    vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { buffer = true, expr = true, desc = "Up (screen line)" })

    -- Local keybindings for markdown files
    vim.keymap.set("n", "<leader>mp", "<cmd>MarkdownPreview<CR>", { buffer = true, desc = "Markdown preview" })
    vim.keymap.set("n", "<leader>ms", "<cmd>MarkdownPreviewStop<CR>", { buffer = true, desc = "Stop markdown preview" })
  end,
})
