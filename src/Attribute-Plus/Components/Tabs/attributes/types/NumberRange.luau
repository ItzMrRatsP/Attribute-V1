local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local vectorInputUtil =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.Util.vectorInputUtil)

const function coerceNumberRange(val: unknown): NumberRange
	return if typeof(val) == "NumberRange" then val else NumberRange.new(0)
end

return function(register): ()
	register("NumberRange", function(instance: Instance, searchVal: Flux.Node<string?>): Frame
		const node = if searchVal then searchVal:get() else searchValue:get()
		const valNode = Flux(instance, `${node}`)

		const function getCurrent(): NumberRange
			return coerceNumberRange(valNode:peek())
		end

		const headerBox = vectorInputUtil.createSyncedTextBox {
			valueNode = valNode,
			position = UDim2.fromOffset(18, 0),
			size = UDim2.new(1, -18, 1, 0),
			textSize = 14,
			format = function(val: unknown): string
				local rng = coerceNumberRange(val)
				local f = vectorInputUtil.formatNumber
				return `{f(rng.Min)}, {f(rng.Max)}`
			end,
			onCommit = function(rawText: string): ()
				local parts = vectorInputUtil.splitParts(rawText)
				if #parts <= 1 or parts[2] == "" then
					local num = vectorInputUtil.parseNumber(parts[1], 0)
					instance:SetAttribute(node, NumberRange.new(num))
				else
					local cur = getCurrent()
					local a = vectorInputUtil.parseNumber(parts[1], cur.Min)
					local b = vectorInputUtil.parseNumber(parts[2], cur.Max)
					instance:SetAttribute(node, NumberRange.new(math.min(a, b), math.max(a, b)))
				end
			end,
		}

		return vectorInputUtil.createExpandableField(headerBox, function(): { Instance }
			return {
				vectorInputUtil.createAxisRow("Min", 1, valNode, function(val: unknown): number
					return coerceNumberRange(val).Min
				end, function(nextMin: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, NumberRange.new(nextMin, math.max(nextMin, cur.Max)))
				end, 26),
				vectorInputUtil.createAxisRow("Max", 2, valNode, function(val: unknown): number
					return coerceNumberRange(val).Max
				end, function(nextMax: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, NumberRange.new(math.min(cur.Min, nextMax), nextMax))
				end, 26),
			}
		end)
	end)
end
