--!strict

--[=[
	Made by @ItzMrRatsP
	Last Updated: Mid 2025
]=]

type emptyFunction = () -> ()
export type Collector<T> = {
	-- Collector methods
	Collect: (
		self: Collector<T>,
		object: T,
		cleanup: string?,
		additional: { index: any?, group: any? }
	) -> (),

	IsDestroyed: (self: Collector<T>) -> boolean,
	CleanUp: (self: Collector<T>, group: string?) -> (),
	Destroy: (self: Collector<T>) -> (),
	LinkGroupToInstance: (self: Collector<T>, obj: Instance?, group: string?) -> (),
	LinkToInstance: (self: Collector<T>, obj: Instance?) -> (),
}

type Object = Instance | thread | RBXScriptConnection | () -> any
type CollectedObject<T, U> = {
	object: T,
	cleanup: U,
	group: string?,
	index: any, -- Can be a string or number
}

local NOT_FOUND_ERROR = "%s not found in the objects, please provide valid index to remove"
local GROUP_NULL =
	'Group "%s" does not exist. Verify the group name is correct and has been properly configured.'

local COLLECTOR_IS_DESTROYING =
	"Collector is destroying, We cannot add any object to this Collector anymore"
local METHOD_NOT_EXIST =
	"%s method doesn't exist as Private.CleanUp method, Please try to input valid Private.cleanUp method"
local INVALID_METHOD =
	"You need %s type for Private.cleanUp method of this object, But you're providing %s"
local INVALID_OBJECT = "The provided object is %s, Please provide an valid object"

-- local DEFAULT_METHODS = {
-- 	["Instance"] = "Destroy",
-- 	["RBXScriptSignal"] = "Disconnect",
-- 	["RBXScriptConnection"] = "Disconnect",
-- }

local LEVEL_TO_OUTPUT = {
	[1] = print,
	[2] = warn,
	[3] = error,
}

local Collector = {}
local Private = {}

--[=[
	Logs an operation performed by the Collector.
	1 = print
	2 = warn
	3 = error
]=]
function Private.tell(logString: any, level: number, ...): string
	local outputMethod = LEVEL_TO_OUTPUT[level] :: (string) -> ()
	local formatString = string.format(logString, ...)

	return debug.traceback(outputMethod(formatString), level)
end

function Private.swoosh(collected: CollectedObject<Object, (Object) -> ()>)
	-- The cleanup method is already resolved, so call it directly.
	local cleanup = collected.cleanup
	if cleanup then
		cleanup(collected.object)
		return
	end

	local object = collected.object
	local objectType = typeof(object)

	if objectType == "Instance" then
		local destroyMethod = (object :: Instance).Destroy
		if destroyMethod then destroyMethod(object :: Instance) end
	elseif objectType == "RBXScriptConnection" then
		if not (object :: RBXScriptConnection).Connected then return end

		local disconnect = (object :: RBXScriptConnection).Disconnect
		if disconnect then disconnect(object :: RBXScriptConnection) end
	elseif objectType == "function" then
		-- Functions are used as cleanup callbacks, so invoke them when cleaning up.
		(object :: emptyFunction)()
	elseif objectType == "thread" then
		-- A dead thread has already finished and does not need to be cancelled.
		local status = coroutine.status(object :: thread)
		if status == "dead" then return end

		task.cancel(object :: thread)
	end
end

-- Returns whether the Collector has been destroyed.
function Private.IsDestroyed<T>(self): T
	return self.__Destroyed
end

-- Collector.new -> Constructor function for the Collector class
function Collector.new<T>(): Collector<T>
	local self = {}

	-- Create the default group for objects that are not assigned to a specific group.
	self._Groups = {
		["Default"] = {},
	}

	self._AssignedObjects = {}

	self.Collect = Private.Add
	self.Remove = Private.Remove
	self.CleanUp = Private.CleanUp
	self.Destroy = Private.Destroy
	self.LinkToInstance = Private.LinkToInstance
	self.LinkGroupToInstance = Private.LinkGroupToInstance
	self.IsDestroyed = Private.IsDestroyed

	return self :: Collector<T>
end

-- Adds an object to the Collector and optionally assigns it to a group and index.
function Private:Add<T>(object: T, cleanupMethod: string?, additional: { group: any?, index: any? }) -- Additional options can specify a group and index.
	if not object then
		Private.tell(INVALID_OBJECT, 3, typeof(object))
		return
	end

	if self._IsDestroying then
		Private.tell(COLLECTOR_IS_DESTROYING, 3)
		return
	end

	local cleanupFunction

	if typeof(object) == "thread" or typeof(object) == "function" then
		if not cleanupMethod then
			Private.tell(INVALID_METHOD, 2, "boolean", typeof(cleanupMethod))
			return
		end

		if cleanupMethod and typeof(cleanupMethod) ~= "boolean" then
			Private.tell(INVALID_METHOD, 2, "boolean", cleanupMethod)
			return
		end
	else
		if cleanupMethod then
			local c = (object :: { [string]: any })[cleanupMethod] :: (self: Instance) -> ()

			if not c or typeof(c) ~= "function" then
				Private.tell(METHOD_NOT_EXIST, 2, cleanupMethod)
				return
			end

			cleanupFunction = c
		end
	end

	local objectIndex = if additional and additional.index
		then additional.index
		else #self._AssignedObjects + 1

	local objectGroup = if additional and additional.group then additional.group else "Default"

	local collectedTable = {
		index = objectIndex,
		object = object,
		cleanup = cleanupFunction,
		group = objectGroup,
	}

	-- Store the collected object by its assigned index.
	self._AssignedObjects[objectIndex] = collectedTable
	if not objectGroup then return end

	-- Create the group if it does not already exist, then add the object to it.
	local ourGroup: { [any]: any } = self._Groups[objectGroup] or {}
	table.insert(ourGroup, collectedTable)
	self._Groups[objectGroup] = ourGroup
end

function Private:LinkGroupToInstance(obj: Instance?, group: string?)
	if not obj or not obj:IsA("Instance") then
		Private.tell(INVALID_METHOD, 2, "Instance", typeof(obj))
		return
	end
	if not self._Groups[group] then
		Private.tell(NOT_FOUND_ERROR, 2, group)
		return
	end

	-- Clean up the specified group when the linked Instance is destroyed.
	self:Add(obj.Destroying:Connect(function()
		self:CleanUp(group)
	end))
end

function Private:LinkToInstance(obj: Instance?)
	if not obj or not obj:IsA("Instance") then
		Private.tell(INVALID_METHOD, 2, "Instance", typeof(obj))
		return
	end

	-- Clean up the entire Collector when the linked Instance is destroyed.
	self:Add(obj.Destroying:Connect(function()
		self:CleanUp()
	end))
end

function Private:Remove(index: string)
	if not self._AssignedObjects[index] then
		Private.tell(NOT_FOUND_ERROR, 2, index)
		return
	end

	Private.swoosh(self._AssignedObjects[index])
	self._AssignedObjects[index] = nil
end

--[=[
	Removes all objects from the Collector, or only the objects belonging to a specified group.
	Groups allow related objects to be cleaned up independently without affecting other objects.
]=]
function Private:CleanUp(group: string?)
	local toCleanup = nil
	if group then
		if not self._Groups[group] then
			Private.tell(GROUP_NULL, 2, group)
			return
		end

		toCleanup = self._Groups[group]
		self._Groups[group] = nil
	else
		-- Clone the assigned objects before clearing them so they can still be cleaned up.
		toCleanup = table.clone(self._AssignedObjects)
		table.clear(self._AssignedObjects :: { [any]: Object })
	end

	for _, object in toCleanup do
		-- Remove the object from the assigned objects table if it is still present.
		if self._AssignedObjects[object.index] then self._AssignedObjects[object.index] = nil end

		-- Run the object's cleanup method.
		Private.swoosh(object)
	end
end

function Private:Destroy()
	self:CleanUp()
	table.clear(self)

	self.__Destroyed = true
end

-- Prevent modifications to the Collector table.
return table.freeze(Collector :: { new: () -> Collector<any> })
