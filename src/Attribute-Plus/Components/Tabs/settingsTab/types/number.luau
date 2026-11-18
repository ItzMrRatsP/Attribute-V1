local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local settings = require(script.Parent.Parent.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

return function(register): ()
	register("number", function(key: string, customClamp: number)
		local text = Flux()

		local function onTextFocusLost(pressed: boolean)
			if not pressed then return end

			local sub = text():gsub("%D+", "")
			if sub ~= "" then
				local number = tonumber(sub)
				local node = settings()
				node[key] = math.min(number, customClamp or 255)

				settings:set(node, true)
			end
		end

		--// Returns the textbox
		return NEW("TextBox") {
			TextScaled = true,
			ClearTextOnFocus = false,
			TextColor3 = studioColors.MainText,
			PlaceholderColor3 = studioColors.DimmedText,
			PlaceholderText = Flux(function()
				local updatedInt = settings()[key]
				return updatedInt
			end),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.1, 0.375),

			--// Two way sync again
			Text = Flux.model(text),
			FocusLost = onTextFocusLost,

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
	end)
end
