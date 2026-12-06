local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local vectorInputUtil =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.Util.vectorInputUtil)

const function coerceUDim(val: unknown): UDim
	return if typeof(val) == "UDim" then val else UDim.new(0, 0)
end

return function(register): ()
	register("UDim", function(instance: Instance, searchVal: Flux.Node<string?>): Frame
		const node = if searchVal then searchVal:get() else searchValue:get()
		const valNode = Flux(instance, `${node}`)

		const function getCurrent(): UDim
			return coerceUDim(valNode:peek())
		end

		const headerBox = vectorInputUtil.createSyncedTextBox {
			valueNode = valNode,
			position = UDim2.fromOffset(18, 0),
			size = UDim2.new(1, -18, 1, 0),
			textSize = 14,
			format = function(val: unknown): string
				local u = coerceUDim(val)
				local f = vectorInputUtil.formatNumber
				return `{f(u.Scale)}, {f(u.Offset)}`
			end,
			onCommit = function(rawText: string): ()
				local cleaned = string.gsub(rawText, "[{}]", "")
				local parts = vectorInputUtil.splitParts(cleaned)
				if #parts <= 1 or parts[2] == "" then
					local scale = vectorInputUtil.parseNumber(parts[1], 0)
					instance:SetAttribute(node, UDim.new(scale, 0))
				else
					local cur = getCurrent()
					local scale = vectorInputUtil.parseNumber(parts[1], cur.Scale)
					local offset = math.round(vectorInputUtil.parseNumber(parts[2], cur.Offset))
					instance:SetAttribute(node, UDim.new(scale, offset))
				end
			end,
		}

		return vectorInputUtil.createExpandableField(headerBox, function(): { Instance }
			return {
				vectorInputUtil.createAxisRow("S", 1, valNode, function(val: unknown): number
					return coerceUDim(val).Scale
				end, function(scale: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, UDim.new(scale, cur.Offset))
				end),
				vectorInputUtil.createAxisRow("O", 2, valNode, function(val: unknown): number
					return coerceUDim(val).Offset
				end, function(offset: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, UDim.new(cur.Scale, math.round(offset)))
				end),
			}
		end)
	end)
end
