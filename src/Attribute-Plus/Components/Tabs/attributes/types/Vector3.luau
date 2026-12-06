local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local vectorInputUtil =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.Util.vectorInputUtil)

const function coerceVector(val: unknown): Vector3
	return if typeof(val) == "Vector3" then val else Vector3.zero
end

const function buildVectorComponent(instance: Instance, searchVal: Flux.Node<string?>): Frame
	const node = if searchVal then searchVal:get() else searchValue:get()
	const valNode = Flux(instance, `${node}`)

	const function getCurrent(): Vector3
		return coerceVector(valNode:peek())
	end

	const headerBox = vectorInputUtil.createSyncedTextBox {
		valueNode = valNode,
		position = UDim2.fromOffset(18, 0),
		size = UDim2.new(1, -18, 1, 0),
		textSize = 14,
		format = function(val: unknown): string
			local vec = coerceVector(val)
			local x = vectorInputUtil.formatNumber(vec.X)
			local y = vectorInputUtil.formatNumber(vec.Y)
			local z = vectorInputUtil.formatNumber(vec.Z)
			return `{x}, {y}, {z}`
		end,
		onCommit = function(rawText: string): ()
			local parts = vectorInputUtil.splitParts(rawText)
			if #parts <= 1 or (parts[2] == "" and parts[3] == nil) then
				local num = vectorInputUtil.parseNumber(parts[1], 0)
				instance:SetAttribute(node, Vector3.one * num)
			else
				local cur = getCurrent()
				local x = vectorInputUtil.parseNumber(parts[1], cur.X)
				local y = vectorInputUtil.parseNumber(parts[2], cur.Y)
				local z = vectorInputUtil.parseNumber(parts[3], cur.Z)
				instance:SetAttribute(node, Vector3.new(x, y, z))
			end
		end,
	}

	return vectorInputUtil.createExpandableField(headerBox, function(): { Instance }
		return {
			vectorInputUtil.createAxisRow("X", 1, valNode, function(val: unknown): number
				return coerceVector(val).X
			end, function(x: number): ()
				local cur = getCurrent()
				instance:SetAttribute(node, Vector3.new(x, cur.Y, cur.Z))
			end),
			vectorInputUtil.createAxisRow("Y", 2, valNode, function(val: unknown): number
				return coerceVector(val).Y
			end, function(y: number): ()
				local cur = getCurrent()
				instance:SetAttribute(node, Vector3.new(cur.X, y, cur.Z))
			end),
			vectorInputUtil.createAxisRow("Z", 3, valNode, function(val: unknown): number
				return coerceVector(val).Z
			end, function(z: number): ()
				local cur = getCurrent()
				instance:SetAttribute(node, Vector3.new(cur.X, cur.Y, z))
			end),
		}
	end)
end

return function(register): ()
	register("Vector3", buildVectorComponent)
	register("vector", buildVectorComponent)
end
