local Flux = require(script.Parent.Parent.Packages.Flux)
-- Fast-way to see if table is non-empty
return function<T>(t: Flux.Node<{ [T]: T }> | { [T]: T }): boolean
	if Flux.isNode(t) then t = (t :: Flux.Node<T>):get() end
	for _, v in t do
		if v ~= nil then return false end
	end
	return true
end
