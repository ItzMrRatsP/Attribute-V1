local Fusion = require(script.Parent.Parent.Packages.Fusion)
local tab = require(script.Parent.tab)
return function(mainScope)
	return mainScope:New("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(21, 21, 21),
		BackgroundTransparency = 0,

		[Fusion.Children] = {
			-- mainScope:New("UIScale") {
			-- 	Scale = 0.95,
			-- },
			tab(mainScope, {
				{
					id = "test",
					component = function(scope)
						return scope:New("Frame") {
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 0,
							BackgroundColor3 = Color3.fromRGB(36, 8, 8),
						}
					end,
				},

				{
					id = "try",
					component = function(scope)
						return scope:New("Frame") {
							Size = UDim2.fromScale(1, 1),
							BackgroundTransparency = 0,
							BackgroundColor3 = Color3.fromRGB(155, 56, 56),
						}
					end,
				},
			}),
		},
	}
end
