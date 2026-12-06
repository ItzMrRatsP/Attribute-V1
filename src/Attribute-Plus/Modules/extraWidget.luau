local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Flux = require(script.Parent.Parent.Packages.Flux)

const NEW = Flux.new

export type ExtraSession = {
	id: string,
	title: string,
	render: () -> Instance,
}

local extraWidget = {
	enabled = Flux(false),
	title = Flux("Attribute Editor"),
	session = Flux(nil :: ExtraSession?),
	isDragging = Flux(false),
	widget = nil :: DockWidgetPluginGui?,
}

local activeMove: ((pos: Vector2) -> ())? = nil
local dragConnections: { RBXScriptConnection } = {}

local function clearDragConnections(): ()
	for _, conn in dragConnections do
		conn:Disconnect()
	end
	table.clear(dragConnections)
end

function extraWidget.stopDrag(): ()
	clearDragConnections()
	activeMove = nil
	if extraWidget.isDragging:peek() then
		extraWidget.isDragging:set(false)
	end
end

function extraWidget.notifyMove(pos: Vector2): ()
	if activeMove then
		activeMove(pos)
	end
end

function extraWidget.getMousePosition(fallbackInput: InputObject?): Vector2
	if extraWidget.widget and extraWidget.widget.Enabled then
		return extraWidget.widget:GetRelativeMousePosition()
	end
	if fallbackInput then
		return Vector2.new(fallbackInput.Position.X, fallbackInput.Position.Y)
	end
	return Vector2.zero
end

function extraWidget.beginDrag(input: InputObject?, onMove: (pos: Vector2) -> ()): ()
	extraWidget.stopDrag()
	activeMove = onMove
	extraWidget.isDragging:set(true)

	onMove(extraWidget.getMousePosition(input))

	if input then
		table.insert(
			dragConnections,
			input.Changed:Connect(function(): ()
				local state = input.UserInputState
				if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
					extraWidget.stopDrag()
				end
			end)
		)
	end

	table.insert(
		dragConnections,
		UserInputService.InputEnded:Connect(function(ended: InputObject): ()
			if ended.UserInputType == Enum.UserInputType.MouseButton1 then
				extraWidget.stopDrag()
			end
		end)
	)

	if extraWidget.widget then
		table.insert(
			dragConnections,
			extraWidget.widget.WindowFocusReleased:Connect(function(): ()
				extraWidget.stopDrag()
			end)
		)
	end

	table.insert(
		dragConnections,
		RunService.PreRender:Connect(function(): ()
			if input then
				local state = input.UserInputState
				if state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
					extraWidget.stopDrag()
					return
				end
			end
			if extraWidget.widget and extraWidget.widget.Enabled and activeMove then
				activeMove(extraWidget.widget:GetRelativeMousePosition())
			end
		end)
	)
end

function extraWidget.createDragShield(): TextButton
	return NEW("TextButton") {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 4000, 1, 4000),
		BackgroundTransparency = 1,
		Text = "",
		ZIndex = 10000,
		Visible = extraWidget.isDragging,

		MouseButton1Up = function(): ()
			extraWidget.stopDrag()
		end,

		InputEnded = function(input: InputObject): ()
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				extraWidget.stopDrag()
			end
		end,

		InputChanged = function(input: InputObject): ()
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				extraWidget.notifyMove(Vector2.new(input.Position.X, input.Position.Y))
			end
		end,
	}
end

function extraWidget.open(id: string, sessionTitle: string, render: () -> Instance): ()
	extraWidget.stopDrag()
	extraWidget.title:set(sessionTitle)
	extraWidget.session:set({
		id = id,
		title = sessionTitle,
		render = render,
	}, true)
	extraWidget.enabled:set(true, true)
end

function extraWidget.close(): ()
	extraWidget.stopDrag()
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

return extraWidget
