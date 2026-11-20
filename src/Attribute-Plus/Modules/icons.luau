local Studio = game:GetService("StudioService")

local module = {
	model = Studio:GetClassIcon("Model"),
	moduleScript = Studio:GetClassIcon("ModuleScript"),
	part = Studio:GetClassIcon("Part"),
	folder = Studio:GetClassIcon("Folder"),
	spawnlocation = Studio:GetClassIcon("SpawnLocation"),
	weld = Studio:GetClassIcon("Weld"),
}

return module
