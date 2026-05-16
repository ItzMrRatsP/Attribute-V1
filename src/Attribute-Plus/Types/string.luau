local types = require(script.Parent.Parent.Modules.types)

return function(register: types.register)
	register("string", function(value: string)
		-- Return the component for type string
	end)
end
