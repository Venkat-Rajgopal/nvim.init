-- File finding shared by <leader>ff (lua/plugins/telescope.lua) and the dashboard's projects.
local M = {}

-- What the finder never lists, even though it shows hidden and gitignored files. Names match at
-- any depth and may use globs (*.egg-info).
-- stylua: ignore
M.SKIP_DIRS = {
  -- version control
  ".git", ".svn", ".hg", ".jj",
  -- editors
  ".idea", ".vscode",
  -- dependencies and build output
  "node_modules", ".npm", "target", "dist", "build", "*.egg-info", ".next", ".terraform",
  -- Python
  ".venv", "venv", "__pycache__", ".pytest_cache", ".mypy_cache", ".ruff_cache", "*.ipynb_checkpoints",
  -- other caches
  ".cache", ".thumbs",
}

-- Files, not directories: OS clutter
M.SKIP_FILES = { ".DS_Store", "Thumbs.db" }

-- Where a file picked from the file tree should open: the window used before the tree if it holds a
-- file or the dashboard, else the first one that does. nil if there is none.
local function editor_window()
  local wins = vim.api.nvim_tabpage_list_wins(0)
  table.insert(wins, 1, vim.fn.win_getid(vim.fn.winnr("#")))
  for _, win in ipairs(wins) do
    if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_config(win).relative == "" then
      local bo = vim.bo[vim.api.nvim_win_get_buf(win)]
      if bo.buftype == "" or bo.filetype == "snacks_dashboard" then
        return win
      end
    end
  end
end

-- Telescope find_files in the current directory. Hidden (.github, .iac) and gitignored (local
-- notes, .env) files are included; everything in SKIP_DIRS and SKIP_FILES is not.
function M.files()
  local cmd = { "rg", "--files", "--hidden", "--no-ignore", "--color", "never" }
  for _, dir in ipairs(M.SKIP_DIRS) do
    vim.list_extend(cmd, { "--glob", "!**/" .. dir .. "/" })
  end
  for _, file in ipairs(M.SKIP_FILES) do
    vim.list_extend(cmd, { "--glob", "!**/" .. file })
  end
  local target = vim.bo.filetype == "NvimTree" and editor_window() or nil
  require("telescope.builtin").find_files({
    find_command = cmd,
    get_selection_window = function() return target and vim.api.nvim_win_is_valid(target) and target or 0 end,
  })
end

-- Projects removed from the list (<C-d> or dd in the picker), kept as { [root] = true } in a JSON
-- file. ShaDa can't drop single files from the recent-files history (:wshada! wipes all of it), so
-- removed projects are hidden here instead and their files stay in Recent files.
local HIDDEN_FILE = vim.fn.stdpath("state") .. "/hidden_projects.json"
local hidden -- loaded on first use

local function hidden_projects()
  if not hidden then
    local ok, decoded = pcall(function() return vim.json.decode(table.concat(vim.fn.readfile(HIDDEN_FILE), "\n")) end)
    hidden = ok and type(decoded) == "table" and decoded or {}
  end
  return hidden
end

local function save_hidden()
  vim.fn.mkdir(vim.fn.fnamemodify(HIDDEN_FILE, ":h"), "p")
  vim.fn.writefile({ vim.json.encode(hidden_projects()) }, HIDDEN_FILE)
end

-- Take `dir` off the project list until a file in it is opened again (see M.setup).
function M.remove_project(dir)
  hidden_projects()[dir] = true
  save_hidden()
  Snacks.dashboard.update() -- redraws an open dashboard; does nothing otherwise
end

-- Opening a file in a removed project puts the project back on the list.
function M.setup()
  vim.api.nvim_create_autocmd("BufReadPost", {
    group = vim.api.nvim_create_augroup("insomnia_projects", { clear = true }),
    callback = function(ev)
      if next(hidden_projects()) == nil or vim.bo[ev.buf].buftype ~= "" then
        return
      end
      local root = Snacks.git.get_root(ev.buf)
      if root and hidden[root] then
        hidden[root] = nil
        save_hidden()
      end
    end,
  })
end

-- Projects: git roots of recently opened files, most recent first, minus removed ones.
function M.projects(limit)
  local dirs, seen = {}, vim.deepcopy(hidden_projects())
  for file in Snacks.dashboard.oldfiles() do
    local root = Snacks.git.get_root(file)
    if root and not seen[root] then
      seen[root] = true
      dirs[#dirs + 1] = root
      if #dirs >= limit then
        break
      end
    end
  end
  return dirs
end

-- Make `dir` the working directory (grep, finders and new terminals follow it) and show it in the
-- file tree, with the cursor in the tree. Already open, the tree switches to `dir`.
function M.open_project(dir)
  vim.cmd.cd(vim.fn.fnameescape(dir))
  require("nvim-tree.api").tree.open({ path = dir })
end

-- Telescope picker over recent projects; <CR> opens the project as above, <C-d> removes it.
function M.pick_project()
  local actions, state = require("telescope.actions"), require("telescope.actions.state")
  local finders = require("telescope.finders")
  local function finder()
    return finders.new_table({
      results = M.projects(30),
      entry_maker = function(dir)
        local shown = vim.fn.fnamemodify(dir, ":~")
        return { value = dir, display = shown, ordinal = shown }
      end,
    })
  end
  require("telescope.pickers")
    .new({}, {
      prompt_title = "Projects  (<C-d> remove)",
      finder = finder(),
      sorter = require("telescope.config").values.generic_sorter({}),
      attach_mappings = function(buf, map)
        actions.select_default:replace(function()
          local entry = state.get_selected_entry()
          actions.close(buf)
          if entry then
            M.open_project(entry.value)
          end
        end)
        local function remove()
          local entry = state.get_selected_entry()
          if not entry then
            return
          end
          M.remove_project(entry.value)
          vim.notify("Removed " .. entry.display .. " from projects")
          state.get_current_picker(buf):refresh(finder(), { reset_prompt = false })
        end
        map({ "i", "n" }, "<C-d>", remove, { desc = "Remove project" })
        map("n", "dd", remove, { desc = "Remove project" })
        return true
      end,
    })
    :find()
end

return M
