local M = {}
local command = require("dotdot.models.command")

M._commands = {}
M._order = {}

---Register or replace one command by id.
---@param cmd table
---@return table
function M.register(cmd)
  local normalized = command.from(cmd)
  if not M._commands[normalized.id] then
    M._order[#M._order + 1] = normalized.id
  end
  M._commands[normalized.id] = normalized
  return normalized
end

---Register many commands.
---@param commands table[]
function M.register_many(commands)
  vim.validate({ commands = { commands, "table" } })
  for _, cmd in ipairs(commands) do
    M.register(cmd)
  end
end

---Return all commands in registration order.
---@return table[]
function M.get_all()
  local out = {}
  for _, id in ipairs(M._order) do
    local cmd = M._commands[id]
    if cmd then
      out[#out + 1] = cmd
    end
  end
  return out
end

---Clear all registered commands.
function M.clear()
  M._commands = {}
  M._order = {}
end

return M
