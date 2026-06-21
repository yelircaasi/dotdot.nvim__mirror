local SnacksAdapter = require("dotdot.adapters.snacks")
local SelectAdapter = require("dotdot.adapters.select")

local M = {}

local snacks = SnacksAdapter:new()
local select = SelectAdapter:new()

local adapters = {
  snacks = snacks,
  select = select,
  none = select,
}

---Get adapter strategy by name.
---@param name string|nil
---@return table|nil
function M.get(name)
  if type(name) ~= "string" or name == "" then
    return adapters.snacks
  end
  return adapters[name]
end

return M
