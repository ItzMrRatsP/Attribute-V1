local Fusion = require(script.Parent.Parent.Parent.Parent.Packages.Fusion)
local main = require(script.Parent.Parent.Parent.main)

return {
	fusion = Fusion,
	story = function(p)
		local scope = p.scope
		local frame = main(scope)

		frame.Parent = p.target
	end,
}
