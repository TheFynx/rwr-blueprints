-- Follow the current Omarchy theme without loading LazyVim.
local omarchy_theme = require "config.omarchy_theme"

local specs, colorscheme = omarchy_theme.read()
for _, spec in ipairs(specs) do
  spec.lazy = false
  spec.priority = spec.priority or 1000
end

table.insert(specs, {
  "AstroNvim/astroui",
  opts = { colorscheme = colorscheme },
})

return specs
