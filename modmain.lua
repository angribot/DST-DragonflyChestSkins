local ok, api = GLOBAL.pcall(require, "glassicapi")
if not ok then
	GLOBAL.error("Extended skins for Dragonfly Chests requires Glassic API 4.99 or newer. Update and enable it before entering a world.\n" .. api)
end
local GA = api.ForMod(env)

local tall_chests = not GetModConfigData("FORCE_SMALL_CHEST")

local function refresh_chest_visuals(inst)
	local skin_build = inst._treasurechest_build
	if not skin_build then
		return
	end
	if tall_chests and inst._chestupgrade_stacksize then
		skin_build = skin_build:gsub("treasurechest_", "treasurechest_upgraded_")
		inst.AnimState:SetBank("chest_upgraded")
		inst.AnimState:SetBuild("treasure_chest_upgraded")
		inst.AnimState:SetSkin(skin_build, "treasure_chest_upgraded")
	else
		inst.AnimState:SetBank("chest")
		inst.AnimState:SetBuild("treasure_chest")
		inst.AnimState:SetSkin(skin_build, "treasure_chest")
	end
end

-- Vanilla plays "rebuild", which the "chest" bank lacks: the chest would stay invisible.
local function on_restored_from_collapsed(inst)
	if inst._treasurechest_build then
		inst.AnimState:PlayAnimation("place")
		inst.AnimState:PushAnimation("closed", false)
	end
end

-- Call after vanilla OnUpgrade: listeners run in registration order.
local function fix_restore_animation(inst)
	if not tall_chests then
		inst:ListenForEvent("restoredfromcollapsed", on_restored_from_collapsed)
	end
end

AddPrefabPostInit("dragonflychest", function(inst)
	if not GLOBAL.TheWorld.ismastersim then
		return
	end

	local upgradeable = inst.components.upgradeable
	local _OnUpgrade = upgradeable.onupgradefn
	upgradeable:SetOnUpgradeFn(function(inst, performer, upgraded_from_item)
		if not upgraded_from_item then
			_OnUpgrade(inst, performer, upgraded_from_item)
			refresh_chest_visuals(inst)
			fix_restore_animation(inst)
			return
		end

		-- Vanilla delays its visuals with DoTaskInTime, and tasks due on one tick run in no fixed order.
		local instance_do_task_in_time = GLOBAL.rawget(inst, "DoTaskInTime")
		local do_task_in_time = inst.DoTaskInTime
		inst.DoTaskInTime = function(self, time, fn, ...)
			return do_task_in_time(self, time, function(...)
				fn(...)
				refresh_chest_visuals(inst)
			end, ...)
		end
		_OnUpgrade(inst, performer, upgraded_from_item)
		inst.DoTaskInTime = instance_do_task_in_time
		fix_restore_animation(inst)
	end)

	-- Vanilla OnLoad calls its local OnUpgrade, not the component's.
	local _OnLoad = inst.OnLoad
	inst.OnLoad = function(inst, ...)
		_OnLoad(inst, ...)
		if inst._chestupgrade_stacksize then
			refresh_chest_visuals(inst)
			fix_restore_animation(inst)
		end
	end
end)

local _treasurechest_clear_fn = GLOBAL.treasurechest_clear_fn
function GLOBAL.treasurechest_clear_fn(inst)
	if inst.prefab ~= "dragonflychest" then
		return _treasurechest_clear_fn(inst)
	end
	if not GLOBAL.TheWorld.ismastersim then
		return
	end
	inst._treasurechest_build = nil
	GLOBAL.dragonflychest_clear_fn(inst)
	-- Match the build that dragonflychest_clear_fn picks.
	inst.AnimState:SetBank(inst._chestupgrade_stacksize and "dragonfly_chest_upgraded" or "dragonfly_chest")
	inst.AnimState:SetScale(1, 1, 1)
end

local _treasurechest_init_fn = GLOBAL.treasurechest_init_fn
function GLOBAL.treasurechest_init_fn(inst, build_name, ...)
	_treasurechest_init_fn(inst, build_name, ...)
	if inst.prefab == "dragonflychest_placer" then
		inst.AnimState:SetBank("chest")
		inst.AnimState:SetScale(1.2, 1.2, 1.2)
	elseif inst.prefab == "dragonflychest" and GLOBAL.TheWorld.ismastersim then
		-- The "chest" bank lacks "rebuild", so a chest reskinned while playing it would turn invisible.
		local interrupt_rebuild = not tall_chests and inst.AnimState:IsCurrentAnimation("rebuild")
		inst._treasurechest_build = build_name
		refresh_chest_visuals(inst)
		if interrupt_rebuild then
			inst.AnimState:PlayAnimation("closed")
		end
		inst.AnimState:SetScale(1.2, 1.2, 1.2)
	end
end

-- Glassic API 4.99 Skins.Register rejects names already indexed in PREFAB_SKINS.
local skins = GLOBAL.PREFAB_SKINS.dragonflychest
local ids = GLOBAL.PREFAB_SKINS_IDS.dragonflychest
for _, name in ipairs(GLOBAL.PREFAB_SKINS.treasurechest) do
	if not ids[name] and not GA.Skins.IsManaged(name) then
		skins[#skins + 1] = name
		ids[name] = #skins
	end
end
