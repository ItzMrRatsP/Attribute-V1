local Fusion = require(script.Parent.Parent.Packages.Fusion)
local attributesTab = require(script.Parent.Tabs.attributesTab)
local settingsTab = require(script.Parent.Tabs.settingsTab)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local tab = require(script.Parent.tab)

return function(mainScope)
	return mainScope:New("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = studioColors.BackgroundColor,
		BackgroundTransparency = 0,

		[Fusion.Children] = {
			tab(mainScope, {
				{
					id = "Attributes",
					component = attributesTab,
				},

				{
					id = "Settings",
					component = settingsTab,
				},
			}),
		},
	}
end
