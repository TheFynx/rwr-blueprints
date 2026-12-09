-- Theme-local: restored by Omarchy's defaults on the next theme reload.
local active = { colors = { "rgba(e06bffee)", "rgba(8f3bffee)", "rgba(4fd6ffcc)" }, angle = 45 }
hl.config({
  general = { border_size = 2, col = { active_border = active, inactive_border = "rgba(2a1350cc)" } },
  decoration = { rounding = 3, shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(020106aa)" } },
  group = {
    col = { border_active = active, border_inactive = "rgba(2a1350cc)" },
    groupbar = { text_color = "rgb(faf5ff)", text_color_inactive = "rgb(9b8db0)",
      col = { active = "rgba(2a1350ee)", inactive = "rgba(150b24ee)" } },
  },
})

-- Shared application and cursor integration.
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
