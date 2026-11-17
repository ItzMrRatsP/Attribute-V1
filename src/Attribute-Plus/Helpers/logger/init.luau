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

local outputStringFormat = "[LOG]: %s"

return function(logType: string, ...): ()
	-- Silenced the settings
	local peekSettings = settings()
	if peekSettings.silence then
		return
	end

	local logMessage = logTypes[logType] :: log?
	local formatString = string.format(outputStringFormat, string.format(logMessage.message, ...))

	-- Is it necessary to have debug.traceback depends on the plugin
	return logsLevel[logMessage.level](formatString)
end
