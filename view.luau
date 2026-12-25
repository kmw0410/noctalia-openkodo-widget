local M = {}
local mono = "JetBrains Mono"
function M.percent(value)
  if type(value) ~= "number" then return "--" end
  return string.format("%.1f%%", math.clamp(value, 0, 100))
end
local function meter(label, value, reset)
  local valid = type(value) == "number"
  local pct = valid and math.clamp(value, 0, 100) or 0
  local color = pct >= 90 and "#ff6a3d" or "primary"
  return ui.column({ gap = 5 }, {
    ui.row({ justify = "space_between", align = "center" }, {
      ui.label({ text = label, color = "on_surface", fontSize = 13 }),
      ui.label({ text = noctalia.tr("usage.used", { value = M.percent(value) }), color = color, fontSize = 13, fontWeight = "medium", fontFamily = mono }),
    }),
    ui.progress({ progress = pct / 100, fill = "on_surface", track = "on_surface_variant/0.2", height = 6, radius = 3 }),
    ui.label({ text = reset and noctalia.tr("usage.reset", { time = string.gsub(string.gsub(reset, "T", " "), "Z", " UTC") }) or noctalia.tr("usage.no_reset"), color = "on_surface_variant", fontSize = 10, fontFamily = mono }),
  })
end
function M.tree(state, opts)
  local data = state and state.data
  local refreshHovered = opts and opts.refreshHovered
  local refreshed = opts and opts.refreshed
  local children = {
    ui.row({ align = "center", justify = "space_between" }, {
      ui.column({ align = "start", gap = 3 }, {
        ui.row({ align = "center", gap = 12 }, {
          ui.image({ path = "logo.svg", width = 24, height = 24 }),
          ui.image({ path = noctalia.isDarkMode() and "wordmark-dark.svg" or "wordmark-light.svg", width = 98, height = 23, fit = "contain" }),
        }),
        ui.row({ align = "center", gap = 2 }, {
          ui.row({ align = "center", justify = "center", padding = 2, onClick = "onRefresh", onHover = "onRefreshHover", tooltip = noctalia.tr("usage.refresh_now") }, {
            ui.glyph({ name = "refresh", size = 12, color = refreshHovered and "primary" or "on_surface_variant" }),
          }),
          ui.label({ text = refreshed and noctalia.tr("usage.refreshed") or noctalia.tr("usage.refresh", { seconds = tostring(math.clamp(tonumber(noctalia.getConfig("interval")) or 60, 30, 3600)) }), color = refreshed and "primary" or "on_surface_variant/0.7", fontSize = 10 }),
        }),
      }),
      ui.label({ text = data and (data.plan or "") or "", color = "on_surface_variant", fontSize = 12 }),
    }),
    ui.separator({ color = "on_surface_variant/0.2", thickness = 1, spacing = 0 }),
  }
  if not data then
    table.insert(children, ui.label({ text = state and state.error and noctalia.tr(state.error, { status = tostring(state.status or 0) }) or noctalia.tr("usage.loading"), color = "on_surface_variant", fontSize = 12, maxLines = 3 }))
  else
    table.insert(children, meter(noctalia.tr("usage.five_hours"), data.window_5h_used_pct, data.resets_5h_at))
    table.insert(children, meter(noctalia.tr("usage.seven_days"), data.window_7d_used_pct, data.resets_7d_at))
    table.insert(children, meter(noctalia.tr("usage.monthly"), data.plan_used_pct, data.period_end))
  end
  return ui.column({ padding = 14, gap = 12 }, children)
end
return M
