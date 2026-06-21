local M = {}

local defaults = {
  -- Picker backend to use ("snacks", "select", or "none"); falls back to "select" if unavailable
  adapter = "snacks",
  -- Typing this string in insert mode opens the picker (false to disable)
  insert_trigger = "..",
  -- Title shown in the picker window
  prompt = "dotdot> ",
  picker = {
    -- Position the picker relative to "cursor" or "editor"
    relative = "cursor",
    -- Vertical offset from the anchor point
    row = 1,
    -- Horizontal offset from the anchor point
    col = 0,
    -- Default width of the picker window (columns)
    width = 80,
    -- Picker will not shrink below this width
    min_width = 40,
    -- Picker will not grow beyond this width
    max_width = 180,
    -- Picker will not shrink below this height
    min_height = 2,
    -- Picker won't auto-size shorter than this (rows)
    height_min = 12,
    -- Picker won't auto-size taller than this (rows)
    height_max = 20,
    -- Border style ("none", "single", "rounded", etc.)
    border = "none",
    -- Show a dimmed backdrop behind the picker
    backdrop = false,
  },
  -- List of command tables to register
  commands = {},
}

M.values = vim.deepcopy(defaults)

---Merge user configuration with defaults and persist active values.
---@param user table|nil
---@return table
function M.setup(user)
  local merged = vim.tbl_deep_extend("force", vim.deepcopy(defaults), user or {})
  local user_commands = (user and type(user.commands) == "table" and user.commands) or {}
  local trigger = merged.insert_trigger
  local trigger_cmd = {
    id = "insert_trigger",
    title = type(trigger) == "string" and ("Insert " .. trigger) or "Insert ..",
    pinned = true,
    run = function(ctx)
      local t = M.values.insert_trigger
      if type(t) == "string" and t ~= "" then
        vim.api.nvim_buf_set_text(ctx.bufnr, ctx.cursor.row - 1, ctx.cursor.col, ctx.cursor.row - 1, ctx.cursor.col, { t })
      end
    end,
  }
  merged.commands = vim.list_extend({ trigger_cmd }, vim.deepcopy(user_commands))
  M.values = merged
  return M.values
end

return M
