---@class SnacksAdapter
local SnacksAdapter = {}
SnacksAdapter.__index = SnacksAdapter

---Create a new snacks adapter strategy instance.
---@return SnacksAdapter
function SnacksAdapter:new()
  local instance = setmetatable({}, SnacksAdapter)
  return instance
end

---Resolve snacks picker module across supported entrypoints.
---@return table|nil
function SnacksAdapter:_get_picker_module()
  local ok_picker, picker = pcall(require, "snacks.picker")
  if ok_picker then
    return picker
  end

  local ok_snacks, snacks = pcall(require, "snacks")
  if ok_snacks and snacks and snacks.picker then
    return snacks.picker
  end

  return nil
end

---Check if snacks picker API is available.
---@return boolean
function SnacksAdapter:is_available()
  return self:_get_picker_module() ~= nil
end

---Open the snacks picker for command items.
---@param items table[]
---@param opts table|nil
---@param on_choice fun(item: table)
function SnacksAdapter:open(items, opts, on_choice)
  local picker = self:_get_picker_module()
  if not picker then
    error("snacks picker module not found")
  end

  ---Render a picker label for an item.
  ---@param item table
  ---@return string
  local function format_label(item)
    local cmd = item and item.command or {}
    return item.label or cmd.title or ""
  end

  local picker_opts = (opts and opts.picker) or {}
  local height_max = tonumber(picker_opts.height_max) or 12
  local height_min = tonumber(picker_opts.height_min) or 6
  local picker_max_height = math.min(height_max, math.max(height_min, #items + 1))

  local layout_backdrop = picker_opts.backdrop
  if layout_backdrop == nil then
    layout_backdrop = false
  end

  local layout_opts = {
    layout = {
      backdrop = layout_backdrop,
      position = "float",
      relative = picker_opts.relative or "cursor",
      row = picker_opts.row or 1,
      col = picker_opts.col or 0,
      width = picker_opts.width or 136,
      min_width = picker_opts.min_width or 104,
      max_width = picker_opts.max_width or 176,
      max_height = picker_max_height,
      min_height = picker_opts.min_height or 2,
      box = "vertical",
      border = picker_opts.border or "none",
      { win = "input", height = 1, border = picker_opts.border or "none" },
      { win = "list", border = picker_opts.border or "none" },
      { win = "preview", border = picker_opts.border or "none" },
    },
    hidden = { "preview" },
  }

  local win_backdrop = picker_opts.backdrop
  if win_backdrop == nil then
    win_backdrop = false
  end

  local win_opts = {
    input = { backdrop = win_backdrop, border = picker_opts.border or "none" },
    list = { backdrop = win_backdrop, border = picker_opts.border or "none", wo = { wrap = true } },
    preview = { backdrop = win_backdrop, border = picker_opts.border or "none" },
  }

  ---Find the input window and enter Insert mode.
  ---@return boolean
  local function focus_input_and_start_insert()
    local wins = vim.api.nvim_tabpage_list_wins(0)
    for _, win in ipairs(wins) do
      local buf = vim.api.nvim_win_get_buf(win)
      local filetype = vim.bo[buf].filetype
      if filetype == "snacks_picker_input" then
        vim.api.nvim_set_current_win(win)
        pcall(vim.cmd, "startinsert!")
        return true
      end
    end
    return false
  end

  ---Focus picker input from picker state object.
  ---@param p table|nil
  ---@return boolean
  local function focus_picker_input(p)
    if not p or not p.input or not p.input.win or not p.input.win.win then
      return false
    end
    if not vim.api.nvim_win_is_valid(p.input.win.win) then
      return false
    end
    vim.api.nvim_set_current_win(p.input.win.win)
    pcall(vim.cmd, "startinsert!")
    return true
  end

  ---Retry focusing picker input until it becomes available.
  ---@param p table|nil
  local function start_in_insert_mode(p)
    local attempts = 0
    ---Attempt one focus cycle.
    local function try_focus()
      attempts = attempts + 1
      if focus_picker_input(p) then
        return
      end
      if focus_input_and_start_insert() then
        return
      end
      if attempts < 12 then
        vim.defer_fn(try_focus, 25)
      end
    end

    vim.schedule(try_focus)
  end

  ---Hook executed when picker window is shown.
  ---@param p table
  local function on_picker_show(p)
    pcall(function()
      p:focus("input", { show = true })
    end)
    vim.schedule(function()
      focus_picker_input(p)
    end)
    vim.defer_fn(function()
      focus_picker_input(p)
    end, 20)
  end

  if not picker or type(picker.pick) ~= "function" then
    error("snacks picker module not found")
  end

  local digits = #tostring(#items)
  local picker_items = {}
  for i, item in ipairs(items) do
    local prefix = string.format("%0" .. digits .. "d. ", i)
    local text = prefix .. format_label(item)
    picker_items[i] = vim.tbl_extend("keep", { text = text }, item)
  end

  local completed = false

  local p = picker.pick({
    title = (opts and opts.prompt) or "dotdot",
    layout = layout_opts,
    win = win_opts,
    focus = "input",
    enter = true,
    on_show = on_picker_show,
    items = picker_items,
    format = function(item)
      local text = item.text or ""
      local parts = {}
      local cat_start, cat_end = text:find("%[.-%]")
      if cat_start then
        table.insert(parts, { text:sub(1, cat_start - 1), "SnacksPickerItem" })
        table.insert(parts, { text:sub(cat_start, cat_end), "DiagnosticError" })
        text = text:sub(cat_end + 1)
      end
      local desc_start = text:find(" %- ")
      if desc_start then
        table.insert(parts, { text:sub(1, desc_start - 1), "SnacksPickerItem" })
        table.insert(parts, { text:sub(desc_start), "Comment" })
      else
        table.insert(parts, { text, "SnacksPickerItem" })
      end
      return parts
    end,
    confirm = function(p, item)
      if completed then
        return
      end
      completed = true
      p:close()
      vim.schedule(function()
        on_choice(item)
      end)
    end,
    on_close = function()
      completed = true
    end,
  })
  start_in_insert_mode(p)
end

return SnacksAdapter
