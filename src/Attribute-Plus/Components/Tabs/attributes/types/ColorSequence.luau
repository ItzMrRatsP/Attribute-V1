local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local colorSequenceEditor = require(script.Parent.Parent.Parent.Parent.colorSequenceEditor)
local extraWidget = require(script.Parent.Parent.Parent.Parent.Parent.Modules.extraWidget)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const GRADIENT = Flux.gradient

const function coerceColorSequence(val: unknown): ColorSequence
	return if typeof(val) == "ColorSequence"
		then val
		else ColorSequence.new(Color3.new(0, 0, 0), Color3.new(1, 1, 1))
end

return function(register): ()
	register(
		"ColorSequence",
		function(instance: Instance, searchVal: Flux.Node<string?>): TextButton
			const node = if searchVal then searchVal:get() else searchValue:get()
			const valNode = Flux(instance, `${node}`)
			const editorKey = `ColorSequence:{instance:GetDebugId()}:{node}`

			const function isActive(): boolean
				local current = extraWidget.session()
				return extraWidget.enabled() and current ~= nil and current.id == editorKey
			end

			return NEW("TextButton") {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,

				Activated = function(): ()
					extraWidget.toggle(
						editorKey,
						`ColorSequence - {node}`,
						function(): Instance
							return colorSequenceEditor(instance, node)
						end
					)
				end,

				{
					-- Studio Gradient Swatch Preview
					NEW("Frame") {
						Position = UDim2.fromOffset(3, 2),
						Size = UDim2.new(1, -22, 1, -4),
						BackgroundColor3 = Color3.new(1, 1, 1),

						{
							NEW("UICorner") {
								CornerRadius = UDim.new(0, 2),
							},
							GRADIENT {
								color = function(): ColorSequence
									return coerceColorSequence(valNode())
								end,
							},
						},
					},

					-- Studio "..." Ellipsis Indicator
					NEW("TextLabel") {
						AnchorPoint = Vector2.new(1, 0),
						Position = UDim2.fromScale(1, 0),
						Size = UDim2.new(0, 18, 1, 0),
						BackgroundColor3 = studioColors.Button,
						BackgroundTransparency = 0.25,
						Text = "⋯",
						TextSize = 13,
						TextColor3 = studioColors.MainText,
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
		end
	)
end
