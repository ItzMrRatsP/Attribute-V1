local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local vectorInputUtil =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.Util.vectorInputUtil)

const function coerceUDim2(val: unknown): UDim2
	return if typeof(val) == "UDim2" then val else UDim2.new()
end

return function(register): ()
	register("UDim2", function(instance: Instance, searchVal: Flux.Node<string?>): Frame
		const node = if searchVal then searchVal:get() else searchValue:get()
		const valNode = Flux(instance, `${node}`)

		const function getCurrent(): UDim2
			return coerceUDim2(valNode:peek())
		end

		const headerBox = vectorInputUtil.createSyncedTextBox {
			valueNode = valNode,
			position = UDim2.fromOffset(18, 0),
			size = UDim2.new(1, -18, 1, 0),
			textSize = 14,
			format = function(val: unknown): string
				local u = coerceUDim2(val)
				local f = vectorInputUtil.formatNumber
				return string.format(
					"{%s, %s}, {%s, %s}",
					f(u.X.Scale),
					f(u.X.Offset),
					f(u.Y.Scale),
					f(u.Y.Offset)
				)
			end,
			onCommit = function(rawText: string): ()
				local cleaned = string.gsub(rawText, "[{}]", "")
				local parts = vectorInputUtil.splitParts(cleaned)
				local cur = getCurrent()

				if #parts <= 1 or parts[2] == "" then
					local n = vectorInputUtil.parseNumber(parts[1], 0)
					instance:SetAttribute(node, UDim2.fromScale(n, n))
				elseif #parts == 2 then
					local sx = vectorInputUtil.parseNumber(parts[1], cur.X.Scale)
					local sy = vectorInputUtil.parseNumber(parts[2], cur.Y.Scale)
					instance:SetAttribute(node, UDim2.new(sx, cur.X.Offset, sy, cur.Y.Offset))
				else
					local sx = vectorInputUtil.parseNumber(parts[1], cur.X.Scale)
					local ox = math.round(vectorInputUtil.parseNumber(parts[2], cur.X.Offset))
					local sy = vectorInputUtil.parseNumber(parts[3], cur.Y.Scale)
					local oy = math.round(vectorInputUtil.parseNumber(parts[4], cur.Y.Offset))
					instance:SetAttribute(node, UDim2.new(sx, ox, sy, oy))
				end
			end,
		}

		return vectorInputUtil.createExpandableField(headerBox, function(): { Instance }
			return {
				vectorInputUtil.createSectionLabel("X", 1),
				vectorInputUtil.createAxisRow("S", 2, valNode, function(val: unknown): number
					return coerceUDim2(val).X.Scale
				end, function(sx: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, UDim2.new(sx, cur.X.Offset, cur.Y.Scale, cur.Y.Offset))
				end),
				vectorInputUtil.createAxisRow("O", 3, valNode, function(val: unknown): number
					return coerceUDim2(val).X.Offset
				end, function(ox: number): ()
					local cur = getCurrent()
					instance:SetAttribute(
						node,
						UDim2.new(cur.X.Scale, math.round(ox), cur.Y.Scale, cur.Y.Offset)
					)
				end),

				vectorInputUtil.createSectionLabel("Y", 4),
				vectorInputUtil.createAxisRow("S", 5, valNode, function(val: unknown): number
					return coerceUDim2(val).Y.Scale
				end, function(sy: number): ()
					local cur = getCurrent()
					instance:SetAttribute(node, UDim2.new(cur.X.Scale, cur.X.Offset, sy, cur.Y.Offset))
				end),
				vectorInputUtil.createAxisRow("O", 6, valNode, function(val: unknown): number
					return coerceUDim2(val).Y.Offset
				end, function(oy: number): ()
					local cur = getCurrent()
					instance:SetAttribute(
						node,
						UDim2.new(cur.X.Scale, cur.X.Offset, cur.Y.Scale, math.round(oy))
					)
				end),
			}
		end)
	end)
end
