local Flux = require(script.Parent.Parent.Parent.Packages.Flux)
local clamps = require(script.Parent.Parent.Parent.Modules.clamps)
local settings = require(script.Parent.Parent.Parent.Modules.settings)
local settingsDirectory = require(script.settingsDirectory)
local settingsDisplayString = require(script.Parent.Parent.Parent.Modules.settingsDisplayString)
local studioColors = require(script.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const SPRING = Flux.spring

local TEXT_X_SIZE = 0.75

return function(): TextButton
	-- TODO: Create the settings tab for the plugin settings
	local mainFrame = NEW("TextButton") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		{
			NEW("UIListLayout") {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0.01, 0),
			},
		},
	}

	for key, value in settings() do
		local typeofValue = typeof(value)
		local typeRegistry = settingsDirectory[typeofValue]
		if not typeRegistry then
			continue
		end

		local isMouseHovered = Flux(false)
		local container = NEW("Frame") {
			Size = UDim2.fromScale(0.975, 0.045),
			BackgroundColor3 = studioColors.BackgroundColor,
			BackgroundTransparency = 0.65,

			{
				NEW("TextButton") {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = SPRING(
						Flux(function(): number
							return if isMouseHovered() then 0.75 else 1
						end),
						4.5,
						0.85
					),

					MouseEnter = function()
						isMouseHovered:set(true)
					end,

					MouseLeave = function()
						isMouseHovered:set(false)
					end,

					{
						NEW("UIPadding") {
							PaddingLeft = UDim.new(0, 15),
						},
						NEW("UIListLayout") {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							VerticalAlignment = Enum.VerticalAlignment.Center,
							SortOrder = Enum.SortOrder.LayoutOrder,
						},

						NEW("TextLabel") {
							Text = settingsDisplayString[key],
							TextScaled = true,
							-- Position = UDim2.fromScale(X_PADDING, 0),
							TextColor3 = studioColors.MainText,
							Size = UDim2.fromScale(TEXT_X_SIZE, 1),
							BackgroundTransparency = 1,
							TextXAlignment = Enum.TextXAlignment.Left,
							LayoutOrder = -1,

							{
								NEW("UITextSizeConstraint") {
									MaxTextSize = 20,
								},
							},
						},

						NEW("UICorner") {
							CornerRadius = UDim.new(0.05, 0),
						},

						typeRegistry(key, clamps[key]),
					},
				},
			},
		}

		container.Parent = mainFrame
	end

	return mainFrame
end
