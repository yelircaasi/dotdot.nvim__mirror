local config = require("dotdot.config")
local adapters = require("dotdot.adapters")

local M = {}

---Open the configured picker backend.
---@param items table[]
---@param opts table|nil
---@param on_choice fun(item: table)
---@return boolean
function M.open(items, opts, on_choice)
  local adapter_name = config.values.adapter or "snacks"
  local adapter = adapters.get(adapter_name)
  if not adapter then
    vim.notify(string.format("dotdot: unknown adapter '%s'", adapter_name), vim.log.levels.ERROR)
    return false
  end

  if not adapter:is_available() then
    local fallback = adapters.get("select")
    if fallback and fallback:is_available() then
      adapter = fallback
    else
      vim.notify(string.format("dotdot: adapter '%s' not available", adapter_name), vim.log.levels.ERROR)
      return false
    end
  end

  local run_ok, err = pcall(function()
    adapter:open(items, {
      prompt = (opts and opts.prompt) or config.values.prompt,
      title = (opts and opts.title) or config.values.prompt,
      cursor = opts and opts.cursor,
      picker = config.values.picker,
    }, on_choice)
  end)
  if not run_ok then
    vim.notify(string.format("dotdot: adapter '%s' failed: %s", adapter_name, err), vim.log.levels.ERROR)
    return false
  end

  return true
end

return M
