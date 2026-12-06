local Flux = require(script.Parent.Parent.Parent.Packages.Flux)
local studioColors = require(script.Parent.Parent.studioColors)

const NEW = Flux.new
const LIST = Flux.list

local vectorInputUtil = {}

const SIZE = 10.5

function vectorInputUtil.formatNumber(num: number): string
	local rounded = math.round(num * 1000) / 1000
	if rounded == 0 then rounded = 0 end
	return tostring(rounded)
end

function vectorInputUtil.parseNumber(str: string?, fallback: number?): number
	if not str then return fallback or 0 end
	local matched = string.match(str, "[+-]?%d*%.?%d+")
	local parsed = if matched then tonumber(matched) else nil
	return if parsed ~= nil then parsed else (fallback or 0)
end

function vectorInputUtil.splitParts(str: string): { string }
	local normalized = string.gsub(str, "[;|]", ",")
	return string.split(normalized, ",")
end

function vectorInputUtil.createSyncedTextBox<T>(props: {
	valueNode: Flux.Node<T>,
	format: (val: T) -> string,
	onCommit: (rawText: string) -> (),
	size: UDim2,
	position: UDim2?,
	layoutOrder: number?,
	textSize: number?,
}): TextBox
	local textSignal = Flux(props.format(props.valueNode:peek()))

	Flux.effect(Flux.on(props.valueNode, function(val: T): ()
		textSignal:set(props.format(val), true)
	end))

	return NEW("TextBox") {
		Position = props.position or UDim2.fromOffset(0, 0),
		Size = props.size,
		LayoutOrder = props.layoutOrder or 1,
		TextSize = props.textSize or 14,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = false,
		TextColor3 = studioColors.MainText,
		PlaceholderColor3 = studioColors.DimmedText,
		BackgroundTransparency = 1,
		Text = Flux.model(textSignal),

		FocusLost = function(pressed: boolean): ()
			if pressed then props.onCommit(textSignal:peek()) end
			textSignal:set(props.format(props.valueNode:peek()), true)
		end,

		{
			NEW("UIStroke") {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Transparency = 0.45,
				Color = studioColors.Button,
				Thickness = 2,
			},
		},
	}
end

function vectorInputUtil.createAxisRow<T>(
	label: string,
	layoutOrder: number,
	valueNode: Flux.Node<T>,
	getAxis: (val: T) -> number,
	onAxisCommit: (num: number) -> (),
	labelWidth: number?
): Frame
	local width = labelWidth or 16
	return NEW("Frame") {
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		LayoutOrder = layoutOrder,

		{
			NEW("TextLabel") {
				Size = UDim2.fromOffset(width, 18),
				BackgroundTransparency = 1,
				Text = label,
				TextSize = 12,
				TextColor3 = studioColors.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
			},
			vectorInputUtil.createSyncedTextBox {
				valueNode = valueNode,
				position = UDim2.fromOffset(width + 2, 0),
				size = UDim2.new(1, -(width + 2), 1, 0),
				textSize = 13,
				format = function(val: T): string
					return vectorInputUtil.formatNumber(getAxis(val))
				end,
				onCommit = function(rawText: string): ()
					local current = getAxis(valueNode:peek())
					local nextNum = vectorInputUtil.parseNumber(rawText, current)
					onAxisCommit(nextNum)
				end,
			},
		},
	}
end

function vectorInputUtil.createSectionLabel(title: string, layoutOrder: number): TextLabel
	return NEW("TextLabel") {
		Size = UDim2.new(1, 0, 0, 14),
		LayoutOrder = layoutOrder,
		BackgroundTransparency = 1,
		Text = title,
		TextSize = 12,
		TextColor3 = studioColors.DimmedText,
		TextXAlignment = Enum.TextXAlignment.Left,
	}
end

function vectorInputUtil.createExpandableField(
	headerBox: TextBox,
	renderDropdown: () -> { Instance }
): Frame
	local expanded = Flux(false)

	return NEW("Frame") {
		Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,

		{
			LIST {
				gap = UDim.new(0, 4),
				direction = Enum.FillDirection.Vertical,
				horizontalAlign = Enum.HorizontalAlignment.Left,
				verticalAlign = Enum.VerticalAlignment.Top,
			},

			NEW("Frame") {
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				LayoutOrder = 1,

				{
					NEW("ImageButton") {
						Position = UDim2.fromScale(0, 0.5),
						AnchorPoint = Vector2.new(0, 0.5),
						Size = UDim2.fromOffset(SIZE, SIZE),
						BackgroundTransparency = 1,
						ImageColor3 = Color3.fromRGB(255, 255, 255),
						Image = Flux(function(): string
							return if expanded()
								then "rbxassetid://112515660895697"
								else "rbxassetid://76126806922095"
						end),
						-- TextColor3 = studioColors.SubText,
						-- TextSize = 13,
						-- Text = function(): string
						-- 	return if expanded() then "▾" else "▸"
						-- end,
						Activated = function(): ()
							expanded:set(not expanded:peek())
						end,
					},
					headerBox,
				},
			},

			Flux.show(expanded, function(): Frame
				return NEW("Frame") {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					LayoutOrder = 2,

					{
						Flux.padding { top = 2 },
						LIST {
							gap = UDim.new(0, 4),
							direction = Enum.FillDirection.Vertical,
							horizontalAlign = Enum.HorizontalAlignment.Left,
							verticalAlign = Enum.VerticalAlignment.Top,
						},
						renderDropdown(),
					},
				}
			end),
		},
	}
end

return vectorInputUtil
