local config = require("dotdot.config")
local registry = require("dotdot.registry")
local filter = require("dotdot.filter")
local picker = require("dotdot.picker")
local utils = require("dotdot.utils")
local Context = require("dotdot.models.context")

local M = {}

local active_trigger_lhs

---Evaluate whether a command should be visible for the current context.
---@param cmd table
---@param ctx table
---@return boolean
local function is_enabled(cmd, ctx)
  if type(cmd.enabled) ~= "function" then
    return true
  end
  local ok, enabled = pcall(cmd.enabled, ctx)
  if not ok then
    vim.notify(string.format("dotdot: enabled() failed for '%s': %s", cmd.id, enabled), vim.log.levels.WARN)
    return false
  end
  return not not enabled
end

---Return the text immediately before the cursor.
---@param count integer
---@return string|nil
local function get_text_before_cursor(count)
  if count <= 0 then
    return ""
  end
  local col = vim.fn.col(".")
  if col <= count then
    return nil
  end
  local line = vim.api.nvim_get_current_line()
  return line:sub(col - count, col - 1)
end

---Check whether the insert trigger prefix already exists before the cursor.
---@param trigger string
---@return boolean
local function trigger_matches(trigger)
  local len = #trigger
  if len == 0 then
    return false
  end
  local prefix = trigger:sub(1, len - 1)
  local before = get_text_before_cursor(#prefix)
  return before == prefix
end

---Install (or remove) the insert-mode trigger mapping.
---@param trigger string|false
local function set_insert_trigger(trigger)
  if active_trigger_lhs then
    pcall(vim.keymap.del, "i", active_trigger_lhs)
    active_trigger_lhs = nil
  end

  if trigger == false then
    return
  end

  if type(trigger) ~= "string" or trigger == "" then
    vim.notify("dotdot: insert_trigger must be a non-empty string or false", vim.log.levels.ERROR)
    return
  end

  local last_char = trigger:sub(#trigger, #trigger)
  local delete_count = math.max(0, #trigger - 1)
  active_trigger_lhs = last_char

  vim.keymap.set("i", last_char, function()
    if not trigger_matches(trigger) then
      return last_char
    end
    local cursor = vim.api.nvim_win_get_cursor(0)
    vim.schedule(function()
      M.open({ cursor = { row = cursor[1], col = cursor[2] } })
    end)
    return string.rep("<BS>", delete_count)
  end, { expr = true, desc = "Trigger dotdot" })
end

---Configure dotdot and register commands.
---@param user_opts table|nil
function M.setup(user_opts)
  local opts = config.setup(user_opts)

  registry.clear()
  registry.register_many(opts.commands or {})
  set_insert_trigger(opts.insert_trigger)
end

---Open the picker with currently enabled commands.
---@param open_opts table|nil
---@return boolean
function M.open(open_opts)
  local ctx = Context:build()
  local available = {}
  for _, cmd in ipairs(registry.get_all()) do
    if is_enabled(cmd, ctx) then
      available[#available + 1] = cmd
    end
  end

  if #available == 0 then
    vim.notify("dotdot: no commands registered", vim.log.levels.WARN)
    return false
  end

  local ranked = filter.rank(available, (open_opts and open_opts.query) or "")
  if #ranked == 0 then
    vim.notify("dotdot: no matching commands", vim.log.levels.INFO)
    return false
  end

  return picker.open(ranked, {
    prompt = config.values.prompt,
    title = config.values.prompt,
    cursor = open_opts and open_opts.cursor,
  }, function(item)
    utils.exec.execute(item, ctx)
  end)
end

return M
