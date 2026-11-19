local Flux = require(script.Parent.Parent.Parent.Parent.Packages.Flux)
local main = require(script.Parent.Parent.Parent.main)

return {
	render = function(self): Frame
		local scope, inst = Flux.scope(function()
			return main()
		end)

		inst.Parent = self.target

		return function()
			scope:Destroy()
		end
	end,
}

-- return {
-- 	fusion = Fusion,
-- 	story = function(p)
-- 		local scope = p.scope
-- 		local frame = main(scope)

-- 		frame.Parent = p.target
-- 	end,
-- }
