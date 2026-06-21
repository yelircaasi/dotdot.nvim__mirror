---@class Command
---@field id string Unique command identifier
---@field title string Display title in the picker
---@field description string|nil Optional secondary text
---@field category string|nil Optional grouping label
---@field enabled fun(ctx: table): boolean|nil Optional visibility predicate
---@field run fun(ctx: table) Command callback
local Command = {}
Command.__index = Command

---Check whether a value is a dotdot command struct.
---@param value any
---@return boolean
function Command.is(value)
  return type(value) == "table" and getmetatable(value) == Command
end

---Create a new command instance.
---@param cmd table
---@return Command
function Command:new(cmd)
  vim.validate({
    cmd = { cmd, "table" },
    id = { cmd.id, "string" },
    title = { cmd.title, "string" },
    run = { cmd.run, "function" },
  })

  if cmd.category ~= nil then
    vim.validate({ category = { cmd.category, "string" } })
  end
  if cmd.description ~= nil then
    vim.validate({ description = { cmd.description, "string" } })
  end
  if cmd.enabled ~= nil then
    vim.validate({ enabled = { cmd.enabled, "function" } })
  end

  local instance = setmetatable({}, Command)
  instance.id = cmd.id
  instance.title = cmd.title
  instance.description = cmd.description
  instance.category = cmd.category
  instance.enabled = cmd.enabled
  instance.run = cmd.run
  return instance
end

---Return a command struct from either a raw table or existing struct.
---@param cmd table
---@return Command
function Command.from(cmd)
  if Command.is(cmd) then
    return cmd
  end
  return Command:new(cmd)
end

return Command
