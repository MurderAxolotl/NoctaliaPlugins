function wdDispatch_powerOn()
	if noctalia.getConfig('showFrameOnBoot') then
		noctalia.runAsync("waydroid session start & waydroid show-full-ui")

	else
		noctalia.runAsync("waydroid session start")
	end
end

function wdDispatch_powerOff()
	noctalia.runAsync("waydroid session stop")
end

function wdDispatch_cast()
	noctalia.runAsync("waydroid show-full-ui")
end

function wdDispatch_googleAssist()
	local gvaMode = noctalia.getConfig('gvaInteractionMode')

	if gvaMode == "pop_full_ui" or gvaMode == "" then
		noctalia.runAsync('waydroid app intent android.intent.action.VOICE_COMMAND "" && waydroid show-full-ui')

	elseif gvaMode == "headless" then
		noctalia.runAsync('waydroid app intent android.intent.action.VOICE_COMMAND ""')

	else
		noctalia.notifyError("WaydroidStatus", "Failed to start GVA. Check plugin settings!")
	end

	-- noctalia.runAsync("waydroid show-full-ui")
end

function wdDispatch_shell()
	noctalia.runInTerminal("sudo waydroid shell")
end

function wdDispatch_sc()
	noctalia.togglePanel("murderaxolotl/waydroidControl:wayconf")
end

function render()
	local controlBlockPoweredOff = ui.row({ justify = "center", align="center", gap = 10, padding = 8, fill = "surface_container/0.4", radius = 8 }, {
		ui.button({ glyph = "power", glyphSize = 20, controlSize = "md", onClick = wdDispatch_powerOn, tooltip = "Start Waydroid" })
	})

	local controlBlock = ui.row({ justify = "center", align="center", gap = 10, padding = 8, fill = "surface_container/0.4", radius = 8 }, {
		ui.button({ glyph = "power", glyphSize = 20, controlSize = "md", onClick = wdDispatch_powerOff, variant = "destructive", tooltip = "Power off" }),
		ui.button({ glyph = "microphone", glyphSize = 20, controlSize = "md", onClick = wdDispatch_googleAssist, tooltip = "Voice Assistant" }),
		ui.button({ glyph = "cast", glyphSize = 20, controlSize = "md", onClick = wdDispatch_cast, tooltip = "Full UI" }),
		ui.button({ glyph = "terminal", glyphSize = 20, controlSize = "md", onClick = wdDispatch_shell, tooltip = "Android shell" }),
		ui.button({ glyph = "settings", glyphSize = 20, controlSize = "md", onClick = wdDispatch_sc, tooltip = "Waydroid settings"})
	})

	local ipBlock = ui.column({ align = "center" }, {
		ui.label({ text = `IP Address: {noctalia.state.get('wd.ip')}` })
	})

	local ipBlockPoweredOff = ui.column({ align = "center" }, {
		ui.label({ text = 'Start Waydroid for more features', color = "on_surface/0.7" })
	})

	if noctalia.state.get("wd.container") == "RUNNING" or noctalia.state.get("wd.container") == "Insufficent privileges to control waydroid" then
		container_colour = "primary"
		container_hover  = "Running"

	elseif noctalia.state.get("wd.container") == "FROZEN" then
		container_colour = "tertiary/0.7"
		container_hover  = "Frozen"

	else
		container_colour = "primary/0.3"
		container_hover  = "Stopped"
	end

	if noctalia.state.get("wd.session") == "RUNNING" then
		if noctalia.state.get("wd.container") == "FROZEN" then
			session_colour = "tertiary/0.7"
			session_hover  = "Frozen"
		else
			session_colour = "primary"
			session_hover  = "Running"
		end

	else
		session_colour = "primary/0.3"
		session_hover  = "Stopped"
	end

	local renderFrame = {
		ui.column({ gap = 10, padding = 8, fill = "surface_container/0.4", radius = 8 }, {
			-- ui.row({ align = "center" }, {
				ui.column({ align = "stretch", padding = 13 }, {
					ui.row({ align = "center", minWidth = 64 }, {
						ui.glyph({ name = "server-2", size = 50, color = container_colour }),
						ui.column({ padding = 4 }, {
							ui.label({ text = "Container", fontSize = 14, color = "on_surface" }),
							ui.label({ text = container_hover, fontSize = 12, color = "on_surface/0.6" })
						})
					})
				}),
				ui.column({ align = "stretch", padding = 13 }, {
					ui.row({ align = "center" }, {
						ui.glyph({ name = "user-square-rounded", size = 50, color = session_colour }),
						ui.column({ padding = 4 }, {
							ui.label({ text = "Session", fontSize = 14, color = "on_surface" }),
							ui.label({ text = session_hover, fontSize = 12, color = "on_surface/0.6" })
						})
					})
				}),
			-- }),
		})
	}


	if noctalia.state.get("wd.session") == "RUNNING" then
		table.insert(renderFrame, controlBlock)
		table.insert(renderFrame, ipBlock)

	elseif noctalia.state.get("wd.session") == "STOPPED" then
		table.insert(renderFrame, controlBlockPoweredOff)
		table.insert(renderFrame, ipBlockPoweredOff)
	end

	panel.render(ui.column({ gap = 6, padding = 3 }, renderFrame))
end

function onOpen(_Context) render() end

noctalia.state.watch("wd.container", render)
noctalia.state.watch("wd.session", render)
noctalia.state.watch("wd.ip", render)
