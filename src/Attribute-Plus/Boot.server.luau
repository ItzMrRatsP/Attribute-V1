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
const PLUGIN_BUTTON = toolbar:CreateButton(
	"open_attribute_plus",
	"Enables the Attribute Plus interface, providing access to its enhanced attribute management features.",
	meta.icon,
	meta.name
)

local widget = plugin:CreateDockWidgetPluginGuiAsync(
	"Attributes_Widget",
	DockWidgetPluginGuiInfo.new(
		Enum.InitialDockState.Right, --// Default, Docker should be at right instead of left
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
	Enabled = Flux.model(enabled), --// Model the Enabled for sync
	{
		main(),
	},
}

local function onButtonClicked(): ()
	-- On button clicked, do as stated
	enabled:set(not enabled(), true)
end

local function onPluginUnloaded(): ()
	-- TODO: If silence is set to false, Then log the plugin destroyed output!
	logger("plugin_destroyed")
	if collection.__Destroyed then return end

	collection:Destroy()
end

PLUGIN_BUTTON.Click:Connect(onButtonClicked)
plugin.Unloading:Connect(onPluginUnloaded)

if pluginSettings then
	--// Set settings to previous saved settings
	settings:set(pluginSettings)
else
	--// Replace settings with default setting instead, To have base value.
	plugin:SetSetting("Attribute-Plus-Settings", defaultSettings)
end

local initNode = settings()
widget.Enabled = initNode.enabledByDefault

Flux.effect(Flux.on(settings, function()
	local node = settings()
	local success, err = pcall(function()
		plugin:SetSetting(SETTING_KEY, node)
	end)

	if not success then
		logger("settings_save_failure", err)
		return
	end

	logger("successfully_saved_settings")
end))
