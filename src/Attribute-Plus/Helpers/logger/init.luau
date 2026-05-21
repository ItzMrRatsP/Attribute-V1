local Fusion = require(script.Parent.Parent.Packages.Fusion)
local logTypes = require(script.logTypes)
local settings = require(script.Parent.Parent.Modules.settings)
local logsLevel = {
	print,
	warn,
	error,
}

type log = {
	message: string,
	level: number,
}

local outputStringFormat = "[Attribute Plus]: %s"

return function(logType: string, ...)
	-- Silenced the settings
	local peekSettings = Fusion.peek(settings)
	if peekSettings.silence then
		return
	end

	local logMessage = logTypes[logType] :: log?
	local formatString = string.format(outputStringFormat, string.format(logMessage.message, ...))
	local logLevel = math.min(peekSettings.logLevel, 3)

	return debug.traceback(logsLevel[logLevel](formatString), logLevel)
end
