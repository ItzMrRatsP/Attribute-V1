local Flux = require(script.Parent.Parent.Packages.Flux)
local attributes = require(script.Parent.Tabs.attributes)
local config = require(script.Parent.Tabs.config)
local options = require(script.Parent.options)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local tab = require(script.Parent.tab)

const NEW = Flux.new

return function(): Frame
	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = studioColors.BackgroundColor,
		BackgroundTransparency = 0,

		{
			options(),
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
