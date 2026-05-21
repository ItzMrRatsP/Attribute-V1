local Studio = game:GetService("StudioService")

local module = {}

module.model = Studio:GetClassIcon("Model")
module.moduleScript = Studio:GetClassIcon("ModuleScript")
module.part = Studio:GetClassIcon("Part")
module.folder = Studio:GetClassIcon("Folder")
module.spawnlocation = Studio:GetClassIcon("SpawnLocation")

return module
