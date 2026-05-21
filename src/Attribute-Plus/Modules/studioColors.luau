local theme = settings().Studio.Theme
local module = {}

module.BackgroundColor = theme:GetColor(Enum.StudioStyleGuideColor.MainBackground)
-- module.TextColor = theme:GetColor(Enum.StudioStyleGuideColor.TextColor)
module.TableItem = theme:GetColor(Enum.StudioStyleGuideColor.TableItem)

module.TabBar = theme:GetColor(Enum.StudioStyleGuideColor.TabBar)
module.TitleBarText = theme:GetColor(Enum.StudioStyleGuideColor.TitlebarText)
module.MainButton = theme:GetColor(Enum.StudioStyleGuideColor.MainButton)
module.BooleanColor = Color3.fromRGB(255, 255, 255)

-- module.ButtonEnter = theme:GetColor(Enum.StudioStyleGuideColor.DialogButton)
module.Border = theme:GetColor(Enum.StudioStyleGuideColor.InputFieldBorder)
module.Button = theme:GetColor(Enum.StudioStyleGuideColor.Button)
module.ScrollBar = theme:GetColor(Enum.StudioStyleGuideColor.ScrollBar)
module.Tab = theme:GetColor(Enum.StudioStyleGuideColor.Tab)
module.Dropdown = theme:GetColor(Enum.StudioStyleGuideColor.Dropdown)
module.MainText = theme:GetColor(Enum.StudioStyleGuideColor.MainText)
module.SubText = theme:GetColor(Enum.StudioStyleGuideColor.SubText)
module.DimmedText = theme:GetColor(Enum.StudioStyleGuideColor.DimmedText)
module.InputFieldBackground = theme:GetColor(Enum.StudioStyleGuideColor.InputFieldBackground)
module.TableItem = theme:GetColor(Enum.StudioStyleGuideColor.TableItem)
module.AttributeCog = theme:GetColor(Enum.StudioStyleGuideColor.AttributeCog)
module.CheckedFieldBackground = theme:GetColor(Enum.StudioStyleGuideColor.CheckedFieldBackground)

return module
