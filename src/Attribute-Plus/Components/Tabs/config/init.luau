local Flux = require(script.Parent.Parent.Parent.Packages.Flux)
local settings = require(script.Parent.Parent.Parent.Modules.settings)
local settingsDirectory = require(script.settingsDirectory)
local settingsDisplayString = require(script.Parent.Parent.Parent.Modules.settingsDisplayString)
local studioColors = require(script.Parent.Parent.Parent.Modules.studioColors)
local version = require(script.Parent.Parent.Parent.Modules.version)

const NEW = Flux.new
const SPRING = Flux.spring
const EDIT = Flux.edit

local TEXT_X_SIZE = 0.75

return function(): TextButton
	-- TODO: Create the settings tab for the plugin settings
	local root = NEW("Frame") {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Name = "Root",

		NEW("Frame") {
			LayoutOrder = -1,
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			Name = "__PADDING__",
			NEW("TextLabel") {
				Text = "Settings",
				TextScaled = true,
				TextColor3 = studioColors.MainText,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = -1,

				{
					NEW("UITextSizeConstraint") {
						MaxTextSize = 35,
					},
				},
			},
		},

		{
			NEW("UIListLayout") {
				FillDirection = Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = UDim.new(0.01, 0),
			},
		},
	}

	for key, value in settings() do
		local valueType = typeof(value)
		local createTypeOption = settingsDirectory[valueType] :: ((value: any) -> Frame)?
		if createTypeOption then
			local isMouseHovered = Flux(false)
			NEW("Frame") {
				Size = UDim2.fromScale(0.975, 0.045),
				BackgroundColor3 = studioColors.BackgroundColor,
				BackgroundTransparency = 0.65,

				{
					NEW("TextButton") {
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = SPRING(
							Flux(function(): number
								return if isMouseHovered() then 0.75 else 1
							end),
							4.5,
							0.85
						),

						MouseEnter = function()
							isMouseHovered:set(true)
						end,

						MouseLeave = function()
							isMouseHovered:set(false)
						end,

						{
							NEW("UIPadding") {
								PaddingLeft = UDim.new(0, 15),
							},
							NEW("UIListLayout") {
								FillDirection = Enum.FillDirection.Horizontal,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								VerticalAlignment = Enum.VerticalAlignment.Center,
								SortOrder = Enum.SortOrder.LayoutOrder,
							},

							NEW("TextLabel") {
								Text = settingsDisplayString[key],
								TextScaled = true,
								-- Position = UDim2.fromScale(X_PADDING, 0),
								TextColor3 = studioColors.MainText,
								Size = UDim2.fromScale(TEXT_X_SIZE, 1),
								BackgroundTransparency = 1,
								TextXAlignment = Enum.TextXAlignment.Left,
								LayoutOrder = -1,

								{
									NEW("UITextSizeConstraint") {
										MaxTextSize = 20,
									},
								},
							},

							NEW("UICorner") {
								CornerRadius = UDim.new(0.05, 0),
							},

							createTypeOption(key),
						},
					},
				},

				Parent = root,
			}
		end
	end

	return EDIT(root) {
		-- PADDING
		NEW("Frame") {
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			Name = "__PADDING__",
			NEW("TextLabel") {
				Text = "About Plugin",
				TextScaled = true,
				TextColor3 = studioColors.MainText,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Center,
				LayoutOrder = -1,

				{
					NEW("UITextSizeConstraint") {
						MaxTextSize = 35,
					},
				},
			},
		},
		NEW("Frame") {
			Size = UDim2.fromScale(0.975, 0.03),
			BackgroundColor3 = studioColors.BackgroundColor,
			BackgroundTransparency = 0.65,

			{
				NEW("UIPadding") {
					PaddingLeft = UDim.new(0, 15),
				},
				NEW("UIListLayout") {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
				},

				NEW("TextLabel") {
					Text = "Version",
					TextScaled = true,
					TextColor3 = studioColors.MainText,
					Size = UDim2.fromScale(TEXT_X_SIZE, 1),
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = -1,

					{
						NEW("UITextSizeConstraint") {
							MaxTextSize = 20,
						},
					},
				},

				NEW("TextLabel") {
					Text = version,
					TextScaled = true,
					-- Position = UDim2.fromScale(X_PADDING, 0),
					TextColor3 = studioColors.MainText,
					Size = UDim2.fromScale(1 - TEXT_X_SIZE, 1),
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = -1,

					{
						NEW("UITextSizeConstraint") {
							MaxTextSize = 20,
						},
					},
				},
			},
		},

		NEW("Frame") {
			Size = UDim2.fromScale(0.975, 0.03),
			BackgroundColor3 = studioColors.BackgroundColor,
			BackgroundTransparency = 0.65,

			{
				-- NEW("UIPadding") {
				-- 	PaddingLeft = UDim.new(0, 15),
				-- },

				NEW("TextLabel") {
					Text = "Powered by Flux (by Kohl's)",
					TextScaled = true,
					TextColor3 = studioColors.DimmedText,
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Center,
					LayoutOrder = -1,

					{
						NEW("UITextSizeConstraint") {
							MaxTextSize = 15,
						},
					},
				},
			},
		},
		NEW("Frame") {
			Size = UDim2.fromScale(0.85, 0.06),
			BackgroundColor3 = studioColors.BackgroundColor,
			BackgroundTransparency = 0.65,

			{
				-- NEW("UIPadding") {
				-- 	PaddingLeft = UDim.new(0, 15),
				-- },

				NEW("TextLabel") {
					Text = "All Rights Reserved. You may use this asset as permitted by the author, but you may not redistribute, resell, sublicense, or share the asset with third parties without explicit permission from the author.",
					TextScaled = true,
					TextColor3 = studioColors.DimmedText,
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextYAlignment = Enum.TextYAlignment.Top,
					LayoutOrder = -1,

					{
						NEW("UITextSizeConstraint") {
							MaxTextSize = 20,
						},
					},
				},
			},
		},
	}
end
