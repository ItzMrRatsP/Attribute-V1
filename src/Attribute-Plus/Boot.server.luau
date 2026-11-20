local RunService = game:GetService("RunService")
local Flux = require(script.Parent.Packages.Flux)
local collection = require(script.Parent.Modules.collection)
local defaultSettings = require(script.Parent.Modules.defaultSettings)
local enabled = require(script.Parent.Modules.enabled)
local logger = require(script.Parent.Helpers.logger)
local meta = require(script.Parent.Modules.meta)
local mouse = require(script.Parent.Modules.mouse)
local root = require(script.Parent.Components.main)
local settings = require(script.Parent.Modules.settings)

const SETTING_KEY = "Attribute_Plus_Test_002"
const TOOL_BAR = plugin:CreateToolbar(meta.name)
const EDIT = Flux.edit

const X_PADDING, Y_PADDING = 140, 125

const PLUGIN_BUTTON = TOOL_BAR:CreateButton(
	"open_attribute_plus",
	"Enables the Attribute Plus interface, providing access to its enhanced attribute management features.",
	meta.icon,
	meta.name
)

local initialSettings = plugin:GetSetting(SETTING_KEY)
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

-- Visible for the first time when you download the plugin
-- Edit the widget to be Enabled once the "Enabled" is set to true *set to true by default*
EDIT(widget) {
	Title = meta.name,
	Enabled = Flux.model(enabled), --// Model the Enabled for sync
	{ root() }, -- Parent the root inside of the widget
}

const PRE_RENDER_CONNECTION = RunService.PreRender:Connect(function(a0: number)
	local relative = widget:GetRelativeMousePosition()
	local absSize = widget.AbsoluteSize
	mouse:set(
		Vector2.new(
			math.clamp(relative.X, 15, math.max(absSize.X - X_PADDING, 15)),
			math.min(relative.Y, absSize.Y - Y_PADDING)
		)
	)
end)

local function onButtonClicked(): ()
	-- On button clicked, do as stated
	enabled:set(not enabled(), true)
end

local function onPluginRemoved(): ()
	if collection:IsDestroyed() then return end
	logger("plugin_destroyed")

	collection:Destroy()
	PRE_RENDER_CONNECTION:Disconnect()
end

PLUGIN_BUTTON.Click:Connect(onButtonClicked)
plugin.Unloading:Connect(onPluginRemoved)

-- Check the empty values in setting, Concile it
-- The concile process
-- @TODO: To fix: Settings not saving
local reconcile = {}

-- Loop through default settings to check what we're missing and what not
for key, value in defaultSettings do
	-- Check if the key exist inside of the settings
	if not initialSettings[key] then
		-- Process the key into settings
		reconcile[key] = value
	else
		reconcile[key] = initialSettings[key]
	end
end

print(reconcile)

-- Check when mouse of the user clicked
-- Reload the existing settings into the saved settings
plugin:SetSetting(SETTING_KEY, reconcile)

-- Should the widget be enabled by default (Depends on the conciled values)
widget.Enabled = reconcile.enabledByDefault

-- Reactive value (settings) will call the function when changed (Should update the data right there and then)
Flux.effect(Flux.on(settings, function(): ()
	local node = settings()
	local success, err = pcall(function(): ()
		plugin:SetSetting(SETTING_KEY, node)
	end)

	if not success then
		logger("settings_save_failure", err)
		return
	end

	logger("successfully_saved_settings")
end))
