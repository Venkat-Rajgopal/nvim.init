-- The search box above the file tree. It is a button, not an input: clicking it, or pressing / in
-- the tree, opens the <leader>ff finder (lua/insomnia/find.lua).
--
-- nvim-tree can't reserve lines above its content, so the box is a small window of its own. It is
-- never focused: moving into it lands in the tree. It is only there while another window is open
-- beside the tree, because nvim-tree (and :q) treat a tree that is the last window specially.
local M = {}

M.FILETYPE = "NvimTreeSearch"
local HEIGHT = 3
local LABEL = "/ Search files"
local ns = vim.api.nvim_create_namespace("insomnia_tree_search")
local buf -- shared by the boxes of all tab pages
local clicked = false -- the last key was a left click

-- The box, the tree and whether anything else is open in the current tab page, floats aside
local function layout()
  local box, tree, other
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
      if ft == M.FILETYPE then
        box = win
      elseif ft == "NvimTree" then
        tree = win
      else
        other = true
      end
    end
  end
  return box, tree, other
end

local function draw(width)
  local inner = math.max(width - 2, 0)
  local label = vim.fn.strcharpart(" " .. LABEL, 0, inner)
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
    "╭" .. ("─"):rep(inner) .. "╮",
    "│" .. label .. (" "):rep(inner - #label) .. "│",
    "╰" .. ("─"):rep(inner) .. "╯",
  })
  vim.bo[buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  for row = 0, HEIGHT - 1 do
    vim.api.nvim_buf_set_extmark(buf, ns, row, 0, { end_row = row + 1, hl_group = "Comment", strict = false })
  end
end

local function open(tree)
  if not (buf and vim.api.nvim_buf_is_valid(buf)) then
    buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].filetype = M.FILETYPE
  end
  local box = vim.api.nvim_open_win(buf, false, { split = "above", win = tree, height = HEIGHT, style = "minimal" })
  local wo = vim.wo[box][0]
  wo.winfixheight = true
  wo.winfixwidth = true
  wo.wrap = false
  wo.signcolumn = "no"
  wo.cursorline = false
  wo.scrolloff = 0
  wo.winhighlight = vim.wo[tree].winhighlight -- same background as the tree
  wo.fillchars = "eob: ,horiz: ,vertleft:│" -- no line between the box and the tree
  vim.wo[tree][0].fillchars = "vertleft:│" -- nor a tick where that line would meet the divider
  return box
end

-- Show, hide or redraw the box to match the windows that are open
local function sync()
  local box, tree, other = layout()
  if not (tree and other) then
    if box then
      pcall(vim.api.nvim_win_close, box, true)
    end
    return
  end
  box = box or open(tree)
  if vim.api.nvim_win_get_height(box) ~= HEIGHT then
    vim.api.nvim_win_set_height(box, HEIGHT)
  end
  draw(vim.api.nvim_win_get_width(box))
end

local function search() require("insomnia.find").files() end

-- nvim-tree's on_attach: its default keys, plus /
function M.on_attach(bufnr)
  require("nvim-tree.api").map.on_attach.default(bufnr)
  vim.keymap.set("n", "/", search, { buffer = bufnr, nowait = true, silent = true, desc = "Search files" })
end

function M.setup()
  local group = vim.api.nvim_create_augroup("insomnia_tree_search", { clear = true })

  local pending = false
  local function schedule_sync()
    if not pending then
      pending = true
      vim.schedule(function()
        pending = false
        sync()
      end)
    end
  end
  require("nvim-tree.api").events.subscribe("TreeOpen", schedule_sync)
  vim.api.nvim_create_autocmd({ "WinNew", "WinClosed", "WinResized", "BufWinEnter", "TabEnter" }, {
    group = group,
    callback = schedule_sync,
  })

  local click = vim.keycode("<LeftMouse>")
  vim.on_key(function(key) clicked = key == click end, ns)
  vim.api.nvim_create_autocmd("WinEnter", {
    group = group,
    callback = function()
      if vim.bo.filetype ~= M.FILETYPE then
        return
      end
      local _, tree = layout()
      if tree then
        vim.api.nvim_set_current_win(tree)
      end
      if clicked then
        vim.cmd.stopinsert()
        vim.schedule(search)
      end
    end,
  })
end

return M
