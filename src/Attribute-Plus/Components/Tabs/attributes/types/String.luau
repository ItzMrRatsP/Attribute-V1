local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

return function(register): ()
	register("string", function(instance: Instance, searchVal: Flux.Node<string?>): TextBox
		local node = if searchVal then searchVal:get() else searchValue:get()
		local text = Flux(instance, `${node}`)
		local placeHolderValue = Flux(function()
			return instance:GetAttribute(node)
		end)

		local function onTextFocusLost(pressed: boolean)
			if not pressed then return end

			placeHolderValue:set(text())
			instance:SetAttribute(node, text())
		end

		return NEW("TextBox") {
			TextWrapped = true,
			TextSize = 15,
			ClearTextOnFocus = false,
			TextColor3 = studioColors.MainText,
			PlaceholderColor3 = studioColors.DimmedText,
			PlaceholderText = placeHolderValue,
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
