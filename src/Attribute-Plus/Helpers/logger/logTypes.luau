return {
	-- ["successfully_saved_settings"] = {
	-- 	message = [[Successfully saved plugin settings. The plugin settings are in sync with latest version of the settings.]],
	-- 	level = 1,
	-- },
	["settings_save_failure"] = {
		message = [[Failed to save the plugin settings due to the following error: %s
Read more at: [https://itzmrratsp.com/attribute-plus/save-failure](https://itzmrratsp.com/attribute-plus/save-failure)]],
		level = 1,
	},

	["plugin_destroyed"] = {
		message = [[The Attribute Plus plugin was destroyed. Removing all previously registered instances from the collector.]],
		level = 1,
	},

	["type_error"] = {
		message = [[The %s type is not supported by the current version of Attribute Plus.
Read more at: [https://itzmrratsp.lol/attribute-plus/supported-types](https://itzmrratsp.com/attribute-plus/supported-types)]],
		level = 3,
	},
}
