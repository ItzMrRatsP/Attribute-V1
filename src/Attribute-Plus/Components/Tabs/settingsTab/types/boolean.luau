local settings = require(script.Parent.Parent.Parent.Parent.Parent.Modules.settings)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)
local types = require(script.Parent.Parent.Parent.Parent.Parent.Modules.types)

local Fusion = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Fusion)

local peek = Fusion.peek

return function(register: types.register)
	register("boolean", function(scope, key: string)
		return scope:New("TextButton") {
			BackgroundColor3 = studioColors.BooleanColor,
			BackgroundTransparency = scope:Computed(function(use): number
				local _setting = use(settings)
				return if _setting[key] then 0.15 else 1
			end),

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

				scope:New("ImageLabel") {
					Image = "rbxassetid://18926561608",
					ImageColor3 = studioColors.BackgroundColor,
					ImageTransparency = scope:Computed(function(use): number
						local _setting = use(settings)
						return if _setting[key] then 0 else 1
					end),

					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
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
