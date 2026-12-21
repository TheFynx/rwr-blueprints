-- Read the current Omarchy theme spec and apply it to FynxVim.
local M = {}

local function theme_file()
  return vim.fn.expand "~/.local/state/omarchy/current/theme/neovim.lua"
end

local function normalize(spec)
  local copy = vim.deepcopy(spec)
  if copy[1] == "omacom/aether.nvim" then
    -- The installed checkout and all-themes.lua use the bjarneo remote.
    copy[1] = "bjarneo/aether.nvim"
  end
  return copy
end

---Read the Omarchy theme file.
---@return table[] specs, string colorscheme
function M.read()
  local specs = {}
  local colorscheme = "astrotheme"
  local file = theme_file()
  if vim.fn.filereadable(file) ~= 1 then return specs, colorscheme end
  local chunk = loadfile(file)
  if not chunk then return specs, colorscheme end
  local ok, result = pcall(chunk)
  if not ok or type(result) ~= "table" then return specs, colorscheme end
  for _, spec in ipairs(result) do
    if type(spec) == "table" then
      local name = spec[1]
      if (name == "LazyVim/LazyVim" or name == "LazyVim") and type(spec.opts) == "table" then
        if type(spec.opts.colorscheme) == "string" then colorscheme = spec.opts.colorscheme end
      elseif name and name ~= "LazyVim/LazyVim" and name ~= "LazyVim" then
        table.insert(specs, normalize(spec))
      end
    end
  end
  return specs, colorscheme
end

local function module_for(spec)
  if type(spec.name) == "string" then return spec.name end
  local repo = type(spec[1]) == "string" and spec[1] or ""
  local tail = repo:match "([^/]+)$" or repo
  return (tail:gsub("%.nvim$", ""))
end

---Apply the current Omarchy theme to the running Neovim instance.
---@return string|nil colorscheme
function M.apply()
  local specs, colorscheme = M.read()
  if colorscheme == "astrotheme" then return nil end

  pcall(function() require("lazy.core.loader").colorscheme(colorscheme) end)
  for _, spec in ipairs(specs) do
    local name = module_for(spec)
    if name ~= "" and type(spec.opts) == "table" then
      local ok, plugin = pcall(require, name)
      if ok and type(plugin) == "table" and type(plugin.setup) == "function" then pcall(plugin.setup, spec.opts) end
    end
  end

  local astroui_ok, astroui = pcall(require, "astroui")
  if astroui_ok then astroui.config.colorscheme = colorscheme end
  if not pcall(vim.cmd.colorscheme, colorscheme) then
    pcall(vim.cmd.colorscheme, "astrotheme")
    return nil
  end
  return colorscheme
end

return M
