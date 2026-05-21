local settings = require(script.Parent.Parent.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)
local types = require(script.Parent.Parent.Parent.Parent.Parent.Modules.types)

local Fusion = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Fusion)

local peek = Fusion.peek

return function(register: types.register)
	register("number", function(scope: types.scope, key: string, customClamp: number)
		local text = scope:Value("")

		return scope:New("TextBox") {
			TextScaled = true,
			ClearTextOnFocus = false,
			TextColor3 = studioColors.MainText,
			PlaceholderColor3 = studioColors.DimmedText,
			PlaceholderText = "0",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.1, 0.375),

			Text = scope:Computed(function(use)
				local updatedInt = use(settings)[key]
				return updatedInt
			end),

			[Fusion.Out("Text")] = text,
			[Fusion.OnEvent("FocusLost")] = function(pressed)
				if not pressed then
					return
				end

				local sub = peek(text):gsub("%D+", "")
				if sub == "" then
					return
				end

				local number = tonumber(sub)
				local read = peek(settings)

				read[key] = math.min(number, customClamp or 255)
				settings:set(read)
			end,

			[Fusion.Children] = {
				-- scope:New("UICorner") {
				-- 	CornerRadius = UDim.new(0.2, 0),
				-- },

				scope:New("UIStroke") {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Transparency = 0.45,
					Color = studioColors.Button,
					Thickness = 2,
				},
			},
		}
	end)
end
