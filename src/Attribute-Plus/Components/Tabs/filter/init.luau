local StudioService = game:GetService("StudioService")
local AttributesUtil = require(script.Parent.Parent.Parent.Modules.Util.AttributesUtil)
local Flux = require(script.Parent.Parent.Parent.Packages.Flux)
local TypesDirectory = require(script.Parent.attributes.TypesDirectory)
local collection = require(script.Parent.Parent.Parent.Modules.collection)
local collector = require(script.Parent.Parent.Parent.Helpers.collector)
local directory = require(script.Parent.Parent.Parent.Modules.searchPath)
local getTotal = require(script.Parent.Parent.Parent.Helpers.getTotal)
local scaleContent = require(script.Parent.Parent.Parent.Helpers.scaleContent)
local settings = require(script.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const FOR_PAIRS = Flux.forValue
const LIST = Flux.list

const COLLECTION = collector.new()
collection:Collect(COLLECTION, "Destroy")

local OVER_HEAD_SIZE = 30
local PADDING = 10
const FRAME_SIZE_Y = 300

const ATTRIBUTE_ICON = StudioService:GetClassIcon("FluidForceSensor")

-- Create Filter Tab
return function(): Frame
	-- Rewrite how this works
	local list = Flux {}

	const function insert(a0: Instance, key): ()
		const NODE = list:get()
		const VALUE = Flux(a0, `${key}`)

		if NODE[key] and Flux.isNode(NODE[key]) then
			const INSIDE_NODE = NODE[key]:get()
			INSIDE_NODE[a0] = VALUE

			NODE[key]:set(INSIDE_NODE, true)
			NODE[key]:update()
		else
			NODE[key] = Flux { [a0] = VALUE }
		end

		list:set(NODE, true)
		list:update()
	end

	const function remove(a0: Instance, key: string)
		const NODE = list:get()
		if NODE[key] then
			const INSIDE_NODE = NODE[key]:get()
			if INSIDE_NODE then
				INSIDE_NODE[a0] = nil
				NODE[key]:set(INSIDE_NODE)
				NODE[key]:update()
			end

			-- Should we remove the key
			if getTotal(NODE[key]:get()) <= 0 then
				-- Remove the node
				NODE[key] = nil
			end
		end

		list:set(NODE, true)
		list:update()
	end

	const function bindAttributeEvents(inst: Instance, k: string): RBXScriptConnection
		return inst:GetAttributeChangedSignal(k):Connect(function()
			const VALUE = inst:GetAttribute(k)
			const NODE = list:get()

			-- Check this too
			if VALUE == nil then
				if NODE[k] then
					const INSIDE_NODE = NODE[k]:get()
					if INSIDE_NODE[inst] then remove(inst, k) end
				end
			else
				if NODE[k] then
					const INSIDE_NODE = NODE[k]:get()
					if not INSIDE_NODE[inst] then insert(inst, k) end
				end
			end
		end)
	end

	const function setEvents(root: Instance)
		local events = AttributesUtil.getEvent(root)

		COLLECTION:Collect(
			events.added:Connect(function(a0: Instance)
				local v0 = {}
				for k in a0:GetAttributes() do
					insert(a0, k)
					v0[k] = true
				end
				COLLECTION:Collect(
					a0.AttributeChanged:Connect(function(k): ()
						if v0[k] then return end -- pre-cached attribute

						insert(a0, k)
						v0[k] = true -- To avoid firing again
					end),
					"Disconnect"
				)
			end),
			"Disconnect"
		)

		COLLECTION:Collect(
			events.removed:Connect(function(a0: Instance)
				for k in a0:GetAttributes() do
					remove(a0, k)
				end
			end),
			"Disconnect"
		)

		for _, a0 in AttributesUtil.getChildren(root) do
			local v0 = {}
			for k in a0:GetAttributes() do
				COLLECTION:Collect(bindAttributeEvents(a0, k), "Disconnect")
				insert(a0, k)
				v0[k] = true
			end

			-- Bind
			COLLECTION:Collect(
				a0.AttributeChanged:Connect(function(k): ()
					if v0[k] then return end -- pre-cached attribute

					insert(a0, k)
					v0[k] = true -- To avoid firing again
				end),
				"Disconnect"
			)
		end
	end

	for _, root in directory do
		setEvents(root)
	end

	const UI_LIST_LAYOUT = NEW("UIListLayout") {
		Padding = UDim.new(0, PADDING),
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}

	return NEW("ScrollingFrame") {
		BackgroundTransparency = 1,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 4,
		ScrollBarImageColor3 = studioColors.ScrollBar,
		BorderSizePixel = 0,

		-- I don't know why It's erroring for not using the () at the end
		CanvasSize = Flux(function(): any
			return scaleContent(UI_LIST_LAYOUT, 0)()
		end),

		-- Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(1, 0, 1, 0),

		-- Check the directory for all possible attributes
		{
			UI_LIST_LAYOUT,

			--// PADDING FRAME
			NEW("Frame") {
				BackgroundTransparency = 1,
				LayoutOrder = -1,
				Size = UDim2.new(1, 0, 0, PADDING),
			},

			NEW("Frame") {
				BackgroundTransparency = 1,
				LayoutOrder = 1e9,
				Size = UDim2.new(1, 0, 0, PADDING),
			},
			-- PADDING FRAME \\

			FOR_PAIRS(list, function(index, value): Frame
				const v2 = LIST {
					gap = UDim.new(0, PADDING),
					direction = Enum.FillDirection.Vertical,
					horizontalAlign = Enum.HorizontalAlignment.Center,
					verticalAlign = Enum.VerticalAlignment.Top,
				}

				const innerContentSize = scaleContent(v2, 0)

				const MAIN_FRAME = NEW("Frame") {
					Size = Flux(function(): UDim2
						local contentY = innerContentSize().Y.Offset
						local cardHeight =
							math.clamp(contentY + OVER_HEAD_SIZE, OVER_HEAD_SIZE + 50, FRAME_SIZE_Y)
						return UDim2.new(0.95, 0, 0, cardHeight)
					end),
					BorderColor3 = studioColors.Border,
					BorderSizePixel = 2,
					BackgroundColor3 = studioColors.BackgroundColor,
					BackgroundTransparency = 0.5,
					ClipsDescendants = true,

					{
						NEW("Frame") {
							BackgroundColor3 = studioColors.InputFieldBackground,
							BackgroundTransparency = 0.35,
							Size = UDim2.new(1, 0, 0, OVER_HEAD_SIZE),

							{
								Flux.padding { left = 12, right = 12 },
								LIST {
									gap = UDim.new(0, 8),
									direction = Enum.FillDirection.Horizontal,
									horizontalAlign = Enum.HorizontalAlignment.Left,
									verticalAlign = Enum.VerticalAlignment.Center,
								},

								NEW("ImageLabel") {
									BackgroundTransparency = 1,
									Image = ATTRIBUTE_ICON.Image,
									Size = UDim2.fromOffset(15, 15),
									LayoutOrder = 1,
								},

								NEW("TextLabel") {
									Text = index,
									TextSize = 15,
									TextTruncate = Enum.TextTruncate.AtEnd,
									LayoutOrder = 2,
									TextColor3 = studioColors.MainText,
									Size = UDim2.new(0, 0, 0, 22),
									BackgroundTransparency = 1,
									TextXAlignment = Enum.TextXAlignment.Left,

									{
										Flux.flex("fill"),
									},
								},
							},
						},
					},
				}

				NEW("ScrollingFrame") {
					BackgroundTransparency = 1,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					ScrollBarThickness = 4,
					ScrollBarImageColor3 = studioColors.ScrollBar,
					BorderSizePixel = 0,

					CanvasSize = Flux(function(): any
						return innerContentSize()
					end),

					Position = UDim2.fromOffset(0, OVER_HEAD_SIZE),
					Size = UDim2.new(1, 0, 1, -OVER_HEAD_SIZE),
					Parent = MAIN_FRAME,

					{
						v2,
						FOR_PAIRS(value, function(instNode, attrValNode): Frame
							local a0 = instNode:get()
							local instanceName = Flux.property(a0, "Name")
							local attrTypeNode = Flux(function(): string
								local currentVal = if Flux.isNode(attrValNode)
									then attrValNode()
									else a0:GetAttribute(index:get())
								return typeof(currentVal)
							end)

							return NEW("Frame") {
								Size = UDim2.new(0.95, 0, 0, 32),
								AutomaticSize = Enum.AutomaticSize.Y,
								BackgroundColor3 = studioColors.BackgroundColor,

								{
									Flux.padding {
										left = 10,
										right = 10,
										top = 5,
										bottom = 5,
									},
									NEW("UIStroke") {
										Color = studioColors.Border,
										LineJoinMode = Enum.LineJoinMode.Round,
										Thickness = 2,
									},
									LIST {
										direction = Enum.FillDirection.Horizontal,
										gap = UDim.new(0, 8),
										verticalAlign = Enum.VerticalAlignment.Center,
										horizontalAlign = Enum.HorizontalAlignment.Left,
									},

									-- CONTENT
									NEW("ImageLabel") {
										BackgroundTransparency = 1,
										Image = StudioService:GetClassIcon(a0.ClassName).Image,
										Size = UDim2.fromOffset(15, 15),
										LayoutOrder = 1,
									},

									NEW("TextLabel") {
										Text = instanceName,
										TextSize = 14,
										TextTruncate = Enum.TextTruncate.AtEnd,
										LayoutOrder = 2,
										TextColor3 = studioColors.MainText,
										Size = UDim2.new(0, 0, 0, 22),
										BackgroundTransparency = 1,
										TextXAlignment = Enum.TextXAlignment.Left,

										{
											Flux.flex("fill"),
										},
									},

									-- Value editor container (never overflows row frame)
									NEW("Frame") {
										Size = UDim2.new(0.42, 0, 0, 22),
										AutomaticSize = Flux(function(): Enum.AutomaticSize
											local cfg = settings()
											local attrType = attrTypeNode()
											return if (cfg.expandStrings and attrType == "string")
													or attrType == "Vector3"
													or attrType == "vector"
													or attrType == "Vector2"
													or attrType == "CFrame"
													or attrType == "UDim"
													or attrType == "UDim2"
													or attrType == "NumberRange"
												then Enum.AutomaticSize.Y
												else Enum.AutomaticSize.None
										end),
										LayoutOrder = 3,
										BackgroundTransparency = 1,

										{
											Flux.sizeConstraint {
												minWidth = 72,
												maxWidth = 190,
											},
											NEW("UIFlexItem") {
												FlexMode = Enum.UIFlexMode.Shrink,
												ShrinkRatio = 1,
											},
											Flux(function(): any
												local attrType = attrTypeNode()
												local content = TypesDirectory[attrType]
												if typeof(content) ~= "function" then return nil end
												return content(a0, index)
											end),
										},
									},
								},
							}
						end),
						NEW("Frame") {
							BackgroundTransparency = 1,
							LayoutOrder = -1,
							Size = UDim2.new(1, 0, 0, 10),
						},
						NEW("Frame") {
							BackgroundTransparency = 1,
							LayoutOrder = 1e9,
							Size = UDim2.new(1, 0, 0, 10),
						},
					},
				}

				return MAIN_FRAME
			end),
		},
	}
end
