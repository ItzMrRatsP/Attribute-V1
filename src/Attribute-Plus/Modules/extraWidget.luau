local Flux = require(script.Parent.Parent.Packages.Flux)

export type ExtraSession = {
	id: string,
	title: string,
	render: () -> Instance,
}

local extraWidget = {
	enabled = Flux(false),
	title = Flux("Attribute Editor"),
	session = Flux(nil :: ExtraSession?),
	widget = nil :: DockWidgetPluginGui?,
}

function extraWidget.open(id: string, sessionTitle: string, render: () -> Instance): ()
	extraWidget.title:set(sessionTitle)
	extraWidget.session:set({
		id = id,
		title = sessionTitle,
		render = render,
	}, true)
	extraWidget.enabled:set(true, true)
end

function extraWidget.close(): ()
	extraWidget.enabled:set(false, true)
	extraWidget.session:set(nil)
end

function extraWidget.toggle(id: string, sessionTitle: string, render: () -> Instance): ()
	local current = extraWidget.session:peek()
	if extraWidget.enabled:peek() and current and current.id == id then
		extraWidget.close()
	else
		extraWidget.open(id, sessionTitle, render)
	end
end

function extraWidget.getMousePosition(fallbackInput: InputObject?): Vector2
	if extraWidget.widget then
		return extraWidget.widget:GetRelativeMousePosition()
	end
	if fallbackInput then
		return Vector2.new(fallbackInput.Position.X, fallbackInput.Position.Y)
	end
	return Vector2.zero
end

return extraWidget
