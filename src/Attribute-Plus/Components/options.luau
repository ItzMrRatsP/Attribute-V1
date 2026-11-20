local GuiService = game:GetService("GuiService")
local Flux = require(script.Parent.Parent.Packages.Flux)
local clicked = require(script.Parent.Parent.Modules.clicked)
local showOpts = require(script.Parent.Parent.Modules.showOpts)
local studioColors = require(script.Parent.Parent.Modules.studioColors)

const NEW = Flux.new
const SPRING = Flux.spring

const FREQ, DAMP = 3, 1
const X_SIZE, Y_SIZE = 130, 100

return function(): CanvasGroup
	return NEW("CanvasGroup") {
		BackgroundColor3 = studioColors.BackgroundColor,
		BorderColor3 = studioColors.Border,
		BorderSizePixel = 1.25,

		GroupTransparency = SPRING(
			Flux(function(): number
				return if showOpts() then 0 else 1
			end),
			FREQ,
			DAMP
		),

		Position = Flux(function(): UDim2
			local node = clicked()
			local inset = GuiService:GetGuiInset()
			return UDim2.fromOffset(node.X, node.Y - (inset.Y * 2))
		end),

		Size = UDim2.fromOffset(X_SIZE, Y_SIZE),
		ZIndex = 40,
	}
end
