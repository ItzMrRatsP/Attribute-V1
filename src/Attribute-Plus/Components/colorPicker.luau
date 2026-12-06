local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Flux = require(script.Parent.Parent.Packages.Flux)
local extraWidget = require(script.Parent.Parent.Modules.extraWidget)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local vectorInputUtil = require(script.Parent.Parent.Modules.Util.vectorInputUtil)

const NEW = Flux.new
const LIST = Flux.list

const HUE_SEQUENCE = ColorSequence.new {
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
	ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
	ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
	ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
}

const function coerceColor(val: unknown): Color3
	return if typeof(val) == "Color3" then val else Color3.new(1, 1, 1)
end

const function colorsClose(a: Color3, b: Color3): boolean
	return math.abs(a.R - b.R) < 0.002
		and math.abs(a.G - b.G) < 0.002
		and math.abs(a.B - b.B) < 0.002
end

return function(instance: Instance, attrName: string): Frame
	const attrNode = Flux(instance, `${attrName}`)
	const initialColor = coerceColor(attrNode:peek())
	local initH, initS, initV = initialColor:ToHSV()

	local hue = Flux(initH)
	local sat = Flux(initS)
	local val = Flux(initV)

	local draggingSV = false
	local draggingHue = false
	local svFrameRef: Frame? = nil
	local hueFrameRef: Frame? = nil

	local currentColor = Flux(function(): Color3
		return Color3.fromHSV(hue(), sat(), val())
	end)

	local function pushColor(nextColor: Color3): ()
		instance:SetAttribute(attrName, nextColor)
	end

	local function applyColorToHSV(nextColor: Color3): ()
		local nh, ns, nv = nextColor:ToHSV()
		if ns > 0.0001 and nv > 0.0001 then
			hue:set(nh)
		end
		if nv > 0.0001 then
			sat:set(ns)
		end
		val:set(nv)
		pushColor(Color3.fromHSV(hue:peek(), sat:peek(), val:peek()))
	end

	Flux.effect(Flux.on(attrNode, function(external: unknown): ()
		if typeof(external) ~= "Color3" then return end
		local localColor = Color3.fromHSV(hue:peek(), sat:peek(), val:peek())
		if colorsClose(external, localColor) then return end

		local eh, es, ev = external:ToHSV()
		if es > 0.0001 and ev > 0.0001 then
			hue:set(eh)
		end
		sat:set(es)
		val:set(ev)
	end))

	local function updateSVAt(pos: Vector2): ()
		if not svFrameRef then return end
		local absPos = svFrameRef.AbsolutePosition
		local absSize = svFrameRef.AbsoluteSize
		local nextS = math.clamp((pos.X - absPos.X) / math.max(absSize.X, 1), 0, 1)
		local nextV = 1 - math.clamp((pos.Y - absPos.Y) / math.max(absSize.Y, 1), 0, 1)
		sat:set(nextS)
		val:set(nextV)
		pushColor(Color3.fromHSV(hue:peek(), nextS, nextV))
	end

	local function updateHueAt(pos: Vector2): ()
		if not hueFrameRef then return end
		local absPos = hueFrameRef.AbsolutePosition
		local absSize = hueFrameRef.AbsoluteSize
		local nextH = math.clamp((pos.X - absPos.X) / math.max(absSize.X, 1), 0, 1)
		hue:set(nextH)
		pushColor(Color3.fromHSV(nextH, sat:peek(), val:peek()))
	end

	local function stopDragging(): ()
		draggingSV = false
		draggingHue = false
	end

	local renderConn = RunService.PreRender:Connect(function(): ()
		if not extraWidget.widget then return end
		if draggingSV then
			updateSVAt(extraWidget.widget:GetRelativeMousePosition())
		elseif draggingHue then
			updateHueAt(extraWidget.widget:GetRelativeMousePosition())
		end
	end)

	local uisEndConn = UserInputService.InputEnded:Connect(function(input: InputObject): ()
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			stopDragging()
		end
	end)

	local function createChannelBox(
		label: string,
		order: number,
		getChannel: (c: Color3) -> number,
		setChannel: (c: Color3, n: number) -> Color3
	): Frame
		return NEW("Frame") {
			Size = UDim2.new(0.31, 0, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = order,

			{
				NEW("TextLabel") {
					Size = UDim2.fromOffset(14, 24),
					BackgroundTransparency = 1,
					Text = label,
					TextSize = 13,
					TextColor3 = studioColors.SubText,
					TextXAlignment = Enum.TextXAlignment.Left,
				},
				vectorInputUtil.createSyncedTextBox {
					valueNode = currentColor,
					position = UDim2.fromOffset(16, 0),
					size = UDim2.new(1, -16, 1, 0),
					textSize = 13,
					format = function(c: Color3): string
						return tostring(math.round(getChannel(c) * 255))
					end,
					onCommit = function(rawText: string): ()
						local cur = currentColor:peek()
						local prev255 = math.round(getChannel(cur) * 255)
						local parsed = math.clamp(
							math.round(vectorInputUtil.parseNumber(rawText, prev255)),
							0,
							255
						)
						applyColorToHSV(setChannel(cur, parsed))
					end,
				},
			},
		}
	end

	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		__CLEAN = { renderConn, uisEndConn },

		InputChanged = function(input: InputObject): ()
			if extraWidget.widget then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement then
				local pos = Vector2.new(input.Position.X, input.Position.Y)
				if draggingSV then
					updateSVAt(pos)
				elseif draggingHue then
					updateHueAt(pos)
				end
			end
		end,

		InputEnded = function(input: InputObject): ()
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				stopDragging()
			end
		end,

		{
			LIST {
				gap = UDim.new(0, 8),
				direction = Enum.FillDirection.Vertical,
				horizontalAlign = Enum.HorizontalAlignment.Left,
				verticalAlign = Enum.VerticalAlignment.Top,
			},

			NEW("TextLabel") {
				Size = UDim2.new(1, 0, 0, 18),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Text = `{instance.Name} · {attrName}`,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = studioColors.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
			},

			-- Saturation / Value 2D Picker
			NEW("Frame") {
				Size = UDim2.new(1, 0, 0, 145),
				LayoutOrder = 2,
				Active = true,
				BackgroundColor3 = function(): Color3
					return Color3.fromHSV(hue(), 1, 1)
				end,
				__REF = function(ref: Frame): ()
					svFrameRef = ref
				end,

				InputBegan = function(input: InputObject): ()
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingSV = true
						updateSVAt(extraWidget.getMousePosition(input))
					end
				end,

				InputEnded = function(input: InputObject): ()
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						stopDragging()
					end
				end,

				{
					NEW("UIStroke") {
						Color = studioColors.Border,
						Thickness = 1,
					},

					NEW("Frame") {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.new(1, 1, 1),
						{
							NEW("UIGradient") {
								Transparency = NumberSequence.new(0, 1),
								Rotation = 0,
							},
						},
					},

					NEW("Frame") {
						Size = UDim2.fromScale(1, 1),
						BackgroundColor3 = Color3.new(0, 0, 0),
						ZIndex = 2,
						{
							NEW("UIGradient") {
								Transparency = NumberSequence.new(1, 0),
								Rotation = 90,
							},
						},
					},

					NEW("Frame") {
						Size = UDim2.fromOffset(10, 10),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = function(): UDim2
							return UDim2.fromScale(sat(), 1 - val())
						end,
						BackgroundTransparency = 1,
						ZIndex = 4,

						{
							NEW("UICorner") {
								CornerRadius = UDim.new(1, 0),
							},
							NEW("UIStroke") {
								Color = Color3.new(1, 1, 1),
								Thickness = 2,
							},
							NEW("Frame") {
								Size = UDim2.fromScale(1, 1),
								BackgroundTransparency = 1,
								{
									NEW("UICorner") {
										CornerRadius = UDim.new(1, 0),
									},
									NEW("UIStroke") {
										Color = Color3.new(0, 0, 0),
										Thickness = 1,
									},
								},
							},
						},
					},
				},
			},

			-- Hue Slider Bar
			NEW("Frame") {
				Size = UDim2.new(1, 0, 0, 16),
				LayoutOrder = 3,
				Active = true,
				BackgroundColor3 = Color3.new(1, 1, 1),
				__REF = function(ref: Frame): ()
					hueFrameRef = ref
				end,

				InputBegan = function(input: InputObject): ()
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingHue = true
						updateHueAt(extraWidget.getMousePosition(input))
					end
				end,

				InputEnded = function(input: InputObject): ()
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						stopDragging()
					end
				end,

				{
					NEW("UIStroke") {
						Color = studioColors.Border,
						Thickness = 1,
					},
					NEW("UIGradient") {
						Color = HUE_SEQUENCE,
					},
					NEW("Frame") {
						Size = UDim2.new(0, 4, 1, 4),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = function(): UDim2
							return UDim2.fromScale(hue(), 0.5)
						end,
						BackgroundColor3 = Color3.new(1, 1, 1),
						ZIndex = 4,

						{
							NEW("UIStroke") {
								Color = Color3.new(0, 0, 0),
								Thickness = 1,
							},
						},
					},
				},
			},

			-- Preview Swatch + Hex Input
			NEW("Frame") {
				Size = UDim2.new(1, 0, 0, 24),
				LayoutOrder = 4,
				BackgroundTransparency = 1,

				{
					NEW("Frame") {
						Size = UDim2.fromOffset(36, 24),
						BackgroundColor3 = currentColor,

						{
							NEW("UICorner") {
								CornerRadius = UDim.new(0, 4),
							},
							NEW("UIStroke") {
								Color = studioColors.Border,
								Thickness = 1,
							},
						},
					},

					NEW("TextLabel") {
						Position = UDim2.fromOffset(44, 0),
						Size = UDim2.fromOffset(26, 24),
						BackgroundTransparency = 1,
						Text = "Hex",
						TextSize = 13,
						TextColor3 = studioColors.SubText,
						TextXAlignment = Enum.TextXAlignment.Left,
					},

					vectorInputUtil.createSyncedTextBox {
						valueNode = currentColor,
						position = UDim2.fromOffset(72, 0),
						size = UDim2.new(1, -72, 1, 0),
						textSize = 13,
						format = function(c: Color3): string
							return `#{string.upper(c:ToHex())}`
						end,
						onCommit = function(rawText: string): ()
							local cleaned = string.gsub(rawText, "%s+", "")
							local ok, parsed = pcall(Color3.fromHex, cleaned)
							if ok and typeof(parsed) == "Color3" then
								applyColorToHSV(parsed)
							end
						end,
					},
				},
			},

			-- R / G / B Inputs
			NEW("Frame") {
				Size = UDim2.new(1, 0, 0, 24),
				LayoutOrder = 5,
				BackgroundTransparency = 1,

				{
					LIST {
						gap = UDim.new(0.035, 0),
						direction = Enum.FillDirection.Horizontal,
						horizontalAlign = Enum.HorizontalAlignment.Left,
						verticalAlign = Enum.VerticalAlignment.Center,
					},
					createChannelBox("R", 1, function(c: Color3): number
						return c.R
					end, function(c: Color3, r: number): Color3
						return Color3.fromRGB(r, math.round(c.G * 255), math.round(c.B * 255))
					end),
					createChannelBox("G", 2, function(c: Color3): number
						return c.G
					end, function(c: Color3, g: number): Color3
						return Color3.fromRGB(math.round(c.R * 255), g, math.round(c.B * 255))
					end),
					createChannelBox("B", 3, function(c: Color3): number
						return c.B
					end, function(c: Color3, b: number): Color3
						return Color3.fromRGB(math.round(c.R * 255), math.round(c.G * 255), b)
					end),
				},
			},
		},
	}
end
