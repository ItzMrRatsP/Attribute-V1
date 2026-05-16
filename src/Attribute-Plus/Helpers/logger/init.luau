local logTypes = require(script.logTypes)
local logsLevel = {
	print,
	warn,
	error,
}

type log = {
	message: string,
	level: number,
}

local outputStringFormat = "[Attribute Plus]: %+s"

return function(logType: string, ...)
	local logMessage = logTypes[logType] :: log?

	local formatString = string.format(
		outputStringFormat,
		string.format(logMessage.message, ...)
	)
	return debug.traceback(
		logsLevel[logMessage.level](formatString),
		logMessage.level
	)
end
