local pending = false
local function status(message, code)
  noctalia.state.set("usage", { error = message, status = code })
end

function update()
  noctalia.setUpdateInterval(math.clamp(tonumber(noctalia.getConfig("interval")) or 60, 30, 3600) * 1000)
  if pending then return end
  pending = true
  local backend = noctalia.getConfig("credential_backend") or "secret_service"
  local command
  if backend == "kwallet" then
    command = { noctalia.getConfig("kwallet_tool") or "kwallet-query", "-f", "Passwords", "-r", "noctalia-openkodo-api-key", noctalia.getConfig("wallet_name") or "kdewallet" }
  else
    command = { noctalia.getConfig("secret_tool") or "secret-tool", "lookup", "service", "noctalia-openkodo", "account", "api-key" }
  end
  local started = noctalia.runAsync(command, function(result)
    if result.exitCode ~= 0 or result.timedOut then
      pending = false
      if result.timedOut then
        status("error.timeout")
      elseif result.stderr and result.stderr ~= "" then
        status("error.keyring")
      else
        status("error.missing")
      end
      return
    end
    local key = noctalia.string.trim(result.stdout or "")
    if key == "" or string.find(key, "[\r\n]") then
      pending = false
      status("error.invalid")
      return
    end
    local accepted = noctalia.http({
      url = "https://api.openkodo.ai/api/plugin/usage",
      method = "GET",
      headers = { "Accept: application/json", "Authorization: Bearer " .. key },
      follow_redirects = false,
    }, function(response)
      pending = false
      if not response.ok or response.status ~= 200 then
        if response.status == 401 or response.status == 403 then
          status("error.auth")
        elseif response.status == 429 then
          status("error.rate")
        else
          status("error.http", response.status or 0)
        end
        return
      end
      local data = noctalia.json.decode(response.body or "")
      if type(data) ~= "table" or data.api_version ~= 1 then
        status("error.response")
        return
      end
      noctalia.state.set("usage", { data = data })
    end)
    if not accepted then pending = false; status("error.network") end
  end, 60000)
  if not started then pending = false; status("error.credential_tool") end
end
function onResume() update() end
function onConfigChanged() update() end
function onIpc(event) if event == "refresh" then update() end end
noctalia.state.watch("usage.command", function(command)
  if type(command) ~= "table" then return end
  noctalia.state.set("usage.command", nil)
  if command.action == "refresh" then update() end
end)
