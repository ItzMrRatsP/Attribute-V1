local StudioService = game:GetService("StudioService")

local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local instancePicker = require(script.Parent.Parent.Parent.Parent.Parent.Modules.instancePicker)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

const function resolveInstance(val: unknown): Instance?
	if typeof(val) == "Instance" then
		return val
	elseif typeof(val) == "InstanceHandle" then
		return (val :: any):Get()
	end
	return nil
end

const function buildInstanceComponent(
	instance: Instance,
	searchVal: Flux.Node<string?>
): TextButton
	const node = if searchVal then searchVal:get() else searchValue:get()
	const valNode = Flux(instance, `${node}`)
	const pickKey = `{instance:GetDebugId()}:{node}`

	local nameSignal = Flux("None")
	local nameConnection: RBXScriptConnection? = nil

	local function disconnectName(): ()
		if nameConnection then
			nameConnection:Disconnect()
			nameConnection = nil
		end
	end

	Flux.effect(Flux.on(valNode, function(rawTarget: unknown): ()
		disconnectName()
		local target = resolveInstance(rawTarget)
		if target then
			nameSignal:set(target.Name)
			nameConnection = target:GetPropertyChangedSignal("Name"):Connect(function(): ()
				nameSignal:set(target.Name)
			end)
		else
			nameSignal:set("None")
		end
	end))

	const function isPicking(): boolean
		return instancePicker.activeKey() == pickKey
	end

	return NEW("TextButton") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		__CLEAN = { disconnectName },

		Activated = function(): ()
			instancePicker.toggle(pickKey, function(picked: Instance): ()
				local ok, err = pcall(function(): ()
					instance:SetAttribute(node, picked)
				end)
				if not ok then
					warn(err)
				end
			end)
		end,

		{
			NEW("ImageLabel") {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 4, 0.5, 0),
				Size = UDim2.fromOffset(14, 14),
				BackgroundTransparency = 1,
				Visible = function(): boolean
					return not isPicking() and resolveInstance(valNode()) ~= nil
				end,
				Image = function(): string
					local target = resolveInstance(valNode())
					return if target
						then StudioService:GetClassIcon(target.ClassName).Image
						else ""
				end,
			},

			NEW("TextLabel") {
				Position = function(): UDim2
					local hasIcon = not isPicking() and resolveInstance(valNode()) ~= nil
					return if hasIcon then UDim2.fromOffset(22, 0) else UDim2.fromOffset(4, 0)
				end,
				Size = function(): UDim2
					local hasIcon = not isPicking() and resolveInstance(valNode()) ~= nil
					return if hasIcon
						then UDim2.new(1, -24, 1, 0)
						else UDim2.new(1, -8, 1, 0)
				end,
				BackgroundTransparency = 1,
				TextSize = 13,
				TextTruncate = Enum.TextTruncate.AtEnd,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = function(): Color3
					return if isPicking() then studioColors.MainButton else studioColors.MainText
				end,
				Text = function(): string
					return if isPicking() then "Click instance..." else nameSignal()
				end,
			},

			NEW("UIStroke") {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Transparency = function(): number
					return if isPicking() then 0.1 else 0.45
				end,
				Color = function(): Color3
					return if isPicking() then studioColors.MainButton else studioColors.Button
				end,
				Thickness = 2,
			},
		},
	}
end

return function(register): ()
	register("InstanceHandle", buildInstanceComponent)
	register("Instance", buildInstanceComponent)
end
