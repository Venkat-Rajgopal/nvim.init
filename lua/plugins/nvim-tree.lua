local icons = require("insomnia.icons")

return {
  {
    "nvim-tree/nvim-tree.lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeOpen", "NvimTreeFindFile" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<CR>", desc = "Toggle file tree" },
      {
        "<leader>tt",
        function()
          local view = require("nvim-tree.view")
          if view.is_visible() then
            if vim.fn.win_getid() == view.get_winnr() then
              vim.cmd("wincmd l") -- if in tree, go to editor
            else
              vim.cmd("NvimTreeFocus") -- if in editor, focus tree
            end
          else
            vim.cmd("NvimTreeToggle") -- open if not open
          end
        end,
        desc = "Toggle focus between NvimTree and editor",
      },
    },
    config = function(_, opts)
      require("nvim-tree").setup(opts)
      require("insomnia.tree_search").setup() -- the search box above the tree
    end,
    opts = {
      on_attach = function(bufnr) require("insomnia.tree_search").on_attach(bufnr) end,
      sync_root_with_cwd = true, -- show the project picked on the dashboard or with <leader>fp
      filters = {
        custom = { "^\\.git$", "^node_modules$", "^__pycache__$", "^\\.DS_Store$" }, -- press U in the tree to show them
      },
      renderer = {
        highlight_git = "name", -- colour changed/untracked file names
        highlight_opened_files = "name",
        indent_markers = { enable = true },
        icons = {
          show = {
            file = icons.nerd,
            folder = icons.nerd,
            folder_arrow = true,
            git = true,
          },
          glyphs = not icons.nerd and icons.ascii.tree or nil,
        },
      },
    },
  },
}
