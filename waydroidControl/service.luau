local function trim(s)
   return s:match( "^%s*(.-)%s*$")
end

function fetchWaydroidState()
	waydroidState = {}

	waydroidState["Session"] = "Offline"
	waydroidState["Container"] = "Offline"
	waydroidState["IP address"] = "N/A"

	noctalia.runAsync(
		"waydroid status",
		function(result)

			if result.exitCode == 0 or result.exitCode == 1 then
				for line in (result.stdout .. "\n"):gmatch("(.-)\r?\n") do
					waydroidState[line:split(":")[1]] = trim(line:split(":")[2])
				end

				noctalia.state.set("wd.session", waydroidState["Session"])
				noctalia.state.set("wd.ip", waydroidState["IP address"])

				noctalia.state.set("wd.container", waydroidState["State"] or waydroidState["Container"])

			end
		end
	)
end

function update()
	fetchWaydroidState()

	noctalia.setUpdateInterval(2000)
end

update()
