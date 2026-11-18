local Flux = require(script.Parent.Packages.Flux)
local collection = require(script.Parent.Modules.collection)
local defaultSettings = require(script.Parent.Modules.defaultSettings)
local enabled = require(script.Parent.Modules.enabled)
local logger = require(script.Parent.Helpers.logger)
local main = require(script.Parent.Components.main)
local meta = require(script.Parent.Modules.meta)
local settings = require(script.Parent.Modules.settings)

local SETTING_KEY = "Attribute_Plus_Test_002"

local toolbar = plugin:CreateToolbar(meta.name)
local pluginSettings = plugin:GetSetting(SETTING_KEY)

const EDIT = Flux.edit

local enableAttributePlus = toolbar:CreateButton(
	"enable_attribute_plus",
	"Enable the Attribute Plus interface",
	meta.icon,
	meta.name
)

local widget = plugin:CreateDockWidgetPluginGuiAsync(
	"__attributes__",
	DockWidgetPluginGuiInfo.new(
		Enum.InitialDockState.Right, -- Default, Docker should be at right instead of left
		false,
		false,
		meta.widgetSize.x,
		meta.widgetSize.y,
		meta.widgetSize.x,
		meta.widgetSize.y
	)
)

EDIT(widget) {
	Title = meta.name,
	-- [Fusion.Out("Enabled")] = enabled,
	Enabled = Flux(function()
		return enabled()
	end),

	{
		main(),
	},
}

Flux.model(widget, enabled, "Enabled")

local function onEnableButtonClicked()
	-- On button clicked, do as stated
	enabled:set(not enabled(), true)
end

local function onPluginUnloaded()
	-- TODO: If silence is set to false, Then log the plugin destroyed output!
	logger("plugin_destroyed")
	if collection.__Destroyed then
		return
	end

	collection:Destroy()
end

enableAttributePlus.Click:Connect(onEnableButtonClicked)
plugin.Unloading:Connect(onPluginUnloaded)

if pluginSettings then
	-- Set settings to previous saved settings
	settings:set(pluginSettings)
else
	-- Replace settings with default setting instead, To have base value.
	plugin:SetSetting("Attribute-Plus-Settings", defaultSettings)
end

widget.Enabled = settings().enabledByDefault
Flux.effect(Flux.on(settings, function()
	local updatedSettings = settings()
	local success, err = pcall(function()
		plugin:SetSetting(SETTING_KEY, updatedSettings)
	end)

	if not success then
		logger("settings_save_failure", err)
		return
	end

	logger("successfully_saved_settings")
end))
