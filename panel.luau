local view = require("./view.luau")
local opened = false
local refreshHovered = false
local refreshed = false
local refreshToken = 0
local function render(state)
  if opened then panel.render(view.tree(state or noctalia.state.get("usage"), { refreshHovered = refreshHovered, refreshed = refreshed })) end
end
noctalia.state.watch("usage", render)
function onOpen() opened = true; render() end
function onClose() opened = false; refreshHovered = false end
function onRefresh()
  noctalia.state.set("usage.command", { action = "refresh" })
  refreshed = true
  refreshToken = refreshToken + 1
  local token = refreshToken
  render()
  noctalia.runAsync({ "sleep", "2" }, function()
    if token == refreshToken then refreshed = false; render() end
  end)
end
function onRefreshHover(state) refreshHovered = state == "true"; render() end
