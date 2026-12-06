local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local vectorInputUtil =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.Util.vectorInputUtil)

const function coerceVector2(val: unknown): Vector2
	return if typeof(val) == "Vector2" then val else Vector2.zero
end

return function(register): ()
	register("Vector2", function(instance: Instance, searchVal: Flux.Node<string?>): Frame
		const node = if searchVal then searchVal:get() else searchValue:get()
		const valNode = Flux(instance, `${node}`)

		const function getCurrent(): Vector2
			return coerceVector2(valNode:peek())
		end

		const headerBox = vectorInputUtil.createSyncedTextBox {
			valueNode = valNode,
			position = UDim2.fromOffset(18, 0),
			size = UDim2.new(1, -18, 1, 0),
			textSize = 14,
			format = function(val: unknown): string
				local vec = coerceVector2(val)
				local f = vectorInputUtil.formatNumber
				return `{f(vec.X)}, {f(vec.Y)}`
			end,
			onCommit = function(rawText: string): ()
				local parts = vectorInputUtil.splitParts(rawText)
				if #parts <= 1 or parts[2] == "" then
					local num = vectorInputUtil.parseNumber(parts[1], 0)
					instance:SetAttribute(node, Vector2.one * num)
				else
					local cur = getCurrent()
					local x = vectorInputUtil.parseNumber(parts[1], cur.X)
					local y = vectorInputUtil.parseNumber(parts[2], cur.Y)
					instance:SetAttribute(node, Vector2.new(x, y))
				end
			end,
		}

		return vectorInputUtil.createExpandableField(headerBox, function(): { Instance }
			return {
				vectorInputUtil.createAxisRow("X", 1, valNode, function(val: unknown): number
					return coerceVector2(val).X
				end, function(x: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, Vector2.new(x, cur.Y))
				end),
				vectorInputUtil.createAxisRow("Y", 2, valNode, function(val: unknown): number
					return coerceVector2(val).Y
				end, function(y: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, Vector2.new(cur.X, y))
				end),
			}
		end)
	end)
end
