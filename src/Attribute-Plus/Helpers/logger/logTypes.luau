return {
	["successfully_saved_settings"] = {
		message = [[
            Successfully saved plugin settings;
            The plugin settings are in sync with latest version of the settings.
        ]],
		level = 1, -- Basic print
	},
	["settings_save_failure"] = {
		message = [[
            Failed to save plugin settings, The following encounter: %s
            Read more at: https://itzmrratsp.com/attribute-plus/save-failure
        ]],
	},
	["plugin_destroyed"] = {
		message = [[
            Attribute Plus plugin was destroyed, Removing all previous instances from collector
        ]],
		level = 1,
	},
	["type_error"] = {
		message = [[
            %s type is not supported in the current version of attribute plus;
            Read more at: https://itzmrratsp.com/attribute-plus/supported-types
        ]],

		level = 3,
	},
}
