local Flux = require(script.Parent.Parent.Packages.Flux)
local extraWidget = require(script.Parent.Parent.Modules.extraWidget)
local sequenceUtil = require(script.Parent.Parent.Modules.Util.sequenceUtil)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local vectorInputUtil = require(script.Parent.Parent.Modules.Util.vectorInputUtil)

const NEW = Flux.new
const LIST = Flux.list
const FOR_INDEX = Flux.forIndex

const CURVE_COLOR = Color3.fromRGB(235, 85, 85)
const ENVELOPE_COLOR = Color3.fromRGB(235, 130, 130)
const HANDLE_COLOR = Color3.fromRGB(235, 235, 235)

const function coerceNumberSequence(val: unknown): NumberSequence
	return if typeof(val) == "NumberSequence" then val else NumberSequence.new(0, 1)
end

const function makeLineProps(
	x1: number,
	y1: number,
	x2: number,
	y2: number
): (UDim2, UDim2, number)
	local dx = x2 - x1
	local dy = y2 - y1
	local len = math.sqrt(dx * dx + dy * dy)
	local midX = (x1 + x2) * 0.5
	local midY = (y1 + y2) * 0.5
	local angle = math.deg(math.atan2(dy, dx))
	return UDim2.fromOffset(midX, midY), UDim2.fromOffset(len, 2), angle
end

return function(instance: Instance, attrName: string): Frame
	const attrNode = Flux(instance, `${attrName}`)
	local seqSignal = Flux(coerceNumberSequence(attrNode:peek()))
	local selectedIndex = Flux(1)
	local canvasSize = Flux(Vector2.new(280, 150))

	local graphFrameRef: Frame? = nil
	local bgButtonRef: TextButton? = nil

	Flux.effect(Flux.on(attrNode, function(external: unknown): ()
		if typeof(external) == "NumberSequence" then
			seqSignal:set(external)
			local kps = external.Keypoints
			if selectedIndex:peek() > #kps then
				selectedIndex:set(#kps)
			end
		end
	end))

	local bounds = Flux(function(): Vector2
		local yMin, yMax = sequenceUtil.getNumberBounds(seqSignal())
		return Vector2.new(yMin, yMax)
	end)

	local keypointsList = Flux(function(): { NumberSequenceKeypoint }
		return seqSignal().Keypoints
	end)

	local segmentsList = Flux(function(): { { a: NumberSequenceKeypoint, b: NumberSequenceKeypoint } }
		local kps = seqSignal().Keypoints
		local out = table.create(math.max(#kps - 1, 0))
		for i = 1, #kps - 1 do
			out[i] = { a = kps[i], b = kps[i + 1] }
		end
		return out
	end)

	local selectedKeypoint = Flux(function(): NumberSequenceKeypoint
		local kps = seqSignal().Keypoints
		local idx = math.clamp(selectedIndex(), 1, #kps)
		return kps[idx] or NumberSequenceKeypoint.new(0, 0, 0)
	end)

	local function commitKeypoints(nextKps: { NumberSequenceKeypoint }): ()
		local ok, built = pcall(NumberSequence.new, nextKps)
		if ok and typeof(built) == "NumberSequence" then
			seqSignal:set(built)
			instance:SetAttribute(attrName, built)
		end
	end

	local function valueToNormY(v: number, b: Vector2): number
		local span = math.max(b.Y - b.X, 1e-4)
		return 1 - math.clamp((v - b.X) / span, 0, 1)
	end

	local function mouseToGraph(pos: Vector2): (number, number)
		if not graphFrameRef then return 0, 0 end
		local absPos = graphFrameRef.AbsolutePosition
		local absSize = graphFrameRef.AbsoluteSize
		local normX = math.clamp((pos.X - absPos.X) / math.max(absSize.X, 1), 0, 1)
		local normY = 1 - math.clamp((pos.Y - absPos.Y) / math.max(absSize.Y, 1), 0, 1)
		local b = bounds:peek()
		local val = b.X + normY * (b.Y - b.X)
		return normX, val
	end

	local function moveSelectedPoint(pos: Vector2): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		local idx = selectedIndex:peek()
		local cur = kps[idx]
		if not cur then return end

		local rawT, rawV = mouseToGraph(pos)
		local nextT = cur.Time
		if idx == 1 then
			nextT = 0
		elseif idx == #kps then
			nextT = 1
		else
			local minT = kps[idx - 1].Time + 0.001
			local maxT = kps[idx + 1].Time - 0.001
			nextT = if minT <= maxT then math.clamp(rawT, minT, maxT) else cur.Time
		end

		kps[idx] = NumberSequenceKeypoint.new(nextT, rawV, cur.Envelope)
		commitKeypoints(kps)
	end

	local function moveSelectedEnvelope(pos: Vector2): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		local idx = selectedIndex:peek()
		local cur = kps[idx]
		if not cur then return end

		local _, rawV = mouseToGraph(pos)
		local nextEnv = math.max(0, math.abs(rawV - cur.Value))
		kps[idx] = NumberSequenceKeypoint.new(cur.Time, cur.Value, nextEnv)
		commitKeypoints(kps)
	end

	local function deleteKeypointAt(idx: number): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		if idx <= 1 or idx >= #kps then return end
		table.remove(kps, idx)
		selectedIndex:set(math.clamp(idx - 1, 1, #kps))
		commitKeypoints(kps)
	end

	local function insertKeypointAt(pos: Vector2): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		if #kps >= sequenceUtil.MAX_KEYPOINTS then return end

		local rawT, rawV = mouseToGraph(pos)
		local nextT = math.clamp(rawT, 0.001, 0.999)

		local insertIdx = #kps
		for i = 1, #kps - 1 do
			if nextT >= kps[i].Time and nextT <= kps[i + 1].Time then
				insertIdx = i + 1
				break
			end
		end

		local _, interpEnv = sequenceUtil.evalNumberSequence(seqSignal:peek(), nextT)
		table.insert(kps, insertIdx, NumberSequenceKeypoint.new(nextT, rawV, interpEnv))
		selectedIndex:set(insertIdx)
		commitKeypoints(kps)
	end

	local function createGridLine(horizontal: boolean, alpha: number): Frame
		return NEW("Frame") {
			Position = if horizontal
				then UDim2.fromScale(0, alpha)
				else UDim2.fromScale(alpha, 0),
			Size = if horizontal
				then UDim2.new(1, 0, 0, 1)
				else UDim2.new(0, 1, 1, 0),
			BackgroundColor3 = studioColors.Border,
			BackgroundTransparency = if alpha == 0.5 then 0.45 else 0.7,
		}
	end

	return NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		__CLEAN = { extraWidget.stopDrag },

		{
			extraWidget.createDragShield(),

			NEW("Frame") {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,

				{
					LIST {
						gap = UDim.new(0, 8),
						direction = Enum.FillDirection.Vertical,
						horizontalAlign = Enum.HorizontalAlignment.Left,
						verticalAlign = Enum.VerticalAlignment.Top,
					},

					-- Header
					NEW("TextLabel") {
						Size = UDim2.new(1, 0, 0, 18),
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Text = `{instance.Name} · {attrName}`,
						TextSize = 13,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextColor3 = studioColors.SubText,
						TextXAlignment = Enum.TextXAlignment.Left,
					},

					-- Graph Area (Y-Axis Labels + Plot Canvas)
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 165),
						LayoutOrder = 2,
						BackgroundTransparency = 1,

						{
							-- Y-Axis Labels
							NEW("Frame") {
								Size = UDim2.new(0, 28, 1, -18),
								BackgroundTransparency = 1,

								{
									NEW("TextLabel") {
										Size = UDim2.new(1, -4, 0, 14),
										Position = UDim2.fromScale(0, 0),
										BackgroundTransparency = 1,
										Text = function(): string
											return vectorInputUtil.formatNumber(bounds().Y)
										end,
										TextSize = 11,
										TextColor3 = studioColors.DimmedText,
										TextXAlignment = Enum.TextXAlignment.Right,
									},
									NEW("TextLabel") {
										AnchorPoint = Vector2.new(0, 0.5),
										Size = UDim2.new(1, -4, 0, 14),
										Position = UDim2.fromScale(0, 0.5),
										BackgroundTransparency = 1,
										Text = function(): string
											local b = bounds()
											return vectorInputUtil.formatNumber((b.X + b.Y) * 0.5)
										end,
										TextSize = 11,
										TextColor3 = studioColors.DimmedText,
										TextXAlignment = Enum.TextXAlignment.Right,
									},
									NEW("TextLabel") {
										AnchorPoint = Vector2.new(0, 1),
										Size = UDim2.new(1, -4, 0, 14),
										Position = UDim2.fromScale(0, 1),
										BackgroundTransparency = 1,
										Text = function(): string
											return vectorInputUtil.formatNumber(bounds().X)
										end,
										TextSize = 11,
										TextColor3 = studioColors.DimmedText,
										TextXAlignment = Enum.TextXAlignment.Right,
									},
								},
							},

							-- Plot Canvas
							NEW("Frame") {
								Position = UDim2.fromOffset(30, 0),
								Size = UDim2.new(1, -34, 1, -18),
								BackgroundColor3 = studioColors.InputFieldBackground,
								ClipsDescendants = true,

								__REF = function(ref: Frame): ()
									graphFrameRef = ref
									if ref.AbsoluteSize.X > 0 then
										canvasSize:set(ref.AbsoluteSize)
									end
								end,

								_AbsoluteSize = function(newSize: Vector2): ()
									if newSize.X > 0 and newSize.Y > 0 then
										canvasSize:set(newSize)
									end
								end,

								{
									NEW("UIStroke") {
										Color = studioColors.Border,
										Thickness = 1,
									},

									-- Click-to-insert background layer (sunk by higher-ZIndex handles)
									NEW("TextButton") {
										Size = UDim2.fromScale(1, 1),
										BackgroundTransparency = 1,
										Text = "",
										ZIndex = 1,
										__REF = function(ref: TextButton): ()
											bgButtonRef = ref
										end,

										InputBegan = function(input: InputObject): ()
											if
												input.UserInputType
												~= Enum.UserInputType.MouseButton1
											then
												return
											end
											if
												bgButtonRef
												and Flux.Interact.sunk(
													input.Position.X,
													input.Position.Y,
													bgButtonRef,
													input
												)
											then
												return
											end
											local pos = extraWidget.getMousePosition(input)
											insertKeypointAt(pos)
											extraWidget.beginDrag(input, moveSelectedPoint)
										end,

										InputEnded = function(input: InputObject): ()
											if
												input.UserInputType
												== Enum.UserInputType.MouseButton1
											then
												extraWidget.stopDrag()
											end
										end,

										MouseButton1Up = function(): ()
											extraWidget.stopDrag()
										end,
									},

									-- Grid Lines
									createGridLine(true, 0.25),
									createGridLine(true, 0.5),
									createGridLine(true, 0.75),
									createGridLine(false, 0.25),
									createGridLine(false, 0.5),
									createGridLine(false, 0.75),

									-- Segments (Main Curve + Upper/Lower Envelope Lines)
									FOR_INDEX(segmentsList, function(_: number, segNode)
										local function calcMain(): (UDim2, UDim2, number)
											local seg = segNode()
											local sz = canvasSize()
											local b = bounds()
											local x1 = seg.a.Time * sz.X
											local y1 = valueToNormY(seg.a.Value, b) * sz.Y
											local x2 = seg.b.Time * sz.X
											local y2 = valueToNormY(seg.b.Value, b) * sz.Y
											return makeLineProps(x1, y1, x2, y2)
										end

										local function calcEnv(sign: number): (UDim2, UDim2, number)
											local seg = segNode()
											local sz = canvasSize()
											local b = bounds()
											local x1 = seg.a.Time * sz.X
											local y1 = valueToNormY(
												seg.a.Value + sign * seg.a.Envelope,
												b
											) * sz.Y
											local x2 = seg.b.Time * sz.X
											local y2 = valueToNormY(
												seg.b.Value + sign * seg.b.Envelope,
												b
											) * sz.Y
											return makeLineProps(x1, y1, x2, y2)
										end

										local function hasEnv(): boolean
											local seg = segNode()
											return seg.a.Envelope > 0.0001
												or seg.b.Envelope > 0.0001
										end

										return NEW("Frame") {
											Size = UDim2.fromScale(1, 1),
											BackgroundTransparency = 1,

											{
												NEW("Frame") {
													AnchorPoint = Vector2.new(0.5, 0.5),
													BackgroundColor3 = ENVELOPE_COLOR,
													BackgroundTransparency = 0.45,
													Visible = hasEnv,
													ZIndex = 2,
													Position = function(): UDim2
														local p = calcEnv(1)
														return p
													end,
													Size = function(): UDim2
														local _, s = calcEnv(1)
														return s
													end,
													Rotation = function(): number
														local _, _, r = calcEnv(1)
														return r
													end,
												},

												NEW("Frame") {
													AnchorPoint = Vector2.new(0.5, 0.5),
													BackgroundColor3 = ENVELOPE_COLOR,
													BackgroundTransparency = 0.45,
													Visible = hasEnv,
													ZIndex = 2,
													Position = function(): UDim2
														local p = calcEnv(-1)
														return p
													end,
													Size = function(): UDim2
														local _, s = calcEnv(-1)
														return s
													end,
													Rotation = function(): number
														local _, _, r = calcEnv(-1)
														return r
													end,
												},

												NEW("Frame") {
													AnchorPoint = Vector2.new(0.5, 0.5),
													BackgroundColor3 = CURVE_COLOR,
													ZIndex = 3,
													Position = function(): UDim2
														local p = calcMain()
														return p
													end,
													Size = function(): UDim2
														local _, s = calcMain()
														return s
													end,
													Rotation = function(): number
														local _, _, r = calcMain()
														return r
													end,
												},
											},
										}
									end),

									-- Keypoint Handles & Vertical Envelope Whiskers
									FOR_INDEX(keypointsList, function(idx: number, kpNode)
										local function isSelected(): boolean
											return selectedIndex() == idx
										end

										return NEW("Frame") {
											Size = UDim2.fromScale(1, 1),
											BackgroundTransparency = 1,

											{
												-- Vertical Envelope Whisker Bar
												NEW("Frame") {
													AnchorPoint = Vector2.new(0.5, 0),
													BackgroundColor3 = ENVELOPE_COLOR,
													BackgroundTransparency = 0.3,
													ZIndex = 3,
													Visible = function(): boolean
														return kpNode().Envelope > 0.0001
													end,
													Position = function(): UDim2
														local kp = kpNode()
														local b = bounds()
														local topY = valueToNormY(
															kp.Value + kp.Envelope,
															b
														)
														return UDim2.fromScale(kp.Time, topY)
													end,
													Size = function(): UDim2
														local kp = kpNode()
														local b = bounds()
														local topY = valueToNormY(
															kp.Value + kp.Envelope,
															b
														)
														local botY = valueToNormY(
															kp.Value - kp.Envelope,
															b
														)
														return UDim2.new(
															0,
															2,
															math.max(botY - topY, 0),
															0
														)
													end,
												},

												-- Top Envelope Drag Handle
												NEW("TextButton") {
													AnchorPoint = Vector2.new(0.5, 0.5),
													Size = UDim2.fromOffset(8, 8),
													BackgroundColor3 = ENVELOPE_COLOR,
													Text = "",
													ZIndex = 5,
													Visible = function(): boolean
														return isSelected()
															and kpNode().Envelope > 0.0001
													end,
													Position = function(): UDim2
														local kp = kpNode()
														return UDim2.fromScale(
															kp.Time,
															valueToNormY(
																kp.Value + kp.Envelope,
																bounds()
															)
														)
													end,

													InputBegan = function(input: InputObject): ()
														if
															input.UserInputType
															== Enum.UserInputType.MouseButton1
														then
															selectedIndex:set(idx)
															extraWidget.beginDrag(
																input,
																moveSelectedEnvelope
															)
														end
													end,

													InputEnded = function(input: InputObject): ()
														if
															input.UserInputType
															== Enum.UserInputType.MouseButton1
														then
															extraWidget.stopDrag()
														end
													end,

													MouseButton1Up = function(): ()
														extraWidget.stopDrag()
													end,
												},

												-- Main Keypoint Diamond Handle
												NEW("TextButton") {
													AnchorPoint = Vector2.new(0.5, 0.5),
													Size = UDim2.fromOffset(10, 10),
													Rotation = 45,
													Text = "",
													ZIndex = 6,
													BackgroundColor3 = function(): Color3
														return if isSelected()
															then studioColors.MainButton
															else HANDLE_COLOR
													end,
													Position = function(): UDim2
														local kp = kpNode()
														return UDim2.fromScale(
															kp.Time,
															valueToNormY(kp.Value, bounds())
														)
													end,

													InputBegan = function(input: InputObject): ()
														if
															input.UserInputType
															== Enum.UserInputType.MouseButton1
														then
															selectedIndex:set(idx)
															extraWidget.beginDrag(
																input,
																moveSelectedPoint
															)
														end
													end,

													InputEnded = function(input: InputObject): ()
														if
															input.UserInputType
															== Enum.UserInputType.MouseButton1
														then
															extraWidget.stopDrag()
														end
													end,

													MouseButton1Up = function(): ()
														extraWidget.stopDrag()
													end,

													MouseButton2Click = function(): ()
														deleteKeypointAt(idx)
													end,

													{
														NEW("UIStroke") {
															Color = Color3.new(0, 0, 0),
															Thickness = 1,
														},
													},
												},
											},
										}
									end),
								},
							},

							-- X-Axis Labels (0, 0.5, 1)
							NEW("Frame") {
								Position = UDim2.new(0, 30, 1, -15),
								Size = UDim2.new(1, -34, 0, 15),
								BackgroundTransparency = 1,

								{
									NEW("TextLabel") {
										Size = UDim2.fromOffset(24, 15),
										Position = UDim2.fromScale(0, 0),
										BackgroundTransparency = 1,
										Text = "0",
										TextSize = 11,
										TextColor3 = studioColors.DimmedText,
										TextXAlignment = Enum.TextXAlignment.Left,
									},
									NEW("TextLabel") {
										AnchorPoint = Vector2.new(0.5, 0),
										Size = UDim2.fromOffset(30, 15),
										Position = UDim2.fromScale(0.5, 0),
										BackgroundTransparency = 1,
										Text = "0.5",
										TextSize = 11,
										TextColor3 = studioColors.DimmedText,
										TextXAlignment = Enum.TextXAlignment.Center,
									},
									NEW("TextLabel") {
										AnchorPoint = Vector2.new(1, 0),
										Size = UDim2.fromOffset(24, 15),
										Position = UDim2.fromScale(1, 0),
										BackgroundTransparency = 1,
										Text = "1",
										TextSize = 11,
										TextColor3 = studioColors.DimmedText,
										TextXAlignment = Enum.TextXAlignment.Right,
									},
								},
							},
						},
					},

					-- Selected Keypoint Numeric Controls (Time, Value, Envelope)
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 22),
						LayoutOrder = 3,
						BackgroundTransparency = 1,

						{
							LIST {
								gap = UDim.new(0.025, 0),
								direction = Enum.FillDirection.Horizontal,
								horizontalAlign = Enum.HorizontalAlignment.Left,
								verticalAlign = Enum.VerticalAlignment.Center,
							},

							NEW("Frame") {
								Size = UDim2.new(0.31, 0, 1, 0),
								BackgroundTransparency = 1,
								LayoutOrder = 1,
								{
									NEW("TextLabel") {
										Size = UDim2.fromOffset(28, 22),
										BackgroundTransparency = 1,
										Text = "Time",
										TextSize = 12,
										TextColor3 = studioColors.SubText,
										TextXAlignment = Enum.TextXAlignment.Left,
									},
									vectorInputUtil.createSyncedTextBox {
										valueNode = selectedKeypoint,
										position = UDim2.fromOffset(30, 0),
										size = UDim2.new(1, -30, 1, 0),
										textSize = 12,
										format = function(kp: NumberSequenceKeypoint): string
											return vectorInputUtil.formatNumber(kp.Time)
										end,
										onCommit = function(rawText: string): ()
											local kps = table.clone(seqSignal:peek().Keypoints)
											local idx = selectedIndex:peek()
											local cur = kps[idx]
											if not cur or idx <= 1 or idx >= #kps then return end

											local parsed = math.clamp(
												vectorInputUtil.parseNumber(rawText, cur.Time),
												0.001,
												0.999
											)
											local edited = NumberSequenceKeypoint.new(
												parsed,
												cur.Value,
												cur.Envelope
											)
											kps[idx] = edited
											table.sort(
												kps,
												function(
													a: NumberSequenceKeypoint,
													b: NumberSequenceKeypoint
												): boolean
													return a.Time < b.Time
												end
											)
											selectedIndex:set(table.find(kps, edited) or idx)
											commitKeypoints(kps)
										end,
									},
								},
							},

							NEW("Frame") {
								Size = UDim2.new(0.32, 0, 1, 0),
								BackgroundTransparency = 1,
								LayoutOrder = 2,
								{
									NEW("TextLabel") {
										Size = UDim2.fromOffset(32, 22),
										BackgroundTransparency = 1,
										Text = "Value",
										TextSize = 12,
										TextColor3 = studioColors.SubText,
										TextXAlignment = Enum.TextXAlignment.Left,
									},
									vectorInputUtil.createSyncedTextBox {
										valueNode = selectedKeypoint,
										position = UDim2.fromOffset(34, 0),
										size = UDim2.new(1, -34, 1, 0),
										textSize = 12,
										format = function(kp: NumberSequenceKeypoint): string
											return vectorInputUtil.formatNumber(kp.Value)
										end,
										onCommit = function(rawText: string): ()
											local kps = table.clone(seqSignal:peek().Keypoints)
											local idx = selectedIndex:peek()
											local cur = kps[idx]
											if not cur then return end

											local nextVal =
												vectorInputUtil.parseNumber(rawText, cur.Value)
											kps[idx] = NumberSequenceKeypoint.new(
												cur.Time,
												nextVal,
												cur.Envelope
											)
											commitKeypoints(kps)
										end,
									},
								},
							},

							NEW("Frame") {
								Size = UDim2.new(0.32, 0, 1, 0),
								BackgroundTransparency = 1,
								LayoutOrder = 3,
								{
									NEW("TextLabel") {
										Size = UDim2.fromOffset(24, 22),
										BackgroundTransparency = 1,
										Text = "Env",
										TextSize = 12,
										TextColor3 = studioColors.SubText,
										TextXAlignment = Enum.TextXAlignment.Left,
									},
									vectorInputUtil.createSyncedTextBox {
										valueNode = selectedKeypoint,
										position = UDim2.fromOffset(26, 0),
										size = UDim2.new(1, -26, 1, 0),
										textSize = 12,
										format = function(kp: NumberSequenceKeypoint): string
											return vectorInputUtil.formatNumber(kp.Envelope)
										end,
										onCommit = function(rawText: string): ()
											local kps = table.clone(seqSignal:peek().Keypoints)
											local idx = selectedIndex:peek()
											local cur = kps[idx]
											if not cur then return end

											local nextEnv = math.max(
												0,
												vectorInputUtil.parseNumber(rawText, cur.Envelope)
											)
											kps[idx] = NumberSequenceKeypoint.new(
												cur.Time,
												cur.Value,
												nextEnv
											)
											commitKeypoints(kps)
										end,
									},
								},
							},
						},
					},

					-- Action Buttons Row (Delete Selected, Reset)
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 24),
						LayoutOrder = 4,
						BackgroundTransparency = 1,

						{
							LIST {
								gap = UDim.new(0, 8),
								direction = Enum.FillDirection.Horizontal,
								horizontalAlign = Enum.HorizontalAlignment.Right,
								verticalAlign = Enum.VerticalAlignment.Center,
							},

							NEW("TextButton") {
								Size = UDim2.fromOffset(64, 22),
								LayoutOrder = 1,
								BackgroundColor3 = studioColors.Button,
								BackgroundTransparency = function(): number
									local idx = selectedIndex()
									local count = #keypointsList()
									return if idx > 1 and idx < count then 0.1 else 0.6
								end,
								Text = "Delete",
								TextSize = 12,
								TextColor3 = function(): Color3
									local idx = selectedIndex()
									local count = #keypointsList()
									return if idx > 1 and idx < count
										then studioColors.MainText
										else studioColors.DimmedText
								end,
								Activated = function(): ()
									deleteKeypointAt(selectedIndex:peek())
								end,
								{
									NEW("UICorner") { CornerRadius = UDim.new(0, 4) },
									NEW("UIStroke") { Color = studioColors.Border, Thickness = 1 },
								},
							},

							NEW("TextButton") {
								Size = UDim2.fromOffset(64, 22),
								LayoutOrder = 2,
								BackgroundColor3 = studioColors.Button,
								BackgroundTransparency = 0.1,
								Text = "Reset",
								TextSize = 12,
								TextColor3 = studioColors.MainText,
								Activated = function(): ()
									selectedIndex:set(1)
									commitKeypoints {
										NumberSequenceKeypoint.new(0, 0, 0),
										NumberSequenceKeypoint.new(1, 1, 0),
									}
								end,
								{
									NEW("UICorner") { CornerRadius = UDim.new(0, 4) },
									NEW("UIStroke") { Color = studioColors.Border, Thickness = 1 },
								},
							},
						},
					},
				},
			},
		},
	}
end
