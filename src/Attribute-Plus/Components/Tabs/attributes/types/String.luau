local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

return function(register): ()
	register("string", function(instance: Instance, attribute: string): TextBox
		local function WithDefault(val, default)
			return Flux(function(): any
				return if val() ~= nil then val() else default
			end)
		end

		local text = WithDefault(Flux(instance, `${attribute}`), "None")
		local function onTextFocusLost(pressed: boolean)
			if not pressed then return end
			instance:SetAttribute(attribute, text())
		end

<<<<<<< HEAD
		-- Create the String option
=======
>>>>>>> b962254eff4437d63e8c7519409f876fa91da13d
		return NEW("TextBox") {
			-- TextScaled = true,
			TextWrapped = true,
			TextSize = 15,
			ClearTextOnFocus = false,
			TextColor3 = studioColors.MainText,
			PlaceholderColor3 = studioColors.DimmedText,
			PlaceholderText = text,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 1),

			--// Two way sync again
			Text = Flux.model(text),
			FocusLost = onTextFocusLost,

			{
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
