local Fusion = require(script.Parent.Packages.Fusion)
local collection = require(script.Parent.Modules.collection)
local defaultSettings = require(script.Parent.Modules.defaultSettings)
local enabled = require(script.Parent.Modules.enabled)
local logger = require(script.Parent.Helpers.logger)
local main = require(script.Parent.Components.main)
local meta = require(script.Parent.Modules.meta)
local settings = require(script.Parent.Modules.settings)

local toolbar = plugin:CreateToolbar(meta.name)
local pluginSettings = plugin:GetSetting("Attribute-Plus-Settings")

local peek = Fusion.peek
local scope = Fusion.scoped(Fusion)

local enableAttributePlus = toolbar:CreateButton(
	"enable_attribute_plus",
	"Enable the Attribute Plus interface",
	meta.icon,
	meta.name
)

local widget = plugin:CreateDockWidgetPluginGuiAsync(
	"__attributes__",
	DockWidgetPluginGuiInfo.new(
		Enum.InitialDockState.Left,
		false,
		false,
		meta.widgetSize.x,
		meta.widgetSize.y,
		meta.widgetSize.x,
		meta.widgetSize.y
	)
)

scope:Hydrate(widget) {
	Title = meta.name,
	[Fusion.Out("Enabled")] = enabled,
	Enabled = scope:Computed(function(use)
		return use(enabled)
	end),

	[Fusion.Children] = {
		main(scope),
	},
}

local function onEnableButtonClicked()
	-- On button clicked, do as stated
	enabled:set(not peek(enabled))
end

local function onPluginUnloaded()
	-- TODO: If silence is set to false, Then log the plugin destroyed output!
	if not peek(settings).silence then logger("plugin_destroyed") end

	scope:doCleanup()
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
