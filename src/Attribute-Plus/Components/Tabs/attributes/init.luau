local StudioService = game:GetService("StudioService")

local AttributesUtil = require(script.Parent.Parent.Parent.Modules.Util.AttributesUtil)
local Flux = require(script.Parent.Parent.Parent.Packages.Flux)
local TypesDirectory = require(script.TypesDirectory)
local clicked = require(script.Parent.Parent.Parent.Modules.clicked)
local collector = require(script.Parent.Parent.Parent.Helpers.collector)
local mouse = require(script.Parent.Parent.Parent.Modules.mouse)
local payload = require(script.Parent.Parent.Parent.Modules.gameInstances)
local scaleContent = require(script.Parent.Parent.Parent.Helpers.scaleContent)
local searchValue = require(script.Parent.Parent.Parent.Modules.searchValue)
local selected = require(script.Parent.Parent.Parent.Modules.selected)
local settings = require(script.Parent.Parent.Parent.Modules.settings)
local showOpts = require(script.Parent.Parent.Parent.Modules.showOpts)
local studioColors = require(script.Parent.Parent.Parent.Modules.studioColors)
local targetInstance = require(script.Parent.Parent.Parent.Modules.targetInstance)

const COLLECTION = collector.new()

local HEIGHT_PADDING = 30
local PADDING = 5

const NEW = Flux.new
const SPRING = Flux.spring
const FOR_PAIRS = Flux.forValue

const Y_SIZE = 30
const ICON_SIZE = 15

return function(): Frame
	local searchText = Flux("")
	--[=[
        Fetch the events from the path, Depending on the setting.descendents
    ]=]

	local function loadPayload(): ()
		COLLECTION:CleanUp()

		AttributesUtil.refetchPayload(COLLECTION)
		AttributesUtil.bindSignals(COLLECTION)
	end

	AttributesUtil.bindSignals(COLLECTION)
	Flux.effect(Flux.on(settings, loadPayload))

	const UI_LIST_LAYOUT = NEW("UIListLayout") {
		Padding = UDim.new(0, 5),
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}

	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		{
			NEW("ScrollingFrame") {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = studioColors.ScrollBar,
				BorderSizePixel = 0,

				-- I don't know why It's erroring for not using the () at the end
				CanvasSize = Flux(function(): any
					return scaleContent(UI_LIST_LAYOUT, 0)()
				end),

				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, (HEIGHT_PADDING + PADDING)),
				Size = UDim2.new(1, 0, 1, -(HEIGHT_PADDING + PADDING)),
				-- BorderColor3 = studioColors.Border,

				{
					UI_LIST_LAYOUT,
					NEW("Frame") {
						LayoutOrder = -2,
						Size = UDim2.new(1, 0, 0, 15),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Name = "__PADDING__",
					},

					-- NEW("TextButton") {
					-- 	BackgroundColor3 = studioColors.MainButton,
					-- 	BackgroundTransparency = 0.75,
					-- 	Size = UDim2.new(0.5, 0, 0, 25),
					-- 	LayoutOrder = math.huge,

					-- 	{
					-- 		NEW("UICorner") {
					-- 			CornerRadius = UDim.new(0, 15),
					-- 		},
					-- 		NEW("TextLabel") {
					-- 			Text = "Filter",
					-- 			TextScaled = true,
					-- 			TextColor3 = studioColors.MainText,
					-- 			-- TextTransparency = 0.75,
					-- 			Size = UDim2.fromScale(1, 1),
					-- 			BackgroundTransparency = 1,
					-- 			TextXAlignment = Enum.TextXAlignment.Center,
					-- 			ZIndex = 99,

					-- 			{
					-- 				NEW("UITextSizeConstraint") {
					-- 					MaxTextSize = 20,
					-- 				},
					-- 			},
					-- 		},
					-- 	},
					-- },

					-- NEW("TextLabel") {
					-- 	Visible = Flux(function(): boolean
					-- 		return totalOverZero(payload)
					-- 	end),
					-- 	Text = "No attributes found",
					-- 	TextScaled = true,
					-- 	-- Position = UDim2.fromScale(X_PADDING, 0),
					-- 	TextColor3 = studioColors.SubText,
					-- 	TextTransparency = 0.75,
					-- 	Size = UDim2.new(0.8, 0, 0, 25),
					-- 	BackgroundTransparency = 1,
					-- 	TextXAlignment = Enum.TextXAlignment.Center,
					-- 	LayoutOrder = -1,

					-- 	{
					-- 		NEW("UITextSizeConstraint") {
					-- 			MaxTextSize = 20,
					-- 		},
					-- 	},
					-- },

					FOR_PAIRS(payload, function(_: Instance, value: Instance): TextButton
						local name = Flux.property(value, "Name")
						local isMouseHovered = Flux(false)

						local valueOfNode = Flux(function()
							return value:GetAttribute(searchValue())
						end)
						local typeOfNode = Flux(function()
							return type(valueOfNode())
						end)

						return NEW("TextButton") {
							AutomaticSize = Enum.AutomaticSize.Y,
							Size = UDim2.new(1, 0, 0, Y_SIZE),
							BackgroundColor3 = studioColors.BackgroundColor,
							BackgroundTransparency = 0.65,

							Activated = function(): ()
								local selectedNode = selected:get()
								if selectedNode[value] then
									selectedNode[value] = nil
									selected:set(selectedNode, true)
								else
									selectedNode[value] = true
									selected:set(selectedNode, true)
								end
							end,

							-- We can pop up the "options" section whenever someone click on it
							MouseButton2Click = function()
								local targetNode = targetInstance()
								if targetNode then
									if targetNode == value then
										targetInstance:set(nil)
										showOpts:set(false)
										return
									end
									targetInstance:set(nil)
								else
									targetInstance:set(value)
									showOpts:set(true)
								end

								clicked:set(mouse:get(), true)
							end,

							MouseLeave = function()
								isMouseHovered:set(false)
							end,
							MouseEnter = function()
								isMouseHovered:set(true)
							end,

							{
								-- NEW("UICorner") {
								-- 	CornerRadius = UDim.new(0.1, 0),
								-- },

								NEW("Frame") {
									BackgroundColor3 = studioColors.MainButton,
									BackgroundTransparency = SPRING(
										Flux(function()
											return if selected()[value] then 0.75 else 1
										end),
										4.5,
										0.85
									),
									Size = UDim2.fromScale(1, 1),
									ZIndex = 5, -- ZIndex over the roof
								},

								NEW("Frame") {
									Size = UDim2.fromScale(1, 1),
									BackgroundTransparency = SPRING(
										Flux(function(): number
											return if isMouseHovered() then 0.95 else 1
										end),
										4.5,
										0.85
									),

									-- {
									-- 	NEW("UICorner") {
									-- 		CornerRadius = UDim.new(0.1, 0),
									-- 	},
									-- },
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

										NEW("Frame") {
											Size = UDim2.new(0.2, 0, 0, 20),
											AutomaticSize = Flux(function(): Enum.AutomaticSize
												local node = settings()
												return if node.expandStrings
													then Enum.AutomaticSize.Y
													else Enum.AutomaticSize.None
											end),
											LayoutOrder = 3,
											BorderSizePixel = 2,
											BorderColor3 = studioColors.Border,
											BackgroundTransparency = 1,

											{
												Flux(function(): ()
													-- Reactive
													local node = typeOfNode()
													return if TypesDirectory[node]
														then TypesDirectory[node](value)
														else nil
												end),
											},
										},

										NEW("TextLabel") {
											Text = name,
											TextScaled = true,
											LayoutOrder = 2,
											-- Position = UDim2.fromScale(X_PADDING, 0),
											TextColor3 = studioColors.MainText,
											Size = UDim2.new(0.65, 0, 0, 25),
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
											Image = StudioService:GetClassIcon(value.ClassName).Image,
											Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE),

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

			Flux.new("TextBox") {
				TextScaled = true,
				ClearTextOnFocus = false,
				TextColor3 = studioColors.MainText,
				PlaceholderColor3 = studioColors.DimmedText,
				PlaceholderText = "Search",

				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(0.95, 0, 0, HEIGHT_PADDING),
				BackgroundColor3 = studioColors.InputFieldBackground,
				BackgroundTransparency = 0.75,

				--// Sync payload
				Text = Flux.model(searchText),
				FocusLost = function(pressed): ()
					if not pressed then return end

					searchValue:set(searchText())
					loadPayload()
				end,

				{
					NEW("UITextSizeConstraint") {
						MaxTextSize = 20,
					},
					-- NEW("UICorner") {
					-- 	CornerRadius = UDim.new(0.1, 0),
					-- },
				},
			},
		},
	}
end
