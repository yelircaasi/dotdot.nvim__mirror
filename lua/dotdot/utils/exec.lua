local M = {}

---Execute a selected command safely.
---@param item table|nil
---@param ctx table
function M.execute(item, ctx)
  if not item or not item.command then
    return
  end

  local ok, err = pcall(item.command.run, ctx)
  if not ok then
    vim.notify(string.format("dotdot: command '%s' failed: %s", item.command.id, err), vim.log.levels.ERROR)
    return
  end
end

return M
