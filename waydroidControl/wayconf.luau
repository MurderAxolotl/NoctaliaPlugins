function wdDispatch_sc()
	noctalia.togglePanel("murderaxolotl/waydroidControl:waypanel")
end

function wdDispatch_apply()
	if noctalia.getConfig('showFrameOnBoot') then
		noctalia.runAsync("waydroid session stop && waydroid session start && waydroid show-full-ui")
	else
		noctalia.runAsync("waydroid session stop && waydroid session start")
	end

	noctalia.notify("Applied changes, restarting Waydroid")
end

function fetchWaydroidConfiguration()
	noctalia.runAsync(
		"waydroid prop get persist.waydroid.multi_windows",
		function(result)
			if result.exitCode == 0 then
				-- Get the first line from the waydroid prop command. If it's blank, it's using an unset/default
				if result.stdout:find("true") then
					noctalia.state.set("wp.cf.multi_windows", true)

				else
					noctalia.state.set("wp.cf.multi_windows", false)

				end
			end
		end
	)

	noctalia.runAsync(
		"waydroid prop get persist.waydroid.suspend",
		function(result)
			if result.exitCode == 0 then
				-- Get the first line from the waydroid prop command. If it's blank, it's using an unset/default
				if result.stdout:find("false") then
					noctalia.state.set("wp.cf.suspend", false)

				else
					noctalia.state.set("wp.cf.suspend", true) -- Backwards because default is TRUE

				end
			end
		end
	)

	noctalia.runAsync(
		"waydroid prop get persist.waydroid.uevent",
		function(result)
			if result.exitCode == 0 then
				-- Get the first line from the waydroid prop command. If it's blank, it's using an unset/default
				if result.stdout:find("true") then
					noctalia.state.set("wp.cf.usb", true)

				else
					noctalia.state.set("wp.cf.usb", false)

				end
			else
				noctalia.log(result.exitCode)
			end
		end
	)

	-- Make sure none of the state values are blank (which can happen if the exit code is not 0)

	if noctalia.state.get("wp.cf.multi_windows") == nil then
		noctalia.state.set("wp.cf.multi_windows", false)
	end

	if noctalia.state.get("wp.cf.suspend") == nil then
		noctalia.state.set("wp.cf.suspend", true)
	end

	if noctalia.state.get("wp.cf.usb") == nil then
		noctalia.state.set("wp.cf.usb", false)
	end

end

function multi_windows(value)
	noctalia.runAsync(`waydroid prop set persist.waydroid.multi_windows {value}`, render)
end

function suspend(value)
	noctalia.runAsync(`waydroid prop set persist.waydroid.suspend {value}`, render)
end

function udev(value)
	noctalia.runAsync(`waydroid prop set persist.waydroid.uevent {value}`, render)
end

function render(context)
	noctalia.log(tostring(noctalia.state.get("wp.cf.multi_windows")))
	noctalia.log(tostring(noctalia.state.get("wp.cf.suspend")))
	noctalia.log(tostring(noctalia.state.get("wp.cf.usb")))

	renderFrame = {
		ui.column({ gap = 10, padding = 8, fill = "surface_container/0.4", radius = 8 }, {
			ui.row({ justify = "space_between", align="center", gap = 10, padding = 1 }, {
				ui.button({ glyph = "chevron-left", glyphSize = 20, controlSize = "sm", onClick = wdDispatch_sc, tooltip = "Return"}),
				ui.button({ glyph = "reload", glyphSize = 20, controlSize = "sm", onClick = wdDispatch_apply, tooltip = "Apply (reboot Android)"})
			}),

			ui.row({ justify = "space_between", align="center", gap = 10, padding = 8 }, {
				ui.column({ padding = 1 }, {
					ui.label({ text = "Desktop Integration" }),
					ui.label({ text = "Show apps as separate windows", fontSize = 10, color = "on_surface/0.5" })
				}),

				ui.toggle({ checked = noctalia.state.get("wp.cf.multi_windows"), onChange = multi_windows })
			}),

			ui.row({ justify = "space_between", align="center", gap = 10, padding = 8 }, {
				ui.column({ padding = 1 }, {
					ui.label({ text = "Auto Suspend" }),
					ui.label({ text = "Allow Waydroid to sleep when idle", fontSize = 10, color = "on_surface/0.5" })
				}),

				ui.toggle({ checked = noctalia.state.get("wp.cf.suspend"), onChange = suspend })
			}),

			ui.row({ justify = "space_between", align="center", gap = 10, padding = 8 }, {
				ui.column({ padding = 1 }, {
					ui.label({ text = "USB Passthrough" }),
					ui.label({ text = "Give new USB devices to Waydroid", fontSize = 10, color = "on_surface/0.5" })
				}),

				ui.toggle({ checked = noctalia.state.get("wp.cf.usb"), onChange = udev })
			}),
		}),

		ui.column({ align = "center" }, {
			ui.label({ text = "Restart Waydroid to apply changes", color = "on_surface/0.5", fontSize = 10 })
		})
	}

	panel.render(ui.column({ gap = 6, padding = 3 }, renderFrame))
	fetchWaydroidConfiguration();
end

function onOpen(_Context) fetchWaydroidConfiguration(); render() end

noctalia.state.watch("wd.cf.multi_windows", render)
noctalia.state.watch("wd.cf.suspend", render)
noctalia.state.watch("wd.cf.usb", render)
