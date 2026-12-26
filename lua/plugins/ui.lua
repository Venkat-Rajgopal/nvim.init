local icons = require("insomnia.icons")

-- Diff counts from gitsigns (already computed per buffer) instead of lualine running git
local function gitsigns_diff()
  local d = vim.b.gitsigns_status_dict
  if d then
    return { added = d.added, modified = d.changed, removed = d.removed }
  end
end

return {
  { "nvim-tree/nvim-web-devicons", lazy = true },

  -- statusline
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    opts = {
      options = {
        theme = "auto", -- follows the active colorscheme
        icons_enabled = icons.nerd, -- off: branch, filetype and diagnostics show as text
        component_separators = icons.lualine.component,
        section_separators = icons.lualine.section,
        globalstatus = true, -- one statusline across splits
        disabled_filetypes = { statusline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { "mode" },
        lualine_b = { "branch", { "diff", source = gitsigns_diff }, "diagnostics" },
        lualine_c = { { "filename", path = 1 } }, -- path relative to cwd
        lualine_x = { { "lsp_status", symbols = { spinner = {}, done = "" } }, "filetype" }, -- fidget shows progress
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
      extensions = { "nvim-tree", "lazy", "mason" },
    },
  },

  -- tab style navigation
  {
    "akinsho/bufferline.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    event = "VeryLazy",
    keys = {
      { "<Tab>", "<Cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
      { "<S-Tab>", "<Cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
      -- Unlike :bd, keeps the window open (showing the next buffer), so focus
      -- doesn't fall back to the file explorer when the last editor window would close.
      { "<leader>bd", function() Snacks.bufdelete() end, desc = "Close buffer" },
    },
    opts = {
      options = {
        mode = "buffers", -- or "tabs"
        close_command = function(n) Snacks.bufdelete(n) end, -- same as <leader>bd
        diagnostics = "nvim_lsp",
        separator_style = { "", "" }, -- no separators: tabs read as solid blocks
        tab_size = 24, -- wider tabs make the bar look roomier
        show_buffer_icons = icons.nerd,
        show_close_icon = false,
        -- plain-text markers when icons are off (nil keeps bufferline's Nerd Font defaults)
        buffer_close_icon = not icons.nerd and "x" or nil,
        modified_icon = not icons.nerd and "+" or nil,
        left_trunc_marker = not icons.nerd and "<" or nil,
        right_trunc_marker = not icons.nerd and ">" or nil,
        -- extra space after the file icon so it stands out more
        get_element_icon = function(element)
          if element.directory or not icons.nerd then
            return nil
          end -- let bufferline draw its folder icon
          local name = vim.fn.fnamemodify(element.path, ":t")
          local icon, hl = require("nvim-web-devicons").get_icon(name, nil, { default = true })
          return icon .. " ", hl
        end,

        -- set up the sidebar explorer
        offsets = {
          {
            filetype = "NvimTree",
            text = "File Explorer",
            highlight = "Directory",
            separator = true, -- use a "true" to enable the default, or set your own character
          },
          -- the search box above the tree (lua/insomnia/tree_search.lua): bufferline goes by the top window
          { filetype = "NvimTreeSearch", text = "File Explorer", highlight = "Directory", separator = true },
        },
      },
      -- Style look: darker bar, active tab blends into the editor below it.
      -- A function so bufferline re-derives the colours on every :colorscheme.
      highlights = function(defaults)
        local hl = vim.deepcopy(defaults.highlights)
        local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
        if not normal.bg then
          return hl
        end -- transparent theme: keep defaults
        local shade = require("bufferline.colors").shade_color
        local editor = string.format("#%06x", normal.bg)
        local fill, inactive = shade(editor, -25), shade(editor, -12)
        for name, group in pairs(hl) do
          if name == "fill" or name:find("^offset") then
            group.bg = fill
          elseif name:find("selected") then
            group.bg = editor
          elseif group.bg then
            group.bg = inactive
          end
          if name:find("separator") then
            group.fg = fill
          end
        end
        return hl
      end,
    },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      -- Fade the guides toward the editor background. Re-derived on every
      -- :colorscheme via ibl's HIGHLIGHT_SETUP hook, so it works for any theme.
      -- Lower = fainter (0 = invisible, 1 = theme default).
      local INDENT_ALPHA, SCOPE_ALPHA = 0.2, 0.3

      local function fade(alpha, ...)
        local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
        local fg
        for _, name in ipairs({ ... }) do
          fg = vim.api.nvim_get_hl(0, { name = name, link = false }).fg
          if fg then
            break
          end
        end
        if not (fg and bg) then
          return { fg = fg } -- transparent theme: nothing to blend against
        end
        local function ch(c, shift) return math.floor(c / 2 ^ shift) % 256 end
        local out = 0
        for _, s in ipairs({ 16, 8, 0 }) do
          out = out + math.floor(ch(fg, s) * alpha + ch(bg, s) * (1 - alpha) + 0.5) * 2 ^ s
        end
        return { fg = out, nocombine = true }
      end

      local hooks = require("ibl.hooks")
      hooks.register(hooks.type.HIGHLIGHT_SETUP, function()
        vim.api.nvim_set_hl(0, "IblIndentFaded", fade(INDENT_ALPHA, "IblIndent", "Whitespace", "NonText"))
        vim.api.nvim_set_hl(0, "IblScopeFaded", fade(SCOPE_ALPHA, "IblScope", "LineNr", "NonText"))
      end)

      require("ibl").setup({
        indent = { char = "│", highlight = "IblIndentFaded" },
        scope = { enabled = true, highlight = "IblScopeFaded" },
      })
    end,
  },
}
