local Flux = require(script.Parent.Parent.Packages.Flux)
local attributesTab = require(script.Parent.Tabs.attributesTab)
local settingsTab = require(script.Parent.Tabs.settingsTab)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local tab = require(script.Parent.tab)

const NEW = Flux.new

return function()
	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = studioColors.BackgroundColor,
		BackgroundTransparency = 0,

		{
			tab {
				{
					id = "Attributes",
					component = attributesTab,
				},

				{
					id = "Settings",
					component = settingsTab,
				},
			},
		},
	}
end
