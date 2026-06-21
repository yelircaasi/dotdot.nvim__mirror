local M = {}

---Check plain case-insensitive substring containment.
---@param haystack string
---@param needle string
---@return boolean
local function contains_case_insensitive(haystack, needle)
  return haystack:lower():find(needle:lower(), 1, true) ~= nil
end

---Compute a simple subsequence-based fuzzy score.
---@param query string
---@param text string
---@return integer|nil
local function fuzzy_score(query, text)
  if query == "" then
    return 0
  end

  local q = query:lower()
  local t = text:lower()

  local qi = 1
  local score = 0
  local streak = 0

  for i = 1, #t do
    if qi > #q then
      break
    end
    if t:sub(i, i) == q:sub(qi, qi) then
      qi = qi + 1
      streak = streak + 1
      score = score + 10 + streak
    else
      streak = 0
    end
  end

  if qi <= #q then
    return nil
  end

  return score
end

---Rank commands by relevance to query and return picker items.
---@param commands table[]
---@param query string|nil
---@return table[]
function M.rank(commands, query)
  local out = {}
  local q = query or ""

  for _, cmd in ipairs(commands) do
    local label = cmd.title
    if cmd.category and cmd.category ~= "" then
      label = string.format("[%s] %s", cmd.category, label)
    end
    if cmd.description and cmd.description ~= "" then
      label = string.format("%s - %s", label, cmd.description)
    end

    local searchable = table.concat({
      cmd.title,
      cmd.description or "",
      cmd.category or "",
    }, " ")

    local score = 0
    if q ~= "" then
      local fuzzy = fuzzy_score(q, searchable)
      if not fuzzy and not contains_case_insensitive(searchable, q) then
        goto continue
      end
      score = score + (fuzzy or 20)
    end

    out[#out + 1] = {
      command = cmd,
      score = score,
      label = label,
    }

    ::continue::
  end

  -- Stable sort: pinned items first, then preserve original order.
  -- Items already arrive in user-defined order; only promote pinned entries.
  for i, item in ipairs(out) do
    item._index = i
  end
  table.sort(out, function(a, b)
    local a_pinned = a.command.pinned and true or false
    local b_pinned = b.command.pinned and true or false
    if a_pinned ~= b_pinned then
      return a_pinned
    end
    return a._index < b._index
  end)

  return out
end

return M
