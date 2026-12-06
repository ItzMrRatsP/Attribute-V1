local GuiService = game:GetService("GuiService")
local Flux = require(script.Parent.Parent.Packages.Flux)
local clicked = require(script.Parent.Parent.Modules.clicked)
local copied = require(script.Parent.Parent.Modules.copied)
local searchValue = require(script.Parent.Parent.Modules.searchValue)
local selected = require(script.Parent.Parent.Modules.selected)
local showOpts = require(script.Parent.Parent.Modules.showOpts)
local studioColors = require(script.Parent.Parent.Modules.studioColors)
local targetInstance = require(script.Parent.Parent.Modules.targetInstance)
local totalOverZero = require(script.Parent.Parent.Helpers.totalOverZero)

const NEW = Flux.new
const SPRING = Flux.spring

const FREQ, DAMP = 6, 1
const X_SIZE = 130
const PADDING = 1.25
const BUTTON_Y_SIZE = 25
const Z_INDEX = 40
const BUTTON_TRANS = 0.75
const SHORT_REMOVE_YIELD = 0.1
const VISIBILITY = SPRING(
	Flux(function(): number
		return if showOpts() then 0 else 1
	end),
	FREQ,
	DAMP
)

const function CREATE_ACTION(text: string, action: () -> ()): ()
	local hover = Flux(false)

	return NEW("TextButton") {
		BackgroundColor3 = studioColors.Button,
		BackgroundTransparency = SPRING(
			Flux(function(): number
				return if showOpts() then BUTTON_TRANS else 1
			end),
			FREQ,
			DAMP
		), -- TODO: Set to 0
		Size = UDim2.new(1, 0, 0, BUTTON_Y_SIZE),
		ZIndex = Z_INDEX + 1,
		MouseEnter = function()
			hover:set(true)
		end,
		MouseLeave = function()
			hover:set(false)
		end,
		Activated = action,

		{
			NEW("Frame") {
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = SPRING(
					Flux(function(): number
						return if hover() then 0.75 else 1
					end),
					FREQ,
					DAMP
				),
				ZIndex = Z_INDEX + 1,
			},
			NEW("TextLabel") {
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Text = text,
				TextColor3 = studioColors.MainText,
				TextScaled = true,
				TextTransparency = SPRING(
					Flux(function(): number
						return if showOpts() then 0 else 1
					end),
					FREQ,
					DAMP
				),
				Size = UDim2.fromScale(1, 0.75),
				ZIndex = Z_INDEX + 1,
			},
		},
	}
end

return function(): Frame
	return NEW("Frame") {
		BackgroundColor3 = studioColors.BackgroundColor,
		BorderColor3 = studioColors.Border,
		BorderSizePixel = 1.25,
		Visible = Flux(function(): boolean
			return VISIBILITY() < 0.99
		end),
		BackgroundTransparency = VISIBILITY,

		Position = Flux(function(): UDim2
			local node = clicked()
			local inset = GuiService:GetGuiInset()
			return UDim2.fromOffset(node.X, node.Y - (inset.Y * 2))
		end),

		Size = UDim2.fromOffset(X_SIZE, (BUTTON_Y_SIZE + PADDING / 2) * 3),
		ZIndex = Z_INDEX,

		{
			Flux.list {
				verticalAlign = Enum.VerticalAlignment.Top,
				horizontalAlign = Enum.HorizontalAlignment.Center,
				gap = UDim.new(0, PADDING),
			},

			-- TODO: Copy
			-- ATTACH FUNCTION
			-- CREATE_ACTION(text, action)

			CREATE_ACTION("Copy", function(): ()
				local attributeNode = searchValue:get()

				local target = targetInstance:get()
				if target then
					local attributeValue = target:GetAttribute(attributeNode)
					showOpts:set(false)
					copied:set(attributeValue, true)
				end
			end),

			-- TODO: Paste
			-- ATTACH FUNCTION
			CREATE_ACTION("Paste", function()
				local selection = selected:get()
				local attributeNode = searchValue:get()

				local copiedNode = copied:get()
				if copiedNode == "" or copiedNode == nil then return end

				if not totalOverZero(selection) then
					-- TODO FIRST
					for v in selection do
						-- Compare types
						if typeof(v:GetAttribute(attributeNode)) ~= typeof(copiedNode) then
							v:SetAttribute(attributeNode, nil)
							task.delay(SHORT_REMOVE_YIELD, function(): ()
								v:SetAttribute(attributeNode, copiedNode)
							end)
						else
							v:SetAttribute(attributeNode, copiedNode)
						end
					end
				else
					-- ELSE
					local target = targetInstance:get() :: Instance
					if target then
						local prev = target:GetAttribute(attributeNode)
						if typeof(prev) ~= typeof(copiedNode) then
							target:SetAttribute(attributeNode, nil)
							task.delay(SHORT_REMOVE_YIELD, function()
								target:SetAttribute(attributeNode, copiedNode)
							end)
						else
							target:SetAttribute(attributeNode, copiedNode)
						end
					end
				end

				targetInstance:set(nil)
				showOpts:set(false)
			end),

			-- TODO: Remove
			CREATE_ACTION("Remove", function()
				-- Remove the attribute
				-- Check if there are multiple selected instances first
				local selection = selected:get()
				local attributeNode = searchValue:get()

				if not totalOverZero(selection) then
					for v in selection do
						selection[v] = nil
						v:SetAttribute(attributeNode, nil) -- Remove it
					end

					selected:set(selection, true)
				else
					local target = targetInstance:get()
					if target then
						target:SetAttribute(attributeNode, nil) -- Remove it
					end
				end

				showOpts:set(false)
				targetInstance:set(nil)
			end),
		},
	}
end
