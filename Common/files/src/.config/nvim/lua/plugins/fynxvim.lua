-- FynxVim branding on top of pinned AstroNvim.
local function open_file_tree()
  require("neo-tree.command").execute { action = "focus", source = "filesystem", position = "left" }
end

local function startup_section()
  local stats = require("lazy.stats").stats()
  local ms = math.floor(stats.startuptime * 100 + 0.5) / 100
  return {
    align = "center",
    text = {
      { "⚡ FynxVim loaded ", hl = "footer" },
      { stats.loaded .. "/" .. stats.count, hl = "special" },
      { " plugins in ", hl = "footer" },
      { ms .. "ms", hl = "special" },
    },
  }
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      dashboard = {
        preset = {
          keys = {
            { key = "n", action = "<Leader>n", icon = "󰈔 ", desc = "New File  " },
            { key = "f", action = open_file_tree, icon = "󰉋 ", desc = "Open File  " },
            { key = "F", action = "<Leader>ff", icon = "󰈭 ", desc = "Fuzzy Find File  " },
            { key = "o", action = "<Leader>fo", icon = "󰈙 ", desc = "Recents  " },
            { key = "w", action = "<Leader>fw", icon = "󰈭 ", desc = "Find Word  " },
            { key = "'", action = "<Leader>f'", icon = "󰃀 ", desc = "Bookmarks  " },
            { key = "s", action = "<Leader>Sl", icon = "󰑓 ", desc = "Last Session  " },
          },
          header = table.concat({
            "██████   ██   ██  ███   ██ ██   ██ ",
            "██        ██ ██   ████  ██  ██ ██  ",
            "█████      ███    ██ ██ ██   ███   ",
            "██          ██    ██  ████  ██ ██  ",
            "██          ██    ██   ███ ██   ██ ",
            "",
            "███   ██ ██    ██ ██████ ███    ███",
            "████  ██ ██    ██   ██   ████  ████",
            "██ ██ ██ ██    ██   ██   ██ ████ ██",
            "██  ████  ██  ██    ██   ██  ██  ██",
            "██   ███   ████   ██████ ██      ██",
          }, "\n"),
        },
        sections = {
          { section = "header", padding = 5 },
          { section = "keys", gap = 1, padding = 3 },
          startup_section,
        },
      },
    },
  },
  {
    "AstroNvim/astrocore",
    opts = {
      commands = {
        FynxVersion = {
          function()
            local ok, version = pcall(function() return require("astronvim").version() end)
            local core = ok and version or "unknown"
            require("astrocore").notify(("FynxVim · AstroNvim %s"):format(core), vim.log.levels.INFO)
          end,
          desc = "Check FynxVim version",
        },
        FynxReload = { function() require("astrocore").reload() end, desc = "Reload FynxVim (Experimental)" },
        FynxUpdate = { function() require("astrocore").update_packages() end, desc = "Update FynxVim packages" },
      },
      mappings = {
        n = {
          ["<Leader>fa"] = {
            function()
              require("snacks").picker.files { dirs = { vim.fn.stdpath "config" }, desc = "Config Files" }
            end,
            desc = "Find FynxVim config files",
          },
        },
      },
    },
  },
}
