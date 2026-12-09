-- Theme-local: restored by Omarchy's defaults on the next theme reload.
local active = { colors = { "rgba(4ade80ee)", "rgba(2f7bffee)", "rgba(f5a623cc)" }, angle = 45 }
hl.config({
  general = { border_size = 2, col = { active_border = active, inactive_border = "rgba(123425cc)" } },
  decoration = { rounding = 3, shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(020403aa)" } },
  group = {
    col = { border_active = active, border_inactive = "rgba(123425cc)" },
    groupbar = { text_color = "rgb(f4fbf5)", text_color_inactive = "rgb(8aa393)",
      col = { active = "rgba(123f24ee)", inactive = "rgba(0b1a12ee)" } },
  },
})

-- Shared application and cursor integration.
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
