local ServerStorage = game:GetService("ServerStorage")
local Flux = require(ServerStorage["Attribute-Plus"].Packages.Flux)

return function(uiLayout: UIListLayout | UIGridLayout, offset: number?)
	local a = Flux.property(uiLayout, "AbsoluteContentSize")
	return Flux(function(): UDim2
		return UDim2.fromOffset(0, a().Y + (offset or 0))
	end)
end
