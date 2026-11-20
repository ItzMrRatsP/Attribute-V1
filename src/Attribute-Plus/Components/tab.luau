local Flux = require(script.Parent.Parent.Packages.Flux)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
-- local viewport = require(script.Parent.Parent.Modules.viewport)

local HEIGHT_PADDING = 30
local TOP_PADDING = 10
local SPACE_IN_BETWEEN = 10
local SPEED, DAMPING = 4.5, 1
local CORNER_RADIUS = UDim.new(0.075, 0)
local TAB_SIZE_REDUCE = 0.02

const NEW = Flux.new
const FOR_PAIRS = Flux.forValue
const SPRING = Flux.spring

return function(tabs: { id: string, component: () -> () }): Frame
	local openTab = Flux("Attributes")
	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		{
			NEW("Frame") {
				Size = UDim2.new(1, 0, 0, HEIGHT_PADDING),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, TOP_PADDING),

				{
					NEW("UIListLayout") {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0.01, 0),
					},

					FOR_PAIRS(tabs, function(k, tab)
						local mouseHover = Flux(false)
						local button = NEW("TextButton") {
							Size = UDim2.fromScale((1 / #tabs) - TAB_SIZE_REDUCE, 1),
							TextScaled = true,
							TextColor3 = studioColors.MainText,
							Text = tab.id,

							BackgroundColor3 = SPRING(
								Flux(function()
									return if openTab() == tab.id
										then studioColors.MainButton
										else studioColors.Button
								end),

								SPEED,
								DAMPING
							),

							MouseEnter = function()
								mouseHover:set(true)
							end,
							MouseLeave = function()
								mouseHover:set(false)
							end,

							Activated = function()
								openTab:set(tab.id)
							end,

							{
								NEW("UITextSizeConstraint") {
									MinTextSize = 1,
									MaxTextSize = 18,
								},

								NEW("UICorner") {
									CornerRadius = CORNER_RADIUS,
								},

								NEW("Frame") {
									Size = UDim2.fromScale(1, 1),
									BackgroundColor3 = Color3.fromRGB(255, 255, 255),

									BackgroundTransparency = Flux(function()
										return if mouseHover()
												and openTab() ~= tab.id
											then 0.65
											else 1
									end),

									{
										NEW("UICorner") {
											CornerRadius = CORNER_RADIUS,
										},
									},
								},
							},
						}

						return button
					end),
				},
			},

			NEW("Frame") {
				Size = UDim2.new(1, 0, 1, -(HEIGHT_PADDING + TOP_PADDING + SPACE_IN_BETWEEN)),
				Position = UDim2.fromOffset(0, HEIGHT_PADDING + TOP_PADDING + SPACE_IN_BETWEEN),

				BackgroundTransparency = 1,

				{
					FOR_PAIRS(tabs, function(key, value): Frame
						return NEW("Frame") {
							BackgroundTransparency = 1,
							Size = UDim2.fromScale(1, 1),
							Visible = Flux(function()
								return openTab() == value.id
							end),

							{
								value.component(),
							},
						}
					end),
				},
			},
		},
	}
end
