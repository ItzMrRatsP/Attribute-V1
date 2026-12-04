local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const LIST = Flux.list

return function(register): ()
	register(`vector`, function(instance: Instance, searchVal: Flux.Node<string?>): { TextBox }
		-- Return x/y/z options!
		const node = if searchVal then searchVal:get() else searchValue:get()

		-- DEFAULT
		const Val = Flux(instance, `${node}`)
		const Axis = Flux(function(): Vector3
			local val = Val:get()
			return tostring(val) or "0, 0, 0"
		end)

		const function pattern(str: string): (string, number)
			return string.gsub(str, "%D", "") -- Digits - number
		end

		local function applyPosition(pressed: boolean)
			if not pressed then return end
			local splitAxis = Axis:get():split(",")
			if
				(splitAxis[1] == "" or splitAxis[2] == "")
				or (splitAxis[2] == nil and splitAxis[3] == nil)
			then
				local int = if splitAxis[1] ~= "" then pattern(splitAxis[1]) else "0"
				if not int or int == "" then
					instance:SetAttribute(node, vector.zero)
					return
				end
				instance:SetAttribute(node, vector.one * tonumber(int))
			else
				local x, y, z =
					pattern(splitAxis[1] or "0"),
					pattern(splitAxis[2] or "0"),
					pattern(splitAxis[3] or "0")

				instance:SetAttribute(node, vector.create(tonumber(x), tonumber(y), tonumber(z)))
			end
		end

		return {
			-- LIST
			LIST {
				gap = UDim.new(0, 5),
				direction = Enum.FillDirection.Horizontal,
				horizontalAlign = Enum.HorizontalAlignment.Right,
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
				Size = UDim2.new(1, 0, 1, 0),

				Text = Flux.model(Axis),
				FocusLost = applyPosition,

				{
					-- NEW("TextLabel") {
					-- 	Position = UDim2.fromOffset(0, -ADDRESS_SIZE + 5),
					-- 	Text = "X",
					-- 	TextScaled = true,
					-- 	TextColor3 = studioColors.SubText,
					-- 	Size = UDim2.new(1, 0, 0, ADDRESS_SIZE),
					-- 	TextTransparency = 0.45,
					-- 	BackgroundTransparency = 1,
					-- 	TextXAlignment = Enum.TextXAlignment.Center,
					-- },
					NEW("UIStroke") {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Transparency = 0.45,
						Color = studioColors.Button,
						Thickness = 2,
					},
				},
			},
			-- NEW("TextBox") {
			-- 	TextWrapped = true,
			-- 	TextSize = 15,
			-- 	ClearTextOnFocus = false,
			-- 	TextColor3 = studioColors.MainText,
			-- 	PlaceholderColor3 = studioColors.DimmedText,
			-- 	BackgroundTransparency = 1,
			-- 	Size = UDim2.new(0, 45, 1, 0),

			-- 	--// Two way sync again
			-- 	Text = Flux.model(Y),
			-- 	FocusLost = applyPosition,
			-- 	LayoutOrder = 2,

			-- 	{
			-- 		NEW("TextLabel") {
			-- 			Position = UDim2.fromOffset(0, -ADDRESS_SIZE + 5),
			-- 			Text = "Y",
			-- 			TextScaled = true,
			-- 			TextColor3 = studioColors.MainText,
			-- 			Size = UDim2.new(1, 0, 0, ADDRESS_SIZE),
			-- 			TextTransparency = 0.45,
			-- 			BackgroundTransparency = 1,
			-- 			TextXAlignment = Enum.TextXAlignment.Center,
			-- 		},

			-- 		NEW("UIStroke") {
			-- 			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			-- 			Transparency = 0.45,
			-- 			Color = studioColors.Button,
			-- 			Thickness = 2,
			-- 		},
			-- 	},
			-- },
		}
	end)
end
