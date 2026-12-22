local view = require("./view.luau")
barWidget.setImage("logo.svg", false, 18, 18)
local function render(state)
  if state and state.data then
    local data = state.data
    local text = "5h " .. view.percent(data.window_5h_used_pct)
    if noctalia.getConfig("show_7d") then
      text = text .. "  ·  7d " .. view.percent(data.window_7d_used_pct)
    end
    if noctalia.getConfig("show_monthly") then
      text = text .. "  ·  " .. noctalia.tr("usage.monthly_short") .. " " .. view.percent(data.plan_used_pct)
    end
    barWidget.setText(text)
    barWidget.setTooltip("OpenKodo · " .. (data.plan or "") .. "\n" .. noctalia.tr("usage.five_hours") .. " " .. view.percent(data.window_5h_used_pct) .. " · " .. noctalia.tr("usage.seven_days") .. " " .. view.percent(data.window_7d_used_pct) .. " · " .. noctalia.tr("usage.monthly") .. " " .. view.percent(data.plan_used_pct))
  else
    barWidget.setText("--")
    barWidget.setTooltip(state and state.error and noctalia.tr(state.error, { status = tostring(state.status or 0) }) or noctalia.tr("usage.loading"))
  end
end
noctalia.state.watch("usage", render)
render(noctalia.state.get("usage"))

function onConfigChanged() render(noctalia.state.get("usage")) end
