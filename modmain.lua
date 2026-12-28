local AddPrefabPostInit = AddPrefabPostInit
local GetModConfigData = GetModConfigData
local UpvalueUtil = GlassicAPI.UpvalueUtil
GLOBAL.setfenv(1, GLOBAL)

local tall_chests = not GetModConfigData("FORCE_SMALL_CHEST")

local function ChestUpgradeVisuals(inst)
	local skin_name = (inst:GetSkinBuild() or ""):gsub("treasurechest_", "") -- DO NOT USE inst.AnimState:GetSkinBuild()
	if tall_chests and inst._chestupgrade_stacksize then
		inst.AnimState:SetBank("chest_upgraded")
		inst.AnimState:SetBuild("treasure_chest_upgraded")
		if skin_name ~= "" then
			skin_name = "treasurechest_upgraded_" .. skin_name
			inst.AnimState:SetSkin(skin_name, "treasure_chest_upgraded")
		end
	else
		inst.AnimState:SetBank("chest")
		inst.AnimState:SetBuild("treasure_chest")
		if skin_name ~= "" then
			skin_name = "treasurechest_" .. skin_name
			inst.AnimState:SetSkin(skin_name, "treasure_chest")
		end
	end
end

AddPrefabPostInit("dragonflychest", function(inst)
	if not TheWorld.ismastersim then return end
	local do_upgrade_visuals, fn_i, scope_fn = UpvalueUtil.GetUpvalue(inst.components.upgradeable.onupgradefn, "DoUpgradeVisuals")
	local function DoUpgradeVisuals(inst)
		do_upgrade_visuals(inst)
		inst:PushEvent("dragonflychest_upgruded")
	end
	debug.setupvalue(scope_fn, fn_i, DoUpgradeVisuals)
end)

local _treasurechest_clear_fn = treasurechest_clear_fn
function treasurechest_clear_fn(inst)
	if inst.prefab == "dragonflychest" then
		local ret = {dragonflychest_clear_fn(inst)}
		inst:RemoveEventCallback("dragonflychest_upgruded", ChestUpgradeVisuals)
		inst.AnimState:SetBank(inst._chestupgrade_stacksize and tall_chests and "dragonfly_chest_upgraded" or "dragonfly_chest")
		inst.AnimState:SetScale(1, 1, 1)
		return unpack(ret)
	end
	return _treasurechest_clear_fn(inst)
end

local _treasurechest_init_fn = treasurechest_init_fn
function treasurechest_init_fn(inst, build_name)
	local ret = {_treasurechest_init_fn(inst, build_name)}
	if inst.prefab == "dragonflychest_placer" then
		inst.AnimState:SetBank("chest")
		inst.AnimState:SetScale(1.2, 1.2, 1.2)
	elseif inst.prefab == "dragonflychest" then
		inst:ListenForEvent("dragonflychest_upgruded", ChestUpgradeVisuals)
		inst.AnimState:SetBank(inst._chestupgrade_stacksize and tall_chests and "chest_upgraded" or "chest")
		inst.AnimState:SetScale(1.2, 1.2, 1.2)
		if not tall_chests then
			basic_init_fn(inst, build_name, "treasure_chest")
		end
	end
	return unpack(ret)
end

GlassicAPI.SkinHandler.AddModSkins({
	dragonflychest = ArrayUnion(PREFAB_SKINS["treasurechest"])
})