local directory = require(script.Parent.Parent.searchPath)
local payload = require(script.Parent.Parent.gameInstances)
local searchValue = require(script.Parent.Parent.searchValue)
local settings = require(script.Parent.Parent.settings)

const util = {}

function util.getChildren(root: Instance): { Instance }
	if not root:IsA("Instance") then
		error(`Path must be an instance, Can't use any methods on type {typeof(root)}`)
	end
	const NODE = settings()
	return if NODE.descendents then root:GetDescendants() else root:GetChildren()
end

function util.getEvent(
	path: Instance?
): { added: RBXScriptSignal<Instance>, removed: RBXScriptSignal<Instance> }
	if not path:IsA("Instance") then
		error(`Path must be an instance, Can't use any methods on type {typeof(path)}`)
	end
	const NODE = settings()
	return if NODE.descendents -- Setting option for checking descendents or not
		then {
			added = path.DescendantAdded,
			removed = path.DescendantRemoving,
		}
		else {
			added = path.ChildAdded,
			removed = path.ChildRemoved,
		}
end

function util.refetchPayload(collector): ()
	-- Reset last payload first
	payload:set({}, true)
	payload:update()

	-- Update payload
	for _, root in directory do
		local childrenOfDirectory = util.getChildren(root)
		--// The instances of the directory- Note: Add a way to check if instance attribute was changed or not
		for _, instance: Instance in childrenOfDirectory do
			const NODE = payload:get()
			local attributeNode = searchValue()
			if instance:GetAttribute(attributeNode) ~= nil then
				NODE[instance] = instance
				payload:set(NODE, true)
				payload:update()
			end

			collector:Collect(util.bindAttributeChanges(instance, attributeNode), "Disconnect")
			-- task.wait() -- The yield is too much
		end
	end
end

function util.onAttributeChanged(instance: Instance)
	--// Values for the node and attributes
	local node = payload()
	local attributeNode = searchValue()

	--// Assign unique cache
	if instance:GetAttribute(attributeNode) ~= nil then
		if node[instance] then return end
		node[instance] = instance -- Key -> instance, Value -> instance
		payload:set(node, true)
	else
		node[instance] = nil
		payload:set(node, true)
	end

	--// Update the game instances at the end of the day
	payload:update()
end

function util.bindAttributeChanges(
	instance: Instance,
	attribute: string,
	callback: (attributeName: string?, value: string?) -> ()
): RBXScriptConnection
	assert(instance, "Instance must be valid instance")
	return instance:GetAttributeChangedSignal(attribute):Connect(function(): ()
		--// For syncing the client value across (@TODO: use later)
		local node = instance:GetAttribute(attribute)
		if callback and typeof(callback) == "function" then callback(attribute, node) end

		--// Default binding
		util.onAttributeChanged(instance) -- Signal-frame check for the attribute value, To update the payload.
	end)
end

function util.bindSignals(collector): ()
	for _, root: Instance in directory do
		local events = util.getEvent(root)
		collector:Collect(
			events.added:Connect(function(instance: Instance)
				local attributeNode = searchValue()
				if attributeNode == "" then return end

				local node = payload()
				if instance:GetAttribute(attributeNode) ~= nil then
					node[instance] = instance
					payload:set(node, true)
					--// payload:update()
				end

				print(instance, attributeNode)

				collector:Collect(
					instance:GetAttributeChangedSignal(attributeNode):Connect(function(): ()
						util.onAttributeChanged(instance)
					end),
					"Disconnect"
				)
			end),

			"Disconnect"
		)

		collector:Collect(
			events.removed:Connect(function(instance): ()
				local attributeNode = searchValue()
				if attributeNode == "" then return end

				local node = payload()
				if instance:GetAttribute(attributeNode) ~= nil then
					--// Remove attribute and update game instances
					node[instance] = nil
					payload:set(node, true)
					payload:update()
				end
			end),

			"Disconnect"
		)
	end
end

return util
