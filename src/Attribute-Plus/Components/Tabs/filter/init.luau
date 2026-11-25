local AttributesUtil = require(script.Parent.Parent.Parent.Modules.Util.AttributesUtil)
local Flux = require(script.Parent.Parent.Parent.Packages.Flux)
local collector = require(script.Parent.Parent.Parent.Helpers.collector)
local directory = require(script.Parent.Parent.Parent.Modules.searchPath)

const NEW = Flux.new
const COLLECTION = collector.new()

-- Create Filter Tab
return function(): Frame
	local list = Flux {}

	const function insert(a0: Instance, key): ()
		const NODE = list:get()
		const VALUE = Flux(a0, `${key}`)
		if NODE[key] then
			NODE[key][a0] = VALUE
		else
			NODE[key] = { [a0] = VALUE }
		end
		list:set(NODE, true)
	end

	const function remove(a0: Instance, key)
		const NODE = list:get()
		if NODE[key] then NODE[key][a0] = nil end

		list:set(NODE, true)
	end

	const function bindAttributeEvents(inst: Instance, k: string): RBXScriptConnection
		return inst:GetAttributeChangedSignal(k):Connect(function()
			const VALUE = inst:GetAttribute(k)
			const NODE = list:get()
			if VALUE == nil then
				if NODE[k] and NODE[k][inst] then remove(inst, k) end
			else
				if NODE[k] and not NODE[k][inst] then insert(inst, k) end
			end
		end)
	end

	const function setEvents(root: Instance)
		local events = AttributesUtil.getEvent(root)

		COLLECTION:Collect(
			events.added:Connect(function(a0: Instance)
				for k, v in a0:GetAttributes() do
					insert(a0, k, v)
				end
			end),
			"Disconnect"
		)

		COLLECTION:Collect(
			events.removed:Connect(function(a0: Instance)
				for k in a0:GetAttributes() do
					remove(k)
				end
			end),
			"Disconnect"
		)

		for _, instance in AttributesUtil.getChildren(root) do
			for k, v in instance:GetAttributes() do
				COLLECTION:Collect(bindAttributeEvents(instance, k), "Disconnect")
				insert(instance, k, v)
			end
		end
	end

	for _, root in directory do
		setEvents(root)
	end

	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.75,

		-- Check the directory for all possible attributes
	}
end
