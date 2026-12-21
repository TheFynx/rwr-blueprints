-- FynxVim branding and Omarchy theme follow helpers.
local M = {}

local function watch_omarchy_theme()
  local uv = vim.uv or vim.loop
  local scheduled = false
  local function reload_theme()
    if scheduled then return end
    scheduled = true
    vim.defer_fn(function()
      scheduled = false
      pcall(function() require("config.omarchy_theme").apply() end)
    end, 250)
  end

  local dir = vim.fn.expand "~/.local/state/omarchy/current"
  local watcher = uv.new_fs_event()
  if watcher then
    local ok = pcall(function() watcher:start(dir, {}, reload_theme) end)
    if not ok then
      watcher:close()
      watcher = nil
    end
  end
  M._theme_watcher = watcher

  local group = vim.api.nvim_create_augroup("FynxVimTheme", { clear = true })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "LazyReload",
    callback = reload_theme,
  })
end

function M.setup()
  local ok, astrocore = pcall(require, "astrocore")
  if ok and not astrocore._fynxvim_notify then
    local original = astrocore.notify
    astrocore._fynxvim_notify = true
    astrocore.notify = function(message, level, opts, force)
      opts = vim.tbl_deep_extend("force", { title = "FynxVim" }, opts or {})
      return original(message, level, opts, force)
    end
  end
  watch_omarchy_theme()
end

return M
