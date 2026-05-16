local settings =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.settings)
local studioColors =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)
local types = require(script.Parent.Parent.Parent.Parent.Parent.Modules.types)

local Fusion =
	require(script.Parent.Parent.Parent.Parent.Parent.Packages.Fusion)

local peek = Fusion.peek

return function(register: types.register)
	register("boolean", function(scope, key: string)
		return scope:New("TextButton") {
			BackgroundColor3 = studioColors.MainButton,
			BackgroundTransparency = scope:Spring(
				scope:Computed(function(use)
					local _setting = use(settings)
					return if _setting[key] then 0.15 else 1
				end),

				15,
				0.75
			),

			Size = UDim2.fromScale(0.35, 0.35),

			[Fusion.OnEvent("Activated")] = function()
				local read = peek(settings)

				local currentValue = read[key]
				read[key] = not currentValue

				settings:set(read, true)
			end,

			[Fusion.Children] = {
				scope:New("UIAspectRatioConstraint") {
					AspectRatio = 1,
				},
				scope:New("UICorner") {
					CornerRadius = UDim.new(0.2, 0),
				},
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
