local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

const function formatQuoted(val: unknown): string
	return `"{if val ~= nil then tostring(val) else ""}"`
end

const function stripOuterQuotes(str: string): string
	if #str >= 2 and string.sub(str, 1, 1) == '"' and string.sub(str, -1, -1) == '"' then
		return string.sub(str, 2, -2)
	end
	return str
end

return function(register): ()
	register("string", function(instance: Instance, searchVal: Flux.Node<string?>): TextBox
		const node = if searchVal then searchVal:get() else searchValue:get()
		const attrNode = Flux(instance, `${node}`)
		local displayText = Flux(formatQuoted(attrNode:peek()))

		Flux.effect(Flux.on(attrNode, function(val: unknown): ()
			displayText:set(formatQuoted(val), true)
		end))

		local function onTextFocusLost(pressed: boolean): ()
			if pressed and attrNode:peek() ~= nil then
				local nextValue = stripOuterQuotes(displayText:peek())
				instance:SetAttribute(node, nextValue)
			end
			displayText:set(formatQuoted(attrNode:peek()), true)
		end

		return NEW("TextBox") {
			TextWrapped = true,
			TextSize = 15,
			ClearTextOnFocus = false,
			TextColor3 = studioColors.MainText,
			PlaceholderColor3 = studioColors.DimmedText,
			PlaceholderText = function(): string
				return formatQuoted(attrNode())
			end,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 1),

			Text = Flux.model(displayText),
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
