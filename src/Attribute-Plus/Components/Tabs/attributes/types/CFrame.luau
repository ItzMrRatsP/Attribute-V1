local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local vectorInputUtil =
	require(script.Parent.Parent.Parent.Parent.Parent.Modules.Util.vectorInputUtil)

const function coerceCFrame(val: unknown): CFrame
	return if typeof(val) == "CFrame" then val else CFrame.identity
end

const function decomposeCFrame(cf: CFrame): (number, number, number, number, number, number)
	local rx, ry, rz = cf:ToOrientation()
	return cf.X, cf.Y, cf.Z, math.deg(rx), math.deg(ry), math.deg(rz)
end

const function composeCFrame(
	px: number,
	py: number,
	pz: number,
	rxDeg: number,
	ryDeg: number,
	rzDeg: number
): CFrame
	return CFrame.new(px, py, pz)
		* CFrame.fromOrientation(math.rad(rxDeg), math.rad(ryDeg), math.rad(rzDeg))
end

return function(register): ()
	register("CFrame", function(instance: Instance, searchVal: Flux.Node<string?>): Frame
		const node = if searchVal then searchVal:get() else searchValue:get()
		const valNode = Flux(instance, `${node}`)

		const function getCurrent(): CFrame
			return coerceCFrame(valNode:peek())
		end

		const headerBox = vectorInputUtil.createSyncedTextBox {
			valueNode = valNode,
			position = UDim2.fromOffset(18, 0),
			size = UDim2.new(1, -18, 1, 0),
			textSize = 14,
			format = function(val: unknown): string
				local px, py, pz, rx, ry, rz = decomposeCFrame(coerceCFrame(val))
				local f = vectorInputUtil.formatNumber
				return `{f(px)}, {f(py)}, {f(pz)}, {f(rx)}, {f(ry)}, {f(rz)}`
			end,
			onCommit = function(rawText: string): ()
				local parts = vectorInputUtil.splitParts(rawText)
				local px, py, pz, rx, ry, rz = decomposeCFrame(getCurrent())

				if #parts <= 1 or (parts[2] == "" and parts[3] == nil) then
					local num = vectorInputUtil.parseNumber(parts[1], 0)
					instance:SetAttribute(node, composeCFrame(num, num, num, rx, ry, rz))
				elseif #parts <= 3 then
					local nx = vectorInputUtil.parseNumber(parts[1], px)
					local ny = vectorInputUtil.parseNumber(parts[2], py)
					local nz = vectorInputUtil.parseNumber(parts[3], pz)
					instance:SetAttribute(node, composeCFrame(nx, ny, nz, rx, ry, rz))
				else
					local nx = vectorInputUtil.parseNumber(parts[1], px)
					local ny = vectorInputUtil.parseNumber(parts[2], py)
					local nz = vectorInputUtil.parseNumber(parts[3], pz)
					local nrx = vectorInputUtil.parseNumber(parts[4], rx)
					local nry = vectorInputUtil.parseNumber(parts[5], ry)
					local nrz = vectorInputUtil.parseNumber(parts[6], rz)
					instance:SetAttribute(node, composeCFrame(nx, ny, nz, nrx, nry, nrz))
				end
			end,
		}

		return vectorInputUtil.createExpandableField(headerBox, function(): { Instance }
			return {
				vectorInputUtil.createSectionLabel("Position", 1),
				vectorInputUtil.createAxisRow("X", 2, valNode, function(val: unknown): number
					return coerceCFrame(val).X
				end, function(nx: number): ()
					local _, py, pz, rx, ry, rz = decomposeCFrame(getCurrent())
					instance:SetAttribute(node, composeCFrame(nx, py, pz, rx, ry, rz))
				end),
				vectorInputUtil.createAxisRow("Y", 3, valNode, function(val: unknown): number
					return coerceCFrame(val).Y
				end, function(ny: number): ()
					local px, _, pz, rx, ry, rz = decomposeCFrame(getCurrent())
					instance:SetAttribute(node, composeCFrame(px, ny, pz, rx, ry, rz))
				end),
				vectorInputUtil.createAxisRow("Z", 4, valNode, function(val: unknown): number
					return coerceCFrame(val).Z
				end, function(nz: number): ()
					local px, py, _, rx, ry, rz = decomposeCFrame(getCurrent())
					instance:SetAttribute(node, composeCFrame(px, py, nz, rx, ry, rz))
				end),

				vectorInputUtil.createSectionLabel("Rotation", 5),
				vectorInputUtil.createAxisRow("X", 6, valNode, function(val: unknown): number
					local _, _, _, rx = decomposeCFrame(coerceCFrame(val))
					return rx
				end, function(nrx: number): ()
					local px, py, pz, _, ry, rz = decomposeCFrame(getCurrent())
					instance:SetAttribute(node, composeCFrame(px, py, pz, nrx, ry, rz))
				end),
				vectorInputUtil.createAxisRow("Y", 7, valNode, function(val: unknown): number
					local _, _, _, _, ry = decomposeCFrame(coerceCFrame(val))
					return ry
				end, function(nry: number): ()
					local px, py, pz, rx, _, rz = decomposeCFrame(getCurrent())
					instance:SetAttribute(node, composeCFrame(px, py, pz, rx, nry, rz))
				end),
				vectorInputUtil.createAxisRow("Z", 8, valNode, function(val: unknown): number
					local _, _, _, _, _, rz = decomposeCFrame(coerceCFrame(val))
					return rz
				end, function(nrz: number): ()
					local px, py, pz, rx, ry, _ = decomposeCFrame(getCurrent())
					instance:SetAttribute(node, composeCFrame(px, py, pz, rx, ry, nrz))
				end),
			}
		end)
	end)
end
