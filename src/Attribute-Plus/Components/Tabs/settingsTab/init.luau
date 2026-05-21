local Fusion = require(script.Parent.Parent.Parent.Packages.Fusion)
local clamps = require(script.Parent.Parent.Parent.Modules.clamps)
local settings = require(script.Parent.Parent.Parent.Modules.settings)
local settingsDirectory = require(script.settingsDirectory)
local settingsDisplayString = require(script.Parent.Parent.Parent.Modules.settingsDisplayString)
local studioColors = require(script.Parent.Parent.Parent.Modules.studioColors)
local types = require(script.Parent.Parent.Parent.Modules.types)

local peek = Fusion.peek
local TEXT_X_SIZE = 0.75
-- local X_PADDING = 0.05

return function(mainScope: types.scope)
	-- TODO: Create the settings tab for the plugin settings
	local mainFrame = mainScope:New("TextButton") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		[Fusion.Children] = {
			mainScope:New("UIListLayout") {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0.01, 0),
			},
		},
	}

	for key, value in peek(settings) do
		local typeofValue = typeof(value)

		local typeRegistry = settingsDirectory[typeofValue]
		if not typeRegistry then
			continue
		end

		local isMouseHovered = mainScope:Value(false)
		local container = mainScope:New("Frame") {
			Size = UDim2.fromScale(0.975, 0.045),
			BackgroundColor3 = studioColors.BackgroundColor,
			BackgroundTransparency = 0.65,

			[Fusion.Children] = {
				mainScope:New("TextButton") {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = mainScope:Spring(
						mainScope:Computed(function(use)
							return if use(isMouseHovered) then 0.75 else 1
						end),
						20,
						0.85
					),

					[Fusion.OnEvent("MouseEnter")] = function()
						isMouseHovered:set(true)
					end,

					[Fusion.OnEvent("MouseLeave")] = function()
						isMouseHovered:set(false)
					end,

					[Fusion.Children] = {
						mainScope:New("UIPadding") {
							PaddingLeft = UDim.new(0, 15),
						},
						mainScope:New("UIListLayout") {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
						},

						mainScope:New("TextLabel") {
							Text = settingsDisplayString[key],
							TextScaled = true,
							-- Position = UDim2.fromScale(X_PADDING, 0),
							TextColor3 = studioColors.MainText,
							Size = UDim2.fromScale(TEXT_X_SIZE, 1),
							BackgroundTransparency = 1,
							TextXAlignment = Enum.TextXAlignment.Left,
							LayoutOrder = -1,

							[Fusion.Children] = {
								mainScope:New("UITextSizeConstraint") {
									MaxTextSize = 20,
								},
							},
						},

						mainScope:New("UICorner") {
							CornerRadius = UDim.new(0.05, 0),
						},

						typeRegistry(mainScope, key, clamps[key]),
					},
				},
			},
		}

		container.Parent = mainFrame
	end

	return mainFrame
end
