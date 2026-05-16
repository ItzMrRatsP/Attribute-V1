local Fusion = require(script.Parent.Parent.Packages.Fusion)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local types = require(script.Parent.Parent.Modules.types)
-- local viewport = require(script.Parent.Parent.Modules.viewport)

local HEIGHT_PADDING = 30
local TOP_PADDING = 10
local SPACE_IN_BETWEEN = 10
local SPEED, DAMPING = 20, 1
local CORNER_RADIUS = UDim.new(0.075, 0)
local TAB_SIZE_REDUCE = 0.02

local peek = Fusion.peek

return function(mainScope: types.scope, tabs: { types.tabs }): Frame
	local openTab = mainScope:Value("Instances")
	return mainScope:New("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		[Fusion.Children] = {
			mainScope:New("Frame") {
				Size = UDim2.new(1, 0, 0, HEIGHT_PADDING),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, TOP_PADDING),

				[Fusion.Children] = {
					mainScope:New("UIListLayout") {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0.01, 0),
					},

					mainScope:ForPairs(
						tabs,
						function(_, scope: types.scope, k, tab: types.tabs)
							local mouseHover = scope:Value(false)
							local button = scope:New("TextButton") {
								Size = UDim2.fromScale(
									(1 / #tabs) - TAB_SIZE_REDUCE,
									1
								),
								TextScaled = true,
								TextColor3 = studioColors.MainText,
								Text = tab.id,

								BackgroundColor3 = scope:Spring(
									scope:Computed(
										function(use)
											return if use(openTab)
													== tab.id
												then studioColors.MainButton
												else studioColors.Button
										end
									),

									SPEED,
									DAMPING
								),

								[Fusion.OnEvent("MouseEnter")] = function()
									mouseHover:set(true)
								end,
								[Fusion.OnEvent("MouseLeave")] = function()
									mouseHover:set(false)
								end,

								[Fusion.OnEvent("Activated")] = function()
									if peek(openTab) == tab.id then
										openTab:set("")
										return
									end

									openTab:set(tab.id)
								end,

								[Fusion.Children] = {
									scope:New("UITextSizeConstraint") {
										MinTextSize = 1,
										MaxTextSize = 18,
									},

									scope:New("UICorner") {
										CornerRadius = CORNER_RADIUS,
									},

									scope:New("Frame") {
										Size = UDim2.fromScale(1, 1),
										BackgroundColor3 = Color3.fromRGB(
											255,
											255,
											255
										),

										BackgroundTransparency = scope:Computed(
											function(use)
												return if use(mouseHover)
														and use(openTab)
															~= tab.id
													then 0.65
													else 1
											end
										),

										[Fusion.Children] = {
											scope:New("UICorner") {
												CornerRadius = CORNER_RADIUS,
											},
										},
									},
								},
							}

							return k, button
						end
					),
				},
			},

			mainScope:New("Frame") {
				Size = UDim2.new(
					1,
					0,
					1,
					-(HEIGHT_PADDING + TOP_PADDING + SPACE_IN_BETWEEN)
				),
				Position = UDim2.fromOffset(
					0,
					HEIGHT_PADDING + TOP_PADDING + SPACE_IN_BETWEEN
				),

				BackgroundTransparency = 1,

				[Fusion.Children] = {
					mainScope:ForPairs(
						tabs,
						function(_, scope, key, value: types.tabs)
							return key,
								scope:New("Frame") {
									BackgroundTransparency = 1,
									Size = UDim2.fromScale(1, 1),
									Visible = scope:Computed(
										function(use)
											return use(openTab) == value.id
										end
									),

									[Fusion.Children] = {
										value.component(scope),
									},
								}
						end
					),
				},
			},
		},
	}
end
