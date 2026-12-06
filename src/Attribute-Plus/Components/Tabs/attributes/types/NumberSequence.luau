local Flux = require(script.Parent.Parent.Parent.Parent.Parent.Packages.Flux)
local extraWidget = require(script.Parent.Parent.Parent.Parent.Parent.Modules.extraWidget)
local numberSequenceEditor =
	require(script.Parent.Parent.Parent.Parent.numberSequenceEditor)
local searchValue = require(script.Parent.Parent.Parent.Parent.Parent.Modules.searchValue)
local sequenceUtil = require(script.Parent.Parent.Parent.Parent.Parent.Modules.Util.sequenceUtil)
local studioColors = require(script.Parent.Parent.Parent.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const FOR_INDEX = Flux.forIndex

const CURVE_COLOR = Color3.fromRGB(235, 85, 85)

const function coerceNumberSequence(val: unknown): NumberSequence
	return if typeof(val) == "NumberSequence" then val else NumberSequence.new(0, 1)
end

return function(register): ()
	register(
		"NumberSequence",
		function(instance: Instance, searchVal: Flux.Node<string?>): TextButton
			const node = if searchVal then searchVal:get() else searchValue:get()
			const valNode = Flux(instance, `${node}`)
			const editorKey = `NumberSequence:{instance:GetDebugId()}:{node}`
			local previewSize = Flux(Vector2.new(80, 16))

			const function isActive(): boolean
				local current = extraWidget.session()
				return extraWidget.enabled() and current ~= nil and current.id == editorKey
			end

			local segments = Flux(function()
				local seq = coerceNumberSequence(valNode())
				local kps = seq.Keypoints
				local out = table.create(math.max(#kps - 1, 0))
				for i = 1, #kps - 1 do
					out[i] = { a = kps[i], b = kps[i + 1] }
				end
				return out
			end)

			local bounds = Flux(function(): Vector2
				local yMin, yMax = sequenceUtil.getNumberBounds(coerceNumberSequence(valNode()))
				return Vector2.new(yMin, yMax)
			end)

			return NEW("TextButton") {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,

				Activated = function(): ()
					extraWidget.toggle(
						editorKey,
						`NumberSequence - {node}`,
						function(): Instance
							return numberSequenceEditor(instance, node)
						end
					)
				end,

				{
					-- Mini Curve Preview Canvas
					NEW("Frame") {
						Position = UDim2.fromOffset(3, 2),
						Size = UDim2.new(1, -22, 1, -4),
						BackgroundColor3 = studioColors.InputFieldBackground,
						BackgroundTransparency = 0.25,
						ClipsDescendants = true,

						__REF = function(ref: Frame): ()
							if ref.AbsoluteSize.X > 0 then
								previewSize:set(ref.AbsoluteSize)
							end
						end,

						_AbsoluteSize = function(sz: Vector2): ()
							if sz.X > 0 and sz.Y > 0 then
								previewSize:set(sz)
							end
						end,

						{
							FOR_INDEX(segments, function(_: number, segNode)
								local function calc(): (UDim2, UDim2, number)
									local seg = segNode()
									local sz = previewSize()
									local b = bounds()
									local span = math.max(b.Y - b.X, 1e-4)
									local padY = 2
									local h = math.max(sz.Y - padY * 2, 2)

									local x1 = seg.a.Time * sz.X
									local y1 = padY + (1 - math.clamp((seg.a.Value - b.X) / span, 0, 1)) * h
									local x2 = seg.b.Time * sz.X
									local y2 = padY + (1 - math.clamp((seg.b.Value - b.X) / span, 0, 1)) * h

									local dx = x2 - x1
									local dy = y2 - y1
									local len = math.sqrt(dx * dx + dy * dy)
									return UDim2.fromOffset((x1 + x2) * 0.5, (y1 + y2) * 0.5),
										UDim2.fromOffset(len, 1.5),
										math.deg(math.atan2(dy, dx))
								end

								return NEW("Frame") {
									AnchorPoint = Vector2.new(0.5, 0.5),
									BackgroundColor3 = CURVE_COLOR,
									Position = function(): UDim2
										local p = calc()
										return p
									end,
									Size = function(): UDim2
										local _, s = calc()
										return s
									end,
									Rotation = function(): number
										local _, _, r = calc()
										return r
									end,
								}
							end),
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
