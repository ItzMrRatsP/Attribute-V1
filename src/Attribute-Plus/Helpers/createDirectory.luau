return function(directory: Instance): { [string]: any }
	local cache: { [string]: any } = {}

	local function register(key: string, value: any)
		if cache[key] then
			warn("double registry key", key)
			return
		end

		cache[key] = value
	end

	for _, v: Instance in directory:GetDescendants() do
		if not v:IsA("ModuleScript") then continue end
		local succ: boolean, mod: ((key: string, value: any) -> ()) -> () =
			pcall(require, v)
		if not succ then
			warn(v:GetFullName(), "failed to require", mod)
			continue
		end

		if typeof(mod) ~= "function" then
			warn(v:GetFullName(), "does not return a function")
			continue
		end

		local ok, err = pcall(mod, register)
		if not ok then
			warn(v:GetFullName(), "error during registration:", err)
		end
	end

	return cache
end
