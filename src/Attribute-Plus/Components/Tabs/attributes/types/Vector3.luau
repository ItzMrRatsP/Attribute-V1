local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const LIST = Flux.list

const ADDRESS_SIZE = 15

return function(register): ()
	register(`vector`, function(instance: Instance): { TextBox }
		-- Return x/y/z options!
		const NODE = searchValue:get()

		-- DEFAULT
		const ATTRIBUTE = Flux(instance, `${NODE}`)
		const X, Y, Z = Flux(ATTRIBUTE().X), Flux(ATTRIBUTE().Y), Flux(ATTRIBUTE().Z)

		const function pattern(str: string): (string, number)
			return string.gsub(str, "%D", "") -- D - number
		end

		local function applyPosition(pressed: boolean)
			if not pressed then return end

			const NODE_X, NODE_Y, NODE_Z = pattern(X()), pattern(Y()), pattern(Z())
			const INT_X, INT_Y, INT_Z = tonumber(NODE_X), tonumber(NODE_Y), tonumber(NODE_Z) -- Set to uint (number)
			if not INT_X or not INT_Y or not INT_Z then
				warn("Failure in numerical")
				return
			end

			instance:SetAttribute(NODE, vector.create(INT_X, INT_Y, INT_Z))
		end

		return {
			-- LIST
			LIST {
				gap = UDim.new(0, 5),
				direction = Enum.FillDirection.Horizontal,
				horizontalAlign = Enum.HorizontalAlignment.Center,
				verticalAlign = Enum.VerticalAlignment.Top,
			},

			-- X Axis
			NEW("TextBox") {
				TextWrapped = true,
				TextSize = 15,
				ClearTextOnFocus = false,
				TextColor3 = studioColors.MainText,
				PlaceholderColor3 = studioColors.DimmedText,
				LayoutOrder = 1,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 45, 1, 0),

				--// Two way sync again
				Text = Flux.model(X),
				FocusLost = applyPosition,

				{
					NEW("TextLabel") {
						Position = UDim2.fromOffset(0, -ADDRESS_SIZE + 5),
						Text = "X",
						TextScaled = true,
						TextColor3 = studioColors.SubText,
						Size = UDim2.new(1, 0, 0, ADDRESS_SIZE),
						TextTransparency = 0.45,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Center,
					},
					NEW("UIStroke") {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Transparency = 0.45,
						Color = studioColors.Button,
						Thickness = 2,
					},
				},
			},

			-- Y Axis
			NEW("TextBox") {
				TextWrapped = true,
				TextSize = 15,
				ClearTextOnFocus = false,
				TextColor3 = studioColors.MainText,
				PlaceholderColor3 = studioColors.DimmedText,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 45, 1, 0),

				--// Two way sync again
				Text = Flux.model(Y),
				FocusLost = applyPosition,
				LayoutOrder = 2,

				{
					NEW("TextLabel") {
						Position = UDim2.fromOffset(0, -ADDRESS_SIZE + 5),
						Text = "Y",
						TextScaled = true,
						TextColor3 = studioColors.MainText,
						Size = UDim2.new(1, 0, 0, ADDRESS_SIZE),
						TextTransparency = 0.45,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Center,
					},

					NEW("UIStroke") {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Transparency = 0.45,
						Color = studioColors.Button,
						Thickness = 2,
					},
				},
			},

			-- Z Axis
			NEW("TextBox") {
				TextWrapped = true,
				TextSize = 15,
				ClearTextOnFocus = false,
				TextColor3 = studioColors.MainText,
				PlaceholderColor3 = studioColors.DimmedText,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 45, 1, 0),
				LayoutOrder = 3,
				Text = Flux.model(Z),
				FocusLost = applyPosition,

				{
					NEW("TextLabel") {
						Position = UDim2.fromOffset(0, -ADDRESS_SIZE + 5),
						Text = "Z",
						TextScaled = true,
						TextColor3 = studioColors.MainText,
						Size = UDim2.new(1, 0, 0, ADDRESS_SIZE),
						TextTransparency = 0.45,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Center,
					},
					NEW("UIStroke") {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Transparency = 0.45,
						Color = studioColors.Button,
						Thickness = 2,
					},
				},
			},
		}
	end)
end
