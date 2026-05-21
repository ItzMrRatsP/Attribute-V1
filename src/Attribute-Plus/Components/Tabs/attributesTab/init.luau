local Fusion = require(script.Parent.Parent.Parent.Packages.Fusion)
local collection = require(script.Parent.Parent.Parent.Modules.collection)
local gameInstances = require(script.Parent.Parent.Parent.Modules.gameInstances)
local icons = require(script.Parent.Parent.Parent.Modules.icons)
local scaleContent = require(script.Parent.Parent.Parent.Helpers.scaleContent)
local searchPath = require(script.Parent.Parent.Parent.Modules.searchPath)
local searchValue = require(script.Parent.Parent.Parent.Modules.searchValue)
local settings = require(script.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Modules.studioColors)
local types = require(script.Parent.Parent.Parent.Modules.types)

local HEIGHT_PADDING = 30
local PADDING = 5

return function(scope: types.scope)
	-- local selection = scope:Value {}
	local function createBind()
		for _, path in searchPath do
			local desc = Fusion.peek(settings).descendents
			local addedRBXSignal = if desc then path.DescendantAdded else path.ChildAdded
			local removedRBXSignal = if desc then path.DescendantRemoving else path.ChildRemoved

			collection:Collect(
				addedRBXSignal:Connect(function(instance)
					local att = Fusion.peek(searchValue)

					if att == "" then
						return
					end

					print("Add to list!")
					local readGameInstances = Fusion.peek(gameInstances)
					if instance:GetAttribute(att) then
						table.insert(readGameInstances, instance)
						gameInstances:set(readGameInstances)
					end
				end),

				"Disconnect"
			)

			collection:Collect(
				removedRBXSignal:Connect(function(instance)
					local att = Fusion.peek(searchValue)
					if att == "" then
						return
					end

					local readGameInstances = Fusion.peek(gameInstances)
					if instance:GetAttribute(att) then
						table.remove(readGameInstances, table.find(readGameInstances, instance))
						gameInstances:set(readGameInstances)
					end
				end),

				"Disconnect"
			)
		end
	end

	local function runSearch()
		local viewSettings = Fusion.peek(settings)
		local function run(): { Instance }
			local finalResult = {}
			for _, path in searchPath do
				local objects = if viewSettings.descendents
					then path:GetDescendants()
					else path:GetChildren()

				for _, object in objects do
					local search = Fusion.peek(searchValue)
					if object:GetAttribute(search) then
						table.insert(finalResult, object)
					end
				end
			end

			gameInstances:set(finalResult)
		end

		if viewSettings.thread then
			-- Run Async
			task.spawn(run)
		else
			run()
		end
	end

	createBind()

	scope:Observer(settings):onBind(function()
		collection:CleanUp()

		createBind()
		runSearch()
	end)

	local uiListLayout = scope:New("UIListLayout") {
		Padding = UDim.new(0, 5),
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}

	return scope:New("Frame") {
		-- Search
		Size = UDim2.fromScale(1, 0.75),
		BackgroundTransparency = 1,

		[Fusion.Children] = {
			scope:New("ScrollingFrame") {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = studioColors.ScrollBar,
				CanvasSize = scaleContent(scope, uiListLayout, 0),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, (HEIGHT_PADDING + PADDING)),
				Size = UDim2.new(1, 0, 1, -(HEIGHT_PADDING + PADDING)),
				BorderColor3 = studioColors.Border,
				BorderSizePixel = 4,

				[Fusion.Children] = {
					uiListLayout,
					scope:New("Frame") {
						Size = UDim2.fromScale(0.95, 0.035),
						BackgroundTransparency = 1,
						LayoutOrder = -1,

						[Fusion.Children] = {
							-- scope:New("UIListLayout") {
							-- 	Padding = UDim.new(0.035, 0),
							-- 	FillDirection = Enum.FillDirection.Horizontal,
							-- 	HorizontalAlignment = Enum.HorizontalAlignment.Left,
							-- 	VerticalAlignment = Enum.VerticalAlignment.Center,
							-- 	SortOrder = Enum.SortOrder.LayoutOrder,
							-- },

							scope:New("TextLabel") {
								Text = "Name",
								TextScaled = true,
								LayoutOrder = 1,
								TextColor3 = studioColors.MainText,
								Position = UDim2.fromScale(0.1, 0),
								Size = UDim2.fromScale(0.35, 1),
								BackgroundTransparency = 1,
								TextXAlignment = Enum.TextXAlignment.Left,

								[Fusion.Children] = {
									scope:New("UITextSizeConstraint") {
										MaxTextSize = 20,
									},
								},
							},

							scope:New("TextLabel") {
								Text = "Value",
								TextScaled = true,
								AnchorPoint = Vector2.new(1, 0),
								Position = UDim2.fromScale(0.9, 0),
								LayoutOrder = 2,
								TextColor3 = studioColors.MainText,
								Size = UDim2.fromScale(0.35, 1),
								BackgroundTransparency = 1,
								TextXAlignment = Enum.TextXAlignment.Right,

								[Fusion.Children] = {
									scope:New("UITextSizeConstraint") {
										MaxTextSize = 20,
									},
								},
							},
						},
					},

					scope:New("TextLabel") {
						Visible = scope:Computed(function(use): boolean
							return #use(gameInstances) <= 0
						end),
						Text = "*cricket noises*",
						TextScaled = true,
						-- Position = UDim2.fromScale(X_PADDING, 0),
						TextColor3 = studioColors.SubText,
						TextTransparency = 0.75,
						Size = UDim2.fromScale(0.8, 0.085),
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Center,
						LayoutOrder = -1,

						[Fusion.Children] = {
							scope:New("UITextSizeConstraint") {
								MaxTextSize = 20,
							},
						},
					},

					scope:ForPairs(
						gameInstances,
						function(_, innerScope: types.scope, key: number, value: Instance)
							local name = scope:Value("")
							local content = icons[string.lower(value.ClassName)]
							local isMouseHovered = scope:Value(false)

							scope:Hydrate(value) {
								[Fusion.Out("Name")] = name,
							}

							return key,
								innerScope:New("TextButton") {
									Size = UDim2.fromScale(1, 0.045),
									BackgroundColor3 = studioColors.BackgroundColor,
									BackgroundTransparency = 0.65,

									[Fusion.OnEvent("MouseLeave")] = function()
										isMouseHovered:set(false)
									end,
									[Fusion.OnEvent("MouseEnter")] = function()
										isMouseHovered:set(true)
									end,
									-- [Fusion.OnEvent("Activated")] = function()
									-- 	local read = Fusion.peek(selection)
									-- 	read[key] = if read[key] then nil else true

									-- 	selection:set(read)
									-- end,

									[Fusion.Children] = {
										innerScope:New("UICorner") {
											CornerRadius = UDim.new(0.1, 0),
										},

										innerScope:New("Frame") {
											Size = UDim2.fromScale(1, 1),
											BackgroundTransparency = scope:Spring(
												scope:Computed(function(use)
													return if use(isMouseHovered) then 0.65 else 1
												end),
												20,
												0.85
											),

											[Fusion.Children] = {
												innerScope:New("UICorner") {
													CornerRadius = UDim.new(0.1, 0),
												},
											},
										},

										innerScope:New("Frame") {
											Size = UDim2.fromScale(1, 1),
											BackgroundTransparency = 1,

											[Fusion.Children] = {
												innerScope:New("UIListLayout") {
													Padding = UDim.new(0.035, 0),
													FillDirection = Enum.FillDirection.Horizontal,
													HorizontalAlignment = Enum.HorizontalAlignment.Left,
													VerticalAlignment = Enum.VerticalAlignment.Center,
													SortOrder = Enum.SortOrder.LayoutOrder,
												},

												innerScope:New("UIPadding") {
													PaddingLeft = UDim.new(0, 15),
												},

												-- innerScope:New("Frame") {
												-- 	BackgroundColor3 = studioColors.MainButton,
												-- 	LayoutOrder = 3,
												-- 	BackgroundTransparency = scope:Spring(
												-- 		scope:Computed(function(use)
												-- 			local _selected = use(selection)
												-- 			return if _selected[key]
												-- 				then 0.15
												-- 				else 1
												-- 		end),

												-- 		15,
												-- 		0.75
												-- 	),

												-- 	Size = UDim2.fromScale(0.35, 0.35),

												-- 	[Fusion.Children] = {
												-- 		scope:New("UIAspectRatioConstraint") {
												-- 			AspectRatio = 1,
												-- 		},
												-- 		scope:New("UICorner") {
												-- 			CornerRadius = UDim.new(0.2, 0),
												-- 		},
												-- 		scope:New("UIStroke") {
												-- 			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
												-- 			Transparency = 0.45,
												-- 			Color = studioColors.Button,
												-- 			Thickness = 2,
												-- 		},
												-- 	},
												-- },

												innerScope:New("TextLabel") {
													Text = name,
													TextScaled = true,
													LayoutOrder = 2,
													-- Position = UDim2.fromScale(X_PADDING, 0),
													TextColor3 = studioColors.MainText,
													Size = UDim2.fromScale(0.65, 1),
													BackgroundTransparency = 1,
													TextXAlignment = Enum.TextXAlignment.Left,

													[Fusion.Children] = {
														innerScope:New("UITextSizeConstraint") {
															MaxTextSize = 20,
														},
													},
												},

												innerScope:New("ImageLabel") {
													LayoutOrder = 1,
													AnchorPoint = Vector2.new(0, 0.5),
													Position = UDim2.fromScale(0.025, 0.5),

													BackgroundTransparency = 1,
													ImageTransparency = 0.15,
													Image = content.Image,
													Size = UDim2.fromScale(0.5, 0.5),

													[Fusion.Children] = {
														scope:New("UIAspectRatioConstraint") {
															AspectRatio = 1,
														},
													},
												},
											},
										},
									},
								}
						end
					),
				},
			},

			scope:New("TextBox") {
				TextScaled = true,
				ClearTextOnFocus = false,
				TextColor3 = studioColors.MainText,
				PlaceholderColor3 = studioColors.DimmedText,
				PlaceholderText = "Keyword Attribute",

				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(0.95, 0, 0, HEIGHT_PADDING),
				BackgroundColor3 = studioColors.InputFieldBackground,
				BackgroundTransparency = 0.75,

				[Fusion.Out("Text")] = searchValue,
				[Fusion.Children] = {
					scope:New("UITextSizeConstraint") {
						MaxTextSize = 20,
					},
					scope:New("UICorner") {
						CornerRadius = UDim.new(0.1, 0),
					},
				},

				[Fusion.OnEvent("FocusLost")] = function(entered)
					if not entered then
						return
					end

					runSearch()
				end,
			},
		},
	}
end
