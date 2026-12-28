local function zheng(zh, en)
	local LOC = {
		zh = zh,
		zht = zh,
	}
	return LOC[locale] or en
end

version = "2.0"
-- basic info --
name = zheng("龙鳞箱子扩展皮肤", "Extended skins for Dragonfly Chests")
author = zheng("鸭子乐园", "Ducklantis")
changelog = zheng(
	[[
- 适配新版本 Glassic API
- 修复与暗夜故事集同时启用时崩溃的问题
- 修复开启“只显示矮箱子”后，重建的龙鳞箱子不显示的问题
]],
	[[
- Adapt to the new version of Glassic API
- Fix a crash when Night Stories is also enabled
- Fix rebuilt Dragonfly Chests being invisible with No Tall Chests on
]]
)
description = zheng("版本: ", "Version: ")
	.. version
	.. zheng("\n\n本次更新:\n", "\n\nChanges:\n")
	.. changelog
	.. "\n"
	.. zheng("允许龙鳞箱子使用箱子的皮肤，你需要拥有这些皮肤。", "Allows reskinning Dragonfly Chests with skins of Chests. You must own these skins.")

api_version = 10
dst_compatible = true
all_clients_require_mod = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

mod_dependencies = {
	{
		workshop = "workshop-2521851770", -- Glassic API
		["GlassicAPI"] = false,
		["Glassic API - DEV"] = true,
	},
}

folder_name = folder_name or "workshop-"
if not folder_name:find("workshop-") then
	name = name .. " - DEV"
end

local boolean = {
	{ description = zheng("启用", "Yes"), data = true },
	{ description = zheng("禁用", "No"), data = false },
}

configuration_options = {
	{
		name = "FORCE_SMALL_CHEST",
		label = zheng("只显示矮箱子", "No Tall Chests"),
		hover = zheng("即使是扩容过的箱子也只会显示为矮箱子", "Show original chest style even if upgraded."),
		options = boolean,
		default = false,
	},
}
