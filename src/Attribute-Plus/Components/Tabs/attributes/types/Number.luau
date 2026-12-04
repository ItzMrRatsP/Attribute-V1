local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

return function(register): ()
	register("number", function(instance: Instance, searchVal: Flux.Node<string?>): TextBox
		const key = if searchVal then searchVal:get() else searchValue:get() :: Flux.Node<string>
		const text = Flux(instance, `${key}`) :: Flux.Node<string>
		const placeHolder = Flux(instance, `${key}`) -- Won't change

		-- string pattern
		const function pattern(str: string): (string, number)
			return string.gsub(str, "%D", "") -- D - number
		end

		const function onTextFocusLost(pressed: boolean)
			if not pressed then return end

			-- Check if the text is valid number
			const NODE = pattern(text()) :: string -- It's string to begin with
			const INT = tonumber(NODE) -- Set to uint (number)
			if INT == nil then
				text:set(placeHolder:get())
				return
			end

			-- placeHolder:set(NODE)
			instance:SetAttribute(key, INT)
		end

		return NEW("TextBox") {
			TextWrapped = true,
			TextSize = 15,
			ClearTextOnFocus = false,
			TextColor3 = studioColors.MainText,
			PlaceholderColor3 = studioColors.DimmedText,
			PlaceholderText = placeHolder,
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
