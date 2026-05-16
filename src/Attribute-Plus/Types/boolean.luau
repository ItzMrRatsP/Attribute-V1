local types = require(script.Parent.Parent.Modules.types)

return function(register: types.register)
	register("boolean", function(scope, value: string)
		-- Return the component for type string
	end)
end
