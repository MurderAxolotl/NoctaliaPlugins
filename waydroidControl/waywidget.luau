local function render()
	local icon    = "phone"

	barWidget.setGlyph(`{icon}`)
end

function update()
  noctalia.setUpdateInterval(15000)
  render()
end

function onClick()
	noctalia.togglePanel("murderaxolotl/waydroidControl:waypanel")
end

update()
