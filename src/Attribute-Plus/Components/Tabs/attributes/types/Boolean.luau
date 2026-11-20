local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
const NEW = Flux.new

return function(register)
	register(`boolean`, function(value: boolean)
		-- The color value that we're planning to register
		return NEW("TextButton") {}
	end)
end
