-- Theme-local: restored by Omarchy's defaults on the next theme reload.
local active = { colors = { "rgba(ff2e63ee)", "rgba(22d3eeee)", "rgba(e879ffcc)" }, angle = 45 }
hl.config({
  general = { border_size = 2, col = { active_border = active, inactive_border = "rgba(1b2133cc)" } },
  decoration = { rounding = 3, shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(020305aa)" } },
  group = {
    col = { border_active = active, border_inactive = "rgba(1b2133cc)" },
    groupbar = { text_color = "rgb(f5f8ff)", text_color_inactive = "rgb(8b95a6)",
      col = { active = "rgba(3d1226ee)", inactive = "rgba(0e1220ee)" } },
  },
})

-- Shared application and cursor integration.
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
