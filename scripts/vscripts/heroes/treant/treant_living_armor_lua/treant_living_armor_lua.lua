LinkLuaModifier("modifier_treant_living_armor_lua", "heroes/treant/treant_living_armor_lua/modifier_treant_living_armor_lua", 0)
LinkLuaModifier("modifier_treant_building_live", "heroes/treant/treant_living_armor_lua/modifier_treant_building_live", 0)
LinkLuaModifier("modifier_treant_tower_thinker", "heroes/treant/modifier_treant_tower_thinker", 0)
LinkLuaModifier("modifier_treant_tower_disabled", "heroes/treant/modifier_treant_tower_disabled", 0)
LinkLuaModifier("modifier_treant_tower_custom_logic", "heroes/treant/modifier_treant_tower_custom_logic", 0)
LinkLuaModifier("modifier_tower_animation_spawn", "heroes/treant/modifier_tower_animation_spawn", 0)
LinkLuaModifier("modifier_treant_filler_death_timer", "heroes/treant/treant_living_armor_lua/modifier_treant_filler_death_timer", 0)
LinkLuaModifier("modifier_treant_tower_free_movement", "heroes/treant/modifier_treant_tower_free_movement", 0)
NEW_TOWERS_NAME = 
{
    ["npc_dota_goodguys_tower1_top"] = "npc_dota_goodguys_tower1_top_treant",
    ["npc_dota_goodguys_tower1_mid"] = "npc_dota_goodguys_tower1_mid_treant",
    ["npc_dota_goodguys_tower1_bot"] = "npc_dota_goodguys_tower1_bot_treant",
    ["npc_dota_goodguys_tower2_top"] = "npc_dota_goodguys_tower2_top_treant",
    ["npc_dota_goodguys_tower2_mid"] = "npc_dota_goodguys_tower2_mid_treant",
    ["npc_dota_goodguys_tower2_bot"] = "npc_dota_goodguys_tower2_bot_treant",
    ["npc_dota_goodguys_tower3_top"] = "npc_dota_goodguys_tower3_top_treant",
    ["npc_dota_goodguys_tower3_mid"] = "npc_dota_goodguys_tower3_mid_treant",
    ["npc_dota_goodguys_tower3_bot"] = "npc_dota_goodguys_tower3_bot_treant",
    ["npc_dota_goodguys_tower4"] =     "npc_dota_goodguys_tower4_treant",
    ["npc_dota_badguys_tower1_top"] = "npc_dota_goodguys_tower1_top_treant",
    ["npc_dota_badguys_tower1_mid"] = "npc_dota_goodguys_tower1_mid_treant",
    ["npc_dota_badguys_tower1_bot"] = "npc_dota_goodguys_tower1_bot_treant",
    ["npc_dota_badguys_tower2_top"] = "npc_dota_goodguys_tower2_top_treant",
    ["npc_dota_badguys_tower2_mid"] = "npc_dota_goodguys_tower2_mid_treant",
    ["npc_dota_badguys_tower2_bot"] = "npc_dota_goodguys_tower2_bot_treant",
    ["npc_dota_badguys_tower3_top"] = "npc_dota_goodguys_tower3_top_treant",
    ["npc_dota_badguys_tower3_mid"] = "npc_dota_goodguys_tower3_mid_treant",
    ["npc_dota_badguys_tower3_bot"] = "npc_dota_goodguys_tower3_bot_treant",
    ["npc_dota_badguys_tower4"] = "npc_dota_goodguys_tower4_treant",
}

FILLER_MAX_RADIUS_RANGE = 300
FILLER_DAMAGE = 100
FILLER_MOVESPEED = 500

treant_living_armor_lua = treant_living_armor_lua or class({})

function treant_living_armor_lua:Precache(context)
    PrecacheModel("models/trent_tower/t1.vmdl", context)
	PrecacheModel("models/trent_statue/statue_geometry.vmdl", context)
end

function treant_living_armor_lua:GetAbilityTextureName()
    if self:bIsUpgraded() then return "treant_living_armor_30lvl" end
    return  "treant_living_armor" 
end

function treant_living_armor_lua:GiveModifier(entity, is_building)
    local duration = self:GetSpecialValueFor("duration")
    local result = entity
    if entity:IsBuilding() and not is_building and self:IsGoodBuilding(entity) and self:bIsUpgraded() then
        duration = duration + 2
        if string.find( entity:GetUnitName(), "tower" ) then 
            result = self:TowerAlive(entity, self:GetCaster():GetPlayerOwnerID())
            result:AddNewModifier(result, self, "modifier_kill", {duration = duration})
        elseif string.find( entity:GetUnitName(), "filler" ) then 
            result = self:FillerAlive(entity, self:GetCaster():GetPlayerOwnerID())
            result:AddNewModifier(result, self, "modifier_treant_filler_death_timer", {duration = duration})
        end
        self:EndCooldown()
        self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_building_live", {duration = duration})
        local ability = self
        Timers:CreateTimer(FrameTime(), function()
            if not ability or ability:IsNull() then return end
            if not result or result:IsNull() or not result:IsAlive() then
                self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_treant_building_live", {duration = duration})
                ability:StartCooldown(ability:GetEffectiveCooldown(ability:GetLevel()))
                return
            end
            return FrameTime()
        end)
    end
    result:AddNewModifier(self:GetCaster(), self, "modifier_treant_living_armor_lua", {duration = duration})
    return result
end

function treant_living_armor_lua:GetBehavior()
    if self:GetSpecialValueFor("aoe_radius") == 0 then
        return DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_POINT
    else
        return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_AOE
    end
end

function treant_living_armor_lua:GetAOERadius()
    return self:GetSpecialValueFor("aoe_radius")
end

function treant_living_armor_lua:FillerAlive(filler, id)
    local new_filler = CreateUnitByName("npc_dota_goodguys_fillers_treant", filler:GetAbsOrigin(), false, nil, nil, filler:GetTeamNumber())
    new_filler:SetOwner(self:GetCaster())
    new_filler:SetBaseDamageMax(FILLER_DAMAGE)
    new_filler:SetBaseDamageMin(FILLER_DAMAGE)
    new_filler:SetBaseMoveSpeed(FILLER_MOVESPEED)
    new_filler:SetForwardVector(filler:GetForwardVector())
    new_filler:SetAbsOrigin(filler:GetAbsOrigin())
    new_filler.original_filler = filler
    new_filler.spawn_origin = filler:GetAbsOrigin()
    new_filler:SetHealth(filler:GetHealth())
    if filler:GetName() == "good_filler_custom" then
        new_filler.is_middle_game = true
        new_filler:SetBaseDamageMax(FILLER_DAMAGE / 2)
        new_filler:SetBaseDamageMin(FILLER_DAMAGE / 2)
        local new_health = new_filler:GetBaseMaxHealth() / 2
        new_filler:SetBaseMaxHealth(new_health)
        new_filler:SetMaxHealth(new_health)
        new_filler:SetHealth(new_health)
    end

    -- Апгрейд абилок
    for i=0,6 do
        local ability = new_filler:GetAbilityByIndex(i)
        if ability then
            ability:SetLevel(1)
        end
    end

    local original_filler = new_filler.original_filler

    -- Удаление туалета оригинального
    local modifier_treant_tower_disabled = original_filler:AddNewModifier(original_filler, nil, "modifier_treant_tower_disabled", {})

    -- Выдача логики и контроля над туалетом
    local modifier_treant_filler_custom_logic = new_filler:AddNewModifier(new_filler, nil, "modifier_treant_filler_custom_logic", {original_tower = original_filler:entindex()})
    if id then
        new_filler:SetControllableByPlayer(id, true)
    end
    return new_filler
end

function treant_living_armor_lua:IsGoodBuilding(entity)
    return string.find( entity:GetUnitName(), "tower" ) or string.find( entity:GetUnitName(), "filler" )
end

function treant_living_armor_lua:TowerAlive(tower, id)
    -- Установка кастомного тавера
    local new_tower = CreateUnitByName(NEW_TOWERS_NAME[tower:GetUnitName()], tower:GetAbsOrigin(), false, nil, nil, tower:GetTeamNumber())
    new_tower:SetOwner(self:GetCaster())
    new_tower:SetBaseDamageMax(string.find(tower:GetUnitName(), "tower1") and 200 or 400)
    new_tower:SetBaseDamageMin(string.find(tower:GetUnitName(), "tower1") and 200 or 400)
    new_tower:SetBaseMoveSpeed(375)
    new_tower:SetForwardVector(tower:GetForwardVector())
    new_tower:SetAbsOrigin(tower:GetAbsOrigin())
    new_tower:SetHealth(tower:GetHealth())
    new_tower.original_tower = tower
    -- Апгрейд абилок
    for i=0,6 do
        local ability = new_tower:GetAbilityByIndex(i)
        if ability then
            ability:SetLevel(1)
        end
    end

    -- Скрытие тавера и добавление эффекта радиуса хождения
    local modifier_treant_tower_disabled = tower:AddNewModifier(tower, nil, "modifier_treant_tower_disabled", {})
    new_tower:AddNewModifier(new_tower, nil, "modifier_treant_tower_free_movement", {})
    -- Добавление управления тавером
    local modifier_treant_tower_custom_logic = new_tower:AddNewModifier(new_tower, nil, "modifier_treant_tower_custom_logic", {original_tower = tower:entindex(), radius = 700})
    if modifier_treant_tower_custom_logic then
        modifier_treant_tower_custom_logic.original_thinker = modifier_treant_tower_thinker
        if id then
            modifier_treant_tower_custom_logic.is_control_id = id
        end
    end

    local npc_dota_building_tower_teleport = CreateUnitByName("npc_dota_building_tower_teleport", new_tower:GetAbsOrigin(), false, nil, nil, new_tower:GetTeamNumber())
    if npc_dota_building_tower_teleport then
        npc_dota_building_tower_teleport:AddNewModifier(npc_dota_building_tower_teleport, nil, "modifier_treant_tower_disabled", {})
        Timers:CreateTimer(FrameTime(), function()
            if new_tower and not new_tower:IsNull() then
                npc_dota_building_tower_teleport:SetAbsOrigin(new_tower:GetAbsOrigin())
                npc_dota_building_tower_teleport:RemoveNoDraw()
                return FrameTime()
            end
            npc_dota_building_tower_teleport:Destroy()
        end)
    end

    new_tower:AddNewModifier(new_tower, nil, "modifier_tower_animation_spawn", {duration = 2})
    new_tower:StartGesture(ACT_DOTA_SPAWN)

    if id then
        new_tower:SetControllableByPlayer(id, true)
    end
    return new_tower
end

function treant_living_armor_lua:Precache(context)
    PrecacheResource("partricle", "particles/units/heroes/hero_treant/treant_livingarmor.vpcf", context)
end

function treant_living_armor_lua:OnSpellStart()
    local caster = self:GetCaster()
    caster:EmitSound("Hero_Treant.LivingArmor.Cast")
    local target = self:GetCursorTarget()
    local point = self:GetCursorPosition()
    if target then
        result = self:GiveModifier(target, self:GetCaster():HasModifier("modifier_treant_building_live"))
        if not result then 
            self:EndCooldown()
            self:RefundManaCost()
            CustomGameEventManager:Send_ServerToPlayer(self:GetCaster():GetPlayerOwner(), "CreateIngameErrorMessage", {message="#dota_hud_error_cant_cast_on_other"})
            return
        end
    else
        if self:GetAOERadius() == 0 then
            local targets = FindUnitsInRadius(caster:GetTeamNumber(), point, nil, 99999, DOTA_UNIT_TARGET_TEAM_FRIENDLY, self:GetAbilityTargetType(), 0, 1, false)
            for _, target in pairs(targets) do
                result = self:GiveModifier(target, self:GetCaster():HasModifier("modifier_treant_building_live"))
                if result then
                    return 
                end
            end
        else
            local targets = FindUnitsInRadius(caster:GetTeamNumber(), point, nil, self:GetAOERadius(), DOTA_UNIT_TARGET_TEAM_FRIENDLY, self:GetAbilityTargetType(), 0, 1, false)
            for _, target in pairs(targets) do
                result = self:GiveModifier(target, self:GetCaster():HasModifier("modifier_treant_building_live"))
            end
        end
    end
end