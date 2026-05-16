--[=[
    Repeat the function in protected call until reaching `maxRetries` or getting successful result
    @param maxRetries the max amount of retries the repeat loop can do before exit
    @param fn the function that will return result for the loop to exit if happened to return true success
]=]
return function(maxRetries: number, fn: () -> ()): any
	local retries = 0
	local success, res

	repeat
		success, res = pcall(function()
			return fn()
		end)

		if not success then task.wait(1 + retries ^ 1.2) end
	until retries > maxRetries or success
	return res
end
