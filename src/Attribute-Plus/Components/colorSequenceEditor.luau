local Flux = require(script.Parent.Parent.Packages.Flux)
local extraWidget = require(script.Parent.Parent.Modules.extraWidget)
local sequenceUtil = require(script.Parent.Parent.Modules.Util.sequenceUtil)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local vectorInputUtil = require(script.Parent.Parent.Modules.Util.vectorInputUtil)

const NEW = Flux.new
const LIST = Flux.list
const FOR_INDEX = Flux.forIndex
const GRADIENT = Flux.gradient

const HUE_SEQUENCE = ColorSequence.new {
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
	ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
	ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
	ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
	ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
	ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
}

const function coerceColorSequence(val: unknown): ColorSequence
	return if typeof(val) == "ColorSequence"
		then val
		else ColorSequence.new(Color3.new(0, 0, 0), Color3.new(1, 1, 1))
end

const function colorsClose(a: Color3, b: Color3): boolean
	return math.abs(a.R - b.R) < 0.002
		and math.abs(a.G - b.G) < 0.002
		and math.abs(a.B - b.B) < 0.002
end

return function(instance: Instance, attrName: string): Frame
	const attrNode = Flux(instance, `${attrName}`)
	local seqSignal = Flux(coerceColorSequence(attrNode:peek()))
	local selectedIndex = Flux(1)

	local initialKpColor = seqSignal:peek().Keypoints[1].Value
	local initH, initS, initV = initialKpColor:ToHSV()
	local hue = Flux(initH)
	local sat = Flux(initS)
	local val = Flux(initV)

	local barFrameRef: Frame? = nil
	local trackBgRef: TextButton? = nil
	local svFrameRef: Frame? = nil
	local hueFrameRef: Frame? = nil

	local keypointsList = Flux(function(): { ColorSequenceKeypoint }
		return seqSignal().Keypoints
	end)

	local selectedKeypoint = Flux(function(): ColorSequenceKeypoint
		local kps = seqSignal().Keypoints
		local idx = math.clamp(selectedIndex(), 1, #kps)
		return kps[idx] or ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1))
	end)

	local selectedColor = Flux(function(): Color3
		return selectedKeypoint().Value
	end)

	local function syncHSVFromSelected(): ()
		local kp = selectedKeypoint:peek()
		local localCol = Color3.fromHSV(hue:peek(), sat:peek(), val:peek())
		if colorsClose(kp.Value, localCol) then return end
		local nh, ns, nv = kp.Value:ToHSV()
		if ns > 0.0001 and nv > 0.0001 then
			hue:set(nh)
		end
		sat:set(ns)
		val:set(nv)
	end

	Flux.effect(Flux.on(attrNode, function(external: unknown): ()
		if typeof(external) == "ColorSequence" then
			seqSignal:set(external)
			local kps = external.Keypoints
			if selectedIndex:peek() > #kps then
				selectedIndex:set(#kps)
			end
			syncHSVFromSelected()
		end
	end))

	Flux.effect(Flux.on(selectedIndex, function(): ()
		syncHSVFromSelected()
	end))

	local function commitKeypoints(nextKps: { ColorSequenceKeypoint }): ()
		local ok, built = pcall(ColorSequence.new, nextKps)
		if ok and typeof(built) == "ColorSequence" then
			seqSignal:set(built)
			instance:SetAttribute(attrName, built)
		end
	end

	local function setSelectedKeypointColor(nextColor: Color3): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		local idx = selectedIndex:peek()
		local cur = kps[idx]
		if not cur then return end
		kps[idx] = ColorSequenceKeypoint.new(cur.Time, nextColor)
		commitKeypoints(kps)
	end

	local function applyColorToSelected(nextColor: Color3): ()
		local nh, ns, nv = nextColor:ToHSV()
		if ns > 0.0001 and nv > 0.0001 then
			hue:set(nh)
		end
		if nv > 0.0001 then
			sat:set(ns)
		end
		val:set(nv)
		setSelectedKeypointColor(Color3.fromHSV(hue:peek(), sat:peek(), val:peek()))
	end

	local function mouseToTime(pos: Vector2): number
		if not barFrameRef then return 0 end
		local absPos = barFrameRef.AbsolutePosition
		local absSize = barFrameRef.AbsoluteSize
		return math.clamp((pos.X - absPos.X) / math.max(absSize.X, 1), 0, 1)
	end

	local function updateDraggedKeypoint(pos: Vector2): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		local idx = selectedIndex:peek()
		local cur = kps[idx]
		if not cur or idx <= 1 or idx >= #kps then return end

		local rawT = mouseToTime(pos)
		local minT = kps[idx - 1].Time + 0.001
		local maxT = kps[idx + 1].Time - 0.001
		if minT <= maxT then
			kps[idx] = ColorSequenceKeypoint.new(math.clamp(rawT, minT, maxT), cur.Value)
			commitKeypoints(kps)
		end
	end

	local function insertKeypointAt(pos: Vector2): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		if #kps >= sequenceUtil.MAX_KEYPOINTS then return end

		local nextT = math.clamp(mouseToTime(pos), 0.001, 0.999)
		local sampledColor = sequenceUtil.evalColorSequence(seqSignal:peek(), nextT)

		local insertIdx = #kps
		for i = 1, #kps - 1 do
			if nextT >= kps[i].Time and nextT <= kps[i + 1].Time then
				insertIdx = i + 1
				break
			end
		end

		table.insert(kps, insertIdx, ColorSequenceKeypoint.new(nextT, sampledColor))
		commitKeypoints(kps)
		selectedIndex:set(insertIdx)
		syncHSVFromSelected()
	end

	local function deleteKeypointAt(idx: number): ()
		local kps = table.clone(seqSignal:peek().Keypoints)
		if idx <= 1 or idx >= #kps then return end
		table.remove(kps, idx)
		commitKeypoints(kps)
		selectedIndex:set(math.clamp(idx - 1, 1, #kps))
		syncHSVFromSelected()
	end

	local function updateSVAt(pos: Vector2): ()
		if not svFrameRef then return end
		local absPos = svFrameRef.AbsolutePosition
		local absSize = svFrameRef.AbsoluteSize
		local nextS = math.clamp((pos.X - absPos.X) / math.max(absSize.X, 1), 0, 1)
		local nextV = 1 - math.clamp((pos.Y - absPos.Y) / math.max(absSize.Y, 1), 0, 1)
		sat:set(nextS)
		val:set(nextV)
		setSelectedKeypointColor(Color3.fromHSV(hue:peek(), nextS, nextV))
	end

	local function updateHueAt(pos: Vector2): ()
		if not hueFrameRef then return end
		local absPos = hueFrameRef.AbsolutePosition
		local absSize = hueFrameRef.AbsoluteSize
		local nextH = math.clamp((pos.X - absPos.X) / math.max(absSize.X, 1), 0, 1)
		hue:set(nextH)
		setSelectedKeypointColor(Color3.fromHSV(nextH, sat:peek(), val:peek()))
	end

	local function createChannelBox(
		label: string,
		order: number,
		getChannel: (c: Color3) -> number,
		setChannel: (c: Color3, n: number) -> Color3
	): Frame
		return NEW("Frame") {
			Size = UDim2.new(0.31, 0, 1, 0),
			BackgroundTransparency = 1,
			LayoutOrder = order,

			{
				NEW("TextLabel") {
					Size = UDim2.fromOffset(14, 22),
					BackgroundTransparency = 1,
					Text = label,
					TextSize = 12,
					TextColor3 = studioColors.SubText,
					TextXAlignment = Enum.TextXAlignment.Left,
				},
				vectorInputUtil.createSyncedTextBox {
					valueNode = selectedColor,
					position = UDim2.fromOffset(16, 0),
					size = UDim2.new(1, -16, 1, 0),
					textSize = 12,
					format = function(c: Color3): string
						return tostring(math.round(getChannel(c) * 255))
					end,
					onCommit = function(rawText: string): ()
						local cur = selectedColor:peek()
						local prev255 = math.round(getChannel(cur) * 255)
						local parsed = math.clamp(
							math.round(vectorInputUtil.parseNumber(rawText, prev255)),
							0,
							255
						)
						applyColorToSelected(setChannel(cur, parsed))
					end,
				},
			},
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
						gap = UDim.new(0, 6),
						direction = Enum.FillDirection.Vertical,
						horizontalAlign = Enum.HorizontalAlignment.Left,
						verticalAlign = Enum.VerticalAlignment.Top,
					},

					-- Header
					NEW("TextLabel") {
						Size = UDim2.new(1, 0, 0, 16),
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						Text = `{instance.Name} · {attrName}`,
						TextSize = 13,
						TextTruncate = Enum.TextTruncate.AtEnd,
						TextColor3 = studioColors.SubText,
						TextXAlignment = Enum.TextXAlignment.Left,
					},

					-- Gradient Bar + Keypoint Pointers Track
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 48),
						LayoutOrder = 2,
						BackgroundTransparency = 1,

						{
							Flux.padding { left = 6, right = 6 },

							-- Gradient Strip
							NEW("Frame") {
								Size = UDim2.new(1, 0, 0, 26),
								BackgroundColor3 = Color3.new(1, 1, 1),
								__REF = function(ref: Frame): ()
									barFrameRef = ref
								end,

								{
									NEW("UIStroke") {
										Color = studioColors.Border,
										Thickness = 1,
									},
									GRADIENT {
										color = seqSignal,
									},
									NEW("TextButton") {
										Size = UDim2.fromScale(1, 1),
										BackgroundTransparency = 1,
										Text = "",
										ZIndex = 2,

										InputBegan = function(input: InputObject): ()
											if
												input.UserInputType
												== Enum.UserInputType.MouseButton1
											then
												insertKeypointAt(
													extraWidget.getMousePosition(input)
												)
												extraWidget.beginDrag(
													input,
													updateDraggedKeypoint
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
								},
							},

							-- Keypoint Marker Track Under Gradient
							NEW("Frame") {
								Position = UDim2.fromOffset(0, 28),
								Size = UDim2.new(1, 0, 0, 20),
								BackgroundTransparency = 1,

								{
									NEW("TextButton") {
										Size = UDim2.fromScale(1, 1),
										BackgroundTransparency = 1,
										Text = "",
										ZIndex = 1,
										__REF = function(ref: TextButton): ()
											trackBgRef = ref
										end,

										InputBegan = function(input: InputObject): ()
											if
												input.UserInputType
												~= Enum.UserInputType.MouseButton1
											then
												return
											end
											if
												trackBgRef
												and Flux.Interact.sunk(
													input.Position.X,
													input.Position.Y,
													trackBgRef,
													input
												)
											then
												return
											end
											insertKeypointAt(extraWidget.getMousePosition(input))
											extraWidget.beginDrag(input, updateDraggedKeypoint)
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

									FOR_INDEX(keypointsList, function(idx: number, kpNode)
										local function isSelected(): boolean
											return selectedIndex() == idx
										end

										return NEW("TextButton") {
											AnchorPoint = Vector2.new(0.5, 0),
											Size = UDim2.fromOffset(14, 18),
											BackgroundTransparency = 1,
											Text = "",
											ZIndex = function(): number
												return if isSelected() then 6 else 4
											end,
											Position = function(): UDim2
												return UDim2.fromScale(kpNode().Time, 0)
											end,

											InputBegan = function(input: InputObject): ()
												if
													input.UserInputType
													== Enum.UserInputType.MouseButton1
												then
													selectedIndex:set(idx)
													extraWidget.beginDrag(
														input,
														updateDraggedKeypoint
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
												NEW("Frame") {
													AnchorPoint = Vector2.new(0.5, 0.5),
													Position = UDim2.new(0.5, 0, 0, 4),
													Size = UDim2.fromOffset(6, 6),
													Rotation = 45,
													ZIndex = 4,
													BackgroundColor3 = function(): Color3
														return if isSelected()
															then studioColors.MainButton
															else studioColors.MainText
													end,
												},

												NEW("Frame") {
													AnchorPoint = Vector2.new(0.5, 0),
													Position = UDim2.new(0.5, 0, 0, 5),
													Size = UDim2.fromOffset(12, 12),
													ZIndex = 5,
													BackgroundColor3 = function(): Color3
														return kpNode().Value
													end,

													{
														NEW("UIStroke") {
															Color = function(): Color3
																return if isSelected()
																	then studioColors.MainButton
																	else studioColors.Border
															end,
															Thickness = function(): number
																return if isSelected()
																	then 2
																	else 1
															end,
														},
													},
												},
											},
										}
									end),
								},
							},
						},
					},

					-- Selected Stop Controls: Time + Delete + Reset
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 22),
						LayoutOrder = 3,
						BackgroundTransparency = 1,

						{
							NEW("TextLabel") {
								Size = UDim2.fromOffset(30, 22),
								BackgroundTransparency = 1,
								Text = "Time",
								TextSize = 12,
								TextColor3 = studioColors.SubText,
								TextXAlignment = Enum.TextXAlignment.Left,
							},

							vectorInputUtil.createSyncedTextBox {
								valueNode = selectedKeypoint,
								position = UDim2.fromOffset(34, 0),
								size = UDim2.fromOffset(64, 22),
								textSize = 12,
								format = function(kp: ColorSequenceKeypoint): string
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
									local edited = ColorSequenceKeypoint.new(parsed, cur.Value)
									kps[idx] = edited
									table.sort(
										kps,
										function(
											a: ColorSequenceKeypoint,
											b: ColorSequenceKeypoint
										): boolean
											return a.Time < b.Time
										end
									)
									selectedIndex:set(table.find(kps, edited) or idx)
									commitKeypoints(kps)
								end,
							},

							NEW("TextButton") {
								AnchorPoint = Vector2.new(1, 0),
								Position = UDim2.new(1, -64, 0, 0),
								Size = UDim2.fromOffset(58, 22),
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
								AnchorPoint = Vector2.new(1, 0),
								Position = UDim2.new(1, 0, 0, 0),
								Size = UDim2.fromOffset(58, 22),
								BackgroundColor3 = studioColors.Button,
								BackgroundTransparency = 0.1,
								Text = "Reset",
								TextSize = 12,
								TextColor3 = studioColors.MainText,
								Activated = function(): ()
									selectedIndex:set(1)
									commitKeypoints {
										ColorSequenceKeypoint.new(0, Color3.new(0, 0, 0)),
										ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
									}
									syncHSVFromSelected()
								end,
								{
									NEW("UICorner") { CornerRadius = UDim.new(0, 4) },
									NEW("UIStroke") { Color = studioColors.Border, Thickness = 1 },
								},
							},
						},
					},

					-- Embedded HSV Color Picker for Selected Keypoint
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 110),
						LayoutOrder = 4,
						Active = true,
						BackgroundColor3 = function(): Color3
							return Color3.fromHSV(hue(), 1, 1)
						end,
						__REF = function(ref: Frame): ()
							svFrameRef = ref
						end,

						InputBegan = function(input: InputObject): ()
							if input.UserInputType == Enum.UserInputType.MouseButton1 then
								extraWidget.beginDrag(input, updateSVAt)
							end
						end,

						InputEnded = function(input: InputObject): ()
							if input.UserInputType == Enum.UserInputType.MouseButton1 then
								extraWidget.stopDrag()
							end
						end,

						{
							NEW("UIStroke") {
								Color = studioColors.Border,
								Thickness = 1,
							},

							NEW("Frame") {
								Size = UDim2.fromScale(1, 1),
								BackgroundColor3 = Color3.new(1, 1, 1),
								{
									GRADIENT {
										transparency = NumberSequence.new(0, 1),
										rotation = 0,
									},
								},
							},

							NEW("Frame") {
								Size = UDim2.fromScale(1, 1),
								BackgroundColor3 = Color3.new(0, 0, 0),
								ZIndex = 2,
								{
									GRADIENT {
										transparency = NumberSequence.new(1, 0),
										rotation = 90,
									},
								},
							},

							NEW("Frame") {
								Size = UDim2.fromOffset(10, 10),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = function(): UDim2
									return UDim2.fromScale(sat(), 1 - val())
								end,
								BackgroundTransparency = 1,
								ZIndex = 4,

								{
									NEW("UICorner") { CornerRadius = UDim.new(1, 0) },
									NEW("UIStroke") { Color = Color3.new(1, 1, 1), Thickness = 2 },
									NEW("Frame") {
										Size = UDim2.fromScale(1, 1),
										BackgroundTransparency = 1,
										{
											NEW("UICorner") { CornerRadius = UDim.new(1, 0) },
											NEW("UIStroke") {
												Color = Color3.new(0, 0, 0),
												Thickness = 1,
											},
										},
									},
								},
							},
						},
					},

					-- Hue Bar
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 14),
						LayoutOrder = 5,
						Active = true,
						BackgroundColor3 = Color3.new(1, 1, 1),
						__REF = function(ref: Frame): ()
							hueFrameRef = ref
						end,

						InputBegan = function(input: InputObject): ()
							if input.UserInputType == Enum.UserInputType.MouseButton1 then
								extraWidget.beginDrag(input, updateHueAt)
							end
						end,

						InputEnded = function(input: InputObject): ()
							if input.UserInputType == Enum.UserInputType.MouseButton1 then
								extraWidget.stopDrag()
							end
						end,

						{
							NEW("UIStroke") { Color = studioColors.Border, Thickness = 1 },
							GRADIENT { color = HUE_SEQUENCE },
							NEW("Frame") {
								Size = UDim2.new(0, 4, 1, 4),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = function(): UDim2
									return UDim2.fromScale(hue(), 0.5)
								end,
								BackgroundColor3 = Color3.new(1, 1, 1),
								ZIndex = 4,
								{
									NEW("UIStroke") { Color = Color3.new(0, 0, 0), Thickness = 1 },
								},
							},
						},
					},

					-- Swatch + Hex Input
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 22),
						LayoutOrder = 6,
						BackgroundTransparency = 1,

						{
							NEW("Frame") {
								Size = UDim2.fromOffset(32, 22),
								BackgroundColor3 = selectedColor,
								{
									NEW("UICorner") { CornerRadius = UDim.new(0, 4) },
									NEW("UIStroke") { Color = studioColors.Border, Thickness = 1 },
								},
							},
							NEW("TextLabel") {
								Position = UDim2.fromOffset(38, 0),
								Size = UDim2.fromOffset(26, 22),
								BackgroundTransparency = 1,
								Text = "Hex",
								TextSize = 12,
								TextColor3 = studioColors.SubText,
								TextXAlignment = Enum.TextXAlignment.Left,
							},
							vectorInputUtil.createSyncedTextBox {
								valueNode = selectedColor,
								position = UDim2.fromOffset(66, 0),
								size = UDim2.new(1, -66, 1, 0),
								textSize = 12,
								format = function(c: Color3): string
									return `#{string.upper(c:ToHex())}`
								end,
								onCommit = function(rawText: string): ()
									local cleaned = string.gsub(rawText, "%s+", "")
									local ok, parsed = pcall(Color3.fromHex, cleaned)
									if ok and typeof(parsed) == "Color3" then
										applyColorToSelected(parsed)
									end
								end,
							},
						},
					},

					-- R / G / B Inputs
					NEW("Frame") {
						Size = UDim2.new(1, 0, 0, 22),
						LayoutOrder = 7,
						BackgroundTransparency = 1,

						{
							LIST {
								gap = UDim.new(0.035, 0),
								direction = Enum.FillDirection.Horizontal,
								horizontalAlign = Enum.HorizontalAlignment.Left,
								verticalAlign = Enum.VerticalAlignment.Center,
							},
							createChannelBox("R", 1, function(c: Color3): number
								return c.R
							end, function(c: Color3, r: number): Color3
								return Color3.fromRGB(
									r,
									math.round(c.G * 255),
									math.round(c.B * 255)
								)
							end),
							createChannelBox("G", 2, function(c: Color3): number
								return c.G
							end, function(c: Color3, g: number): Color3
								return Color3.fromRGB(
									math.round(c.R * 255),
									g,
									math.round(c.B * 255)
								)
							end),
							createChannelBox("B", 3, function(c: Color3): number
								return c.B
							end, function(c: Color3, b: number): Color3
								return Color3.fromRGB(
									math.round(c.R * 255),
									math.round(c.G * 255),
									b
								)
							end),
						},
					},
				},
			},
		},
	}
end
