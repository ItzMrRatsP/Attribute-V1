local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local settings = require(script.Parent.Parent.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const BOOLEAN_SIZE = 25

return function(register): ()
	register("boolean", function(key: string): TextButton
		return NEW("TextButton") {
			BackgroundColor3 = studioColors.BooleanColor,
			BackgroundTransparency = Flux(function(): number
				local node = settings()
				return if node[key] then 0.15 else 1
			end),

			Size = UDim2.fromOffset(BOOLEAN_SIZE, BOOLEAN_SIZE),

			Activated = function(): ()
				local node = settings()
				local currentValue = node[key]
				node[key] = not currentValue

				settings:set(node, true)
			end,

			{
				NEW("UIAspectRatioConstraint") {
					AspectRatio = 1,
				},

				NEW("ImageLabel") {
					Image = "rbxassetid://18926561608",
					ImageColor3 = studioColors.BackgroundColor,
					ImageTransparency = Flux(function(): number
						local node = settings()
						return if node[key] then 0 else 1
					end),

					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				},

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
