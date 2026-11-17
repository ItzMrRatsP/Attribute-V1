local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local settings = require(script.Parent.Parent.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

return function(register): ()
	register("number", function(key: string, customClamp: number)
		local text = Flux()
		const TEXT_BOX = NEW("TextBox") {
			TextScaled = true,
			ClearTextOnFocus = false,
			TextColor3 = studioColors.MainText,
			PlaceholderColor3 = studioColors.DimmedText,
			PlaceholderText = "0",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.1, 0.375),

			Text = Flux(function()
				local updatedInt = settings()[key]
				return updatedInt
			end),

			FocusLost = function(pressed)
				if not pressed then
					return
				end

				local sub = text():gsub("%D+", "")
				if sub == "" then
					return
				end

				local number = tonumber(sub)
				local read = settings()

				read[key] = math.min(number, customClamp or 255)
				settings:set(read)
			end,

			{
				-- scope:New("UICorner") {
				-- 	CornerRadius = UDim.new(0.2, 0),
				-- },

				NEW("UIStroke") {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Transparency = 0.45,
					Color = studioColors.Button,
					Thickness = 2,
				},
			},
		}

		Flux.link(TEXT_BOX, text, "Text")
		return TEXT_BOX
	end)
end
