-- Theme-local: restored by Omarchy's defaults on the next theme reload.
local active = { colors = { "rgba(ff9a3cee)", "rgba(22d3eeee)", "rgba(ffd23fcc)" }, angle = 45 }
hl.config({
  general = { border_size = 2, col = { active_border = active, inactive_border = "rgba(33261acc)" } },
  decoration = { rounding = 3, shadow = { enabled = true, range = 18, render_power = 3, color = "rgba(030202aa)" } },
  group = {
    col = { border_active = active, border_inactive = "rgba(33261acc)" },
    groupbar = { text_color = "rgb(fbf7f1)", text_color_inactive = "rgb(9a8f80)",
      col = { active = "rgba(3d2412ee)", inactive = "rgba(14100bee)" } },
  },
})

-- Shared application and cursor integration.
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
