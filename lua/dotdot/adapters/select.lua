---@class SelectAdapter
local SelectAdapter = {}
SelectAdapter.__index = SelectAdapter

---Create a new vim.ui.select adapter instance.
---@return SelectAdapter
function SelectAdapter:new()
  local instance = setmetatable({}, SelectAdapter)
  return instance
end

---Check if vim.ui.select is available (always true in Neovim).
---@return boolean
function SelectAdapter:is_available()
  return true
end

---Open the vim.ui.select picker for command items.
---@param items table[]
---@param opts table|nil
---@param on_choice fun(item: table)
function SelectAdapter:open(items, opts, on_choice)
  local digits = #tostring(#items)

  ---Render a plain-text label for an item.
  ---@param item table
  ---@return string
  local function format_label(item)
    local cmd = item and item.command or {}
    local parts = {}
    local title = item.label or cmd.title or ""
    if title ~= "" then
      table.insert(parts, title)
    end
    local category = cmd.category or item.category
    if category and category ~= "" then
      table.insert(parts, "[" .. category .. "]")
    end
    local description = cmd.description or item.description
    if description and description ~= "" then
      table.insert(parts, "- " .. description)
    end
    return table.concat(parts, " ")
  end

  vim.ui.select(items, {
    prompt = (opts and opts.prompt) or "dotdot",
    kind = "dotdot",
    format_item = function(item)
      local idx = 0
      for i, v in ipairs(items) do
        if v == item then
          idx = i
          break
        end
      end
      local prefix = string.format("%0" .. digits .. "d. ", idx)
      return prefix .. format_label(item)
    end,
  }, function(item)
    if item then
      on_choice(item)
    end
  end)
end

return SelectAdapter
