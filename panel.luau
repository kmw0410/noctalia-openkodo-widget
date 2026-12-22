local view = require("./view.luau")
local opened = false
noctalia.state.watch("usage", function(state) if opened then panel.render(view.tree(state)) end end)
function onOpen() opened = true; panel.render(view.tree(noctalia.state.get("usage"))) end
function onClose() opened = false end
