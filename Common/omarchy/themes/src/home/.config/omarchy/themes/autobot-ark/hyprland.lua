-- Theme-local: restored by Omarchy's defaults on the next theme reload.
local active = { colors = { "rgba(ff2b2bee)", "rgba(2f7bffee)", "rgba(38e0ffcc)" }, angle = 45 }
hl.config({
  general = { border_size = 2, col = { active_border = active, inactive_border = "rgba(1c2b45cc)" } },
  decoration = { rounding = 3, shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(010204aa)" } },
  group = {
    col = { border_active = active, border_inactive = "rgba(1c2b45cc)" },
    groupbar = { text_color = "rgb(f4f8ff)", text_color_inactive = "rgb(8898ae)",
      col = { active = "rgba(14264aee)", inactive = "rgba(0c1526ee)" } },
  },
})

-- Shared application and cursor integration.
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
