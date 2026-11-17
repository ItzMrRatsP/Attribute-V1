local Flux = require(script.Parent.Parent.Parent.Packages.Flux)
local collection = require(script.Parent.Parent.Parent.Modules.collection)
local gameInstances = require(script.Parent.Parent.Parent.Modules.gameInstances)
local icons = require(script.Parent.Parent.Parent.Modules.icons)
local scaleContent = require(script.Parent.Parent.Parent.Helpers.scaleContent)
local searchDirectory = require(script.Parent.Parent.Parent.Modules.searchPath)
local searchValue = require(script.Parent.Parent.Parent.Modules.searchValue)
local settings = require(script.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Modules.studioColors)

local HEIGHT_PADDING = 30
local PADDING = 5

const NEW = Flux.new
const SPRING = Flux.spring

return function()
	-- local selection = scope:Value {}
	local function getChildren(path)
		const node = settings()
		return if node.descendents then path:GetDescendants() else path:GetChildren()
	end

	local function getEvent(path: Instance)
		const node = settings()
		return if node.descendents
			then {
				added = path.DescendantAdded,
				removed = path.DescendantRemoving,
			}
			else {
				added = path.ChildAdded,
				removed = path.ChildRemoved,
			}
	end

	local function bindSignals(): ()
		for _, directory: Instance in searchDirectory do
			local events = getEvent(directory)
			collection:Collect(
				events.added:Connect(function(instance: Instance)
					local attributeNode = searchValue()
					if attributeNode == "" then
						return
					end

					local gameInstancesNode = gameInstances()
					if instance:GetAttribute(attributeNode) then
						table.insert(gameInstancesNode, instance)
						gameInstances:set(gameInstancesNode)
					else
						collection:Collect(
							instance:GetAttributeChangedSignal(attributeNode):Connect(function()
								local node = gameInstances()
								if instance:GetAttribute(attributeNode) ~= nil then
									table.insert(node, instance)
									gameInstances:set(node, true)
								else
									table.remove(node, table.find(node, instance))
									gameInstances:set(node, true)
								end
							end),
							"Disconnect"
						)
					end
				end),

				"Disconnect"
			)

			collection:Collect(
				events.removed:Connect(function(instance): ()
					local att = searchValue()
					if att == "" then
						return
					end

					local readGameInstances = gameInstances()
					if instance:GetAttribute(att) then
						table.remove(readGameInstances, table.find(readGameInstances, instance))
						gameInstances:set(readGameInstances)
					end
				end),

				"Disconnect"
			)
		end
	end

	local function findLatest(): ()
		return task.spawn(function()
			local finalResult = {}
			for _, path in searchDirectory do
				local objects = getChildren(path)
				for _, object in objects do
					local search = searchValue()
					if object:GetAttribute(search) then
						table.insert(finalResult, object)
					end
				end
			end

			gameInstances:set(finalResult)
		end)
	end

	bindSignals()

	Flux.effect(Flux.on(settings, function()
		collection:CleanUp()

		bindSignals()
		findLatest()
	end))

	const UI_LIST_LAYOUT = NEW("UIListLayout") {
		Padding = UDim.new(0, 5),
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}

	const TEXT_BOX = NEW("TextBox") {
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

		-- [Fusion.Out("Text")] = searchValue,
		{
			NEW("UITextSizeConstraint") {
				MaxTextSize = 20,
			},
			NEW("UICorner") {
				CornerRadius = UDim.new(0.1, 0),
			},
		},

		FocusLost = function(entered)
			if not entered then
				return
			end

			findLatest()
		end,
	}
	Flux.link(TEXT_BOX, searchValue, "Text")

	return NEW("Frame") {
		-- Search
		Size = UDim2.fromScale(1, 0.75),
		BackgroundTransparency = 1,

		{
			NEW("ScrollingFrame") {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = studioColors.ScrollBar,
				-- I don't know why It's erroring for not using the () at the end
				CanvasSize = Flux(function(): any
					return scaleContent(UI_LIST_LAYOUT, 0)()
				end),

				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, (HEIGHT_PADDING + PADDING)),
				Size = UDim2.new(1, 0, 1, -(HEIGHT_PADDING + PADDING)),
				BorderColor3 = studioColors.Border,
				BorderSizePixel = 4,

				{
					UI_LIST_LAYOUT,
					NEW("TextLabel") {
						Visible = Flux(function(): boolean
							return #gameInstances() <= 0
						end),
						Text = "no attributes found -- test",
						TextScaled = true,
						-- Position = UDim2.fromScale(X_PADDING, 0),
						TextColor3 = studioColors.SubText,
						TextTransparency = 0.75,
						Size = UDim2.fromScale(0.8, 0.085),
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Center,
						LayoutOrder = -1,

						{
							NEW("UITextSizeConstraint") {
								MaxTextSize = 20,
							},
						},
					},

					Flux.forValue(gameInstances, function(key: number, value: Instance): TextButton
						local name = Flux.property(value, "Name")
						local content = icons[string.lower(value.ClassName)]
						local isMouseHovered = Flux(false)

						return NEW("TextButton") {
							Size = UDim2.fromScale(1, 0.045),
							BackgroundColor3 = studioColors.BackgroundColor,
							BackgroundTransparency = 0.65,

							MouseLeave = function()
								isMouseHovered:set(false)
							end,
							MouseEnter = function()
								isMouseHovered:set(true)
							end,

							{
								NEW("UICorner") {
									CornerRadius = UDim.new(0.1, 0),
								},

								NEW("Frame") {
									Size = UDim2.fromScale(1, 1),
									BackgroundTransparency = SPRING(
										Flux(function(): number
											return if isMouseHovered() then 0.65 else 1
										end),
										4.5,
										0.85
									),

									{
										NEW("UICorner") {
											CornerRadius = UDim.new(0.1, 0),
										},
									},
								},

								NEW("Frame") {
									Size = UDim2.fromScale(1, 1),
									BackgroundTransparency = 1,

									{
										NEW("UIListLayout") {
											Padding = UDim.new(0.035, 0),
											FillDirection = Enum.FillDirection.Horizontal,
											HorizontalAlignment = Enum.HorizontalAlignment.Left,
											VerticalAlignment = Enum.VerticalAlignment.Center,
											SortOrder = Enum.SortOrder.LayoutOrder,
										},

										NEW("UIPadding") {
											PaddingLeft = UDim.new(0, 15),
										},

										NEW("TextLabel") {
											Text = name,
											TextScaled = true,
											LayoutOrder = 2,
											-- Position = UDim2.fromScale(X_PADDING, 0),
											TextColor3 = studioColors.MainText,
											Size = UDim2.fromScale(0.65, 1),
											BackgroundTransparency = 1,
											TextXAlignment = Enum.TextXAlignment.Left,

											{
												NEW("UITextSizeConstraint") {
													MaxTextSize = 20,
												},
											},
										},

										NEW("ImageLabel") {
											LayoutOrder = 1,
											AnchorPoint = Vector2.new(0, 0.5),
											Position = UDim2.fromScale(0.025, 0.5),

											BackgroundTransparency = 1,
											ImageTransparency = 0.15,
											Image = content.Image,
											Size = UDim2.fromOffset(15, 15),

											{
												NEW("UIAspectRatioConstraint") {
													AspectRatio = 1,
												},
											},
										},
									},
								},
							},
						}
					end),
				},
			},
			TEXT_BOX,
		},
	}
end
