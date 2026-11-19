local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
const NEW = Flux.new

return function(register)
	register(`Color3`, function(value: Color3)
		-- The color value that we're planning to register
		return NEW("TextLabel")
	end)
end
