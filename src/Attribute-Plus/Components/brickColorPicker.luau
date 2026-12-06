local Flux = require(script.Parent.Parent.Packages.Flux)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local vectorInputUtil = require(script.Parent.Parent.Modules.Util.vectorInputUtil)

const NEW = Flux.new
const LIST = Flux.list

local PALETTE: { BrickColor } = {}
do
	local seen: { [number]: boolean } = {}
	for i = 0, 127 do
		local bc = BrickColor.palette(i)
		if not seen[bc.Number] then
			seen[bc.Number] = true
			table.insert(PALETTE, bc)
		end
	end
end

const function coerceBrickColor(val: unknown): BrickColor
	return if typeof(val) == "BrickColor" then val else BrickColor.new("Medium stone grey")
end

return function(instance: Instance, attrName: string): Frame
	const attrNode = Flux(instance, `${attrName}`)

	local currentBrick = Flux(function(): BrickColor
		return coerceBrickColor(attrNode())
	end)

	local hoveredName = Flux(nil :: string?)

	local tileButtons: { Instance } = table.create(#PALETTE + 2)
	table.insert(
		tileButtons,
		NEW("UIPadding") {
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
		}
	)
	table.insert(
		tileButtons,
		NEW("UIGridLayout") {
			CellSize = UDim2.fromOffset(22, 22),
			CellPadding = UDim2.fromOffset(4, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}
	)

	for idx, bc in PALETTE do
		table.insert(
			tileButtons,
			NEW("TextButton") {
				LayoutOrder = idx,
				BackgroundColor3 = bc.Color,
				Text = "",

				MouseEnter = function(): ()
					hoveredName:set(bc.Name)
				end,

				MouseLeave = function(): ()
					if hoveredName:peek() == bc.Name then
						hoveredName:set(nil)
					end
				end,

				Activated = function(): ()
					instance:SetAttribute(attrName, bc)
				end,

				{
					NEW("UICorner") {
						CornerRadius = UDim.new(0, 3),
					},
					NEW("UIStroke") {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = function(): Color3
							return if currentBrick().Number == bc.Number
								then Color3.new(1, 1, 1)
								else studioColors.Border
						end,
						Thickness = function(): number
							return if currentBrick().Number == bc.Number then 2 else 1
						end,
						Transparency = function(): number
							return if currentBrick().Number == bc.Number then 0 else 0.45
						end,
					},
				},
			}
		)
	end

	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,

		{
			LIST {
				gap = UDim.new(0, 8),
				direction = Enum.FillDirection.Vertical,
				horizontalAlign = Enum.HorizontalAlignment.Left,
				verticalAlign = Enum.VerticalAlignment.Top,
			},

			-- Header + Hover Preview
			NEW("TextLabel") {
				Size = UDim2.new(1, 0, 0, 16),
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Text = function(): string
					local hover = hoveredName()
					return if hover
						then `{instance.Name} · {attrName} ({hover})`
						else `{instance.Name} · {attrName}`
				end,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextColor3 = studioColors.SubText,
				TextXAlignment = Enum.TextXAlignment.Left,
			},

			-- Selected Swatch + Name/Number Input
			NEW("Frame") {
				Size = UDim2.new(1, 0, 0, 24),
				LayoutOrder = 2,
				BackgroundTransparency = 1,

				{
					NEW("Frame") {
						Size = UDim2.fromOffset(32, 24),
						BackgroundColor3 = function(): Color3
							return currentBrick().Color
						end,

						{
							NEW("UICorner") { CornerRadius = UDim.new(0, 4) },
							NEW("UIStroke") { Color = studioColors.Border, Thickness = 1 },
						},
					},

					vectorInputUtil.createSyncedTextBox {
						valueNode = currentBrick,
						position = UDim2.fromOffset(40, 0),
						size = UDim2.new(1, -40, 1, 0),
						textSize = 13,
						format = function(bc: BrickColor): string
							return bc.Name
						end,
						onCommit = function(rawText: string): ()
							local trimmed = string.match(rawText, "^%s*(.-)%s*$") or ""
							if trimmed == "" then return end
							local asNum = tonumber(trimmed)
							local ok, nextBrick = pcall(function(): BrickColor
								return if asNum ~= nil
									then BrickColor.new(math.round(asNum))
									else BrickColor.new(trimmed :: any)
							end)
							if ok and typeof(nextBrick) == "BrickColor" then
								instance:SetAttribute(attrName, nextBrick)
							end
						end,
					},
				},
			},

			-- Studio BrickColor Palette Grid
			NEW("ScrollingFrame") {
				Size = UDim2.new(1, 0, 1, -56),
				LayoutOrder = 3,
				BackgroundTransparency = 1,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = 4,
				ScrollBarImageColor3 = studioColors.ScrollBar,
				BorderSizePixel = 0,

				tileButtons,
			},
		},
	}
end
