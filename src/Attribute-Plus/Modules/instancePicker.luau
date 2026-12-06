local Selection = game:GetService("Selection")

local Flux = require(script.Parent.Parent.Packages.Flux)
local collection = require(script.Parent.collection)

local instancePicker = {
	activeKey = Flux(nil :: string?),
}

local currentConnection: RBXScriptConnection? = nil
local previousSelection: { Instance }? = nil

local function restorePreviousSelection(): ()
	local saved = previousSelection
	previousSelection = nil
	if saved and #saved > 0 then
		task.defer(function(): ()
			local valid = {}
			for _, inst in saved do
				if inst.Parent ~= nil then
					table.insert(valid, inst)
				end
			end
			pcall(function(): ()
				Selection:Set(valid)
			end)
		end)
	end
end

function instancePicker.cancel(): ()
	if currentConnection then
		currentConnection:Disconnect()
		currentConnection = nil
	end
	restorePreviousSelection()
	instancePicker.activeKey:set(nil)
end

function instancePicker.toggle(key: string, onPicked: (picked: Instance) -> ()): ()
	if instancePicker.activeKey:peek() == key then
		instancePicker.cancel()
		return
	end

	instancePicker.cancel()

	previousSelection = Selection:Get()
	pcall(function(): ()
		Selection:Set {}
	end)

	instancePicker.activeKey:set(key)

	currentConnection = Selection.SelectionChanged:Connect(function(): ()
		local current = Selection:Get()
		local first = current[1]
		if not first then return end

		if currentConnection then
			currentConnection:Disconnect()
			currentConnection = nil
		end

		instancePicker.activeKey:set(nil)
		restorePreviousSelection()
		onPicked(first)
	end)
end

collection:Collect(function(): ()
	instancePicker.cancel()
end, true)

return instancePicker
