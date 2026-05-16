local RunService = game:GetService("RunService")
local Fusion = require(script.Parent.Parent.Packages.Fusion)

local scope = Fusion.scoped(Fusion)
local val = scope:Value(Vector2.new(0, 0))

local cam = workspace.CurrentCamera

RunService.PreRender:Connect(function()
	val:set(cam.ViewportSize)
end)

return val
