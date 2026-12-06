local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local colorPicker = require(script.Parent.Parent.Parent.Parent.colorPicker)
local extraWidget = require(script.Parent.Parent.Parent.Parent.Parent.Modules.extraWidget)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new

const function coerceColor(val: unknown): Color3
	return if typeof(val) == "Color3" then val else Color3.new(1, 1, 1)
end

return function(register): ()
	register("Color3", function(instance: Instance, searchVal: Flux.Node<string?>): TextButton
		const node = if searchVal then searchVal:get() else searchValue:get()
		const valNode = Flux(instance, `${node}`)
		const pickerKey = `Color3:{instance:GetDebugId()}:{node}`

		const function isActive(): boolean
			local current = extraWidget.session()
			return extraWidget.enabled() and current ~= nil and current.id == pickerKey
		end

		return NEW("TextButton") {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			Activated = function(): ()
				extraWidget.toggle(pickerKey, `Color3 - {node}`, function(): Instance
					return colorPicker(instance, node)
				end)
			end,

			{
				NEW("Frame") {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 3, 0.5, 0),
					Size = UDim2.fromOffset(14, 14),
					BackgroundColor3 = function(): Color3
						return coerceColor(valNode())
					end,

					{
						NEW("UICorner") {
							CornerRadius = UDim.new(0, 3),
						},
						NEW("UIStroke") {
							Color = studioColors.Border,
							Transparency = 0.3,
							Thickness = 1,
						},
					},
				},

				NEW("TextLabel") {
					Position = UDim2.fromOffset(21, 0),
					Size = UDim2.new(1, -23, 1, 0),
					BackgroundTransparency = 1,
					TextSize = 13,
					TextTruncate = Enum.TextTruncate.AtEnd,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextColor3 = studioColors.MainText,
					Text = function(): string
						local col = coerceColor(valNode())
						return `#{string.upper(col:ToHex())}`
					end,
				},

				NEW("UIStroke") {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Transparency = function(): number
						return if isActive() then 0.1 else 0.45
					end,
					Color = function(): Color3
						return if isActive() then studioColors.MainButton else studioColors.Button
					end,
					Thickness = 2,
				},
			},
		}
	end)
end
