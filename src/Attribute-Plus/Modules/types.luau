local Fusion = require(script.Parent.Parent.Packages.Fusion)

export type register = (key: string, value: string) -> ()

export type scope = Fusion.Scope<typeof(Fusion)>
export type tabs = {
	id: string,
	component: (scope: Fusion.Scope<typeof(Fusion)>) -> GuiObject,
}

return {}
