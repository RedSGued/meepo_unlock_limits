
_G.invoker_invoke_lua = class({})
_G.invoker_invoke_lua.forges = {}
_G.invoker_invoke_lua.forges_remenant = {}

LinkLuaModifier("modifier_invoker_invoke_lua_behaivor", "heroes/invoker/invoker_invoke_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_invoke_lua_cast_range", "heroes/invoker/invoker_invoke_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_invoke_lua_aoe_radius", "heroes/invoker/invoker_invoke_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_invoke_lua_cast_animation", "heroes/invoker/invoker_invoke_lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_invoker_invoke_lua_texture", "heroes/invoker/invoker_invoke_lua", LUA_MODIFIER_MOTION_NONE)

require("heroes/invoker/modifier_custom_invoker_cooldown")

require("heroes/invoker/invoker_sun_strike_lua")
require("heroes/invoker/invoker_cold_snap_lua")
require("heroes/invoker/invoker_ghost_walk_lua")
require("heroes/invoker/invoker_alacrity_lua")
require("heroes/invoker/invoker_emp_lua")
require("heroes/invoker/invoker_deafening_blast_lua")
require("heroes/invoker/invoker_forge_spirit_lua")
require("heroes/invoker/invoker_chaos_meteor_lua")
require("heroes/invoker/invoker_ice_wall_lua")
require("heroes/invoker/invoker_tornado_lua")

--------------------------------------------------------------------------

require("heroes/invoker/invoker_nature_wall_lua")
require("heroes/invoker/invoker_comet_lua")
require("heroes/invoker/invoker_fireshtorm_lua")
require("heroes/invoker/invoker_nature_shield_lua")
require("heroes/invoker/invoker_pit_lua")
require("heroes/invoker/invoker_heallig_tree_lua")
require("heroes/invoker/invoker_heavy_wind_lua")
require("heroes/invoker/invoker_remenant_lua")
require("heroes/invoker/invoker_ball_light_lua")
require("heroes/invoker/invoker_flame_guard_lua")
require("heroes/invoker/invoker_frost_era_lua")
require("heroes/invoker/invoker_frost_blast_lua")
require("heroes/invoker/invoker_chaos_explotion_lua")
require("heroes/invoker/invoker_surge_lua")
require("heroes/invoker/invoker_storm_wind_lua")
require("heroes/invoker/invoker_tower_forge_lua")
require("heroes/invoker/invoker_black_hole_lua")
require("heroes/invoker/invoker_purge_heal_lua")
require("heroes/invoker/invoker_sprout_lua")
require("heroes/invoker/invoker_target_root_lua")

function invoker_invoke_lua:IsStealable()
    return false
end

function invoker_invoke_lua:CastFilterResultTarget(hTarget)
    local stack = self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_texture", self:GetCaster())
    if stack == 3 and self:GetCaster():HasScepter() and self:GetCaster():GetHeroFacetID() == 5 then
        return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_BOTH, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, self:GetCaster():GetTeamNumber())
    end
    if stack == 1 then
        return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, self:GetCaster():GetTeamNumber())
    end
    if stack == 6 then
        return UnitFilter(hTarget, DOTA_UNIT_TARGET_TEAM_FRIENDLY, DOTA_UNIT_TARGET_BASIC + DOTA_UNIT_TARGET_HERO, DOTA_UNIT_TARGET_FLAG_NONE, self:GetCaster():GetTeamNumber())
    end
    return UF_SUCCESS
end

function invoker_invoke_lua:GetCustomCastErrorTarget(hTarget)
    return "#dota_hud_error_too_close"
end

function invoker_invoke_lua:Spawn()
    if not IsServer() then
        return
    end
    self:SetHidden(true)
    self:SetLevel(1)
    OrbController.invoker_invoke_lua = self
end

function invoker_invoke_lua:GetManaCost(iLevel)
    return self.int_to_manacost[self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_texture", self:GetCaster())]
end

function invoker_invoke_lua:GetAbilityTextureName()
    return self.int_to_texture[self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_texture", self:GetCaster())] or "invoker_invoke_30lvl"
end

function invoker_invoke_lua:GetCastAnimation()
    return self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_cast_animation", self:GetCaster())
end

function invoker_invoke_lua:GetAOERadius()
    local aoe = self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_aoe_radius", self:GetCaster())
    if aoe > 0 then
        return aoe + self:GetCaster():GetAOEIncrease_Constant() * self:GetCaster():GetAOEIncrease_Percentage()
    end
    return 0
end

function invoker_invoke_lua:GetCastRange(vLocation, hTarget)
    local range = self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_cast_range", self:GetCaster())
    if range > 0 then
        return range
    end
    return 999999
end

function invoker_invoke_lua:GetBehavior()
    if self:GetLevel() == 0 then
        return DOTA_ABILITY_BEHAVIOR_HIDDEN
    end
    local stack = self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_texture", self:GetCaster())
    if stack == 3 and self:GetCaster():HasScepter() and self:GetCaster():GetHeroFacetID() == 5 then
        return DOTA_ABILITY_BEHAVIOR_OPTIONAL_POINT + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_IGNORE_CHANNEL + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE
    end
    local Behavior = self:GetCaster():GetModifierStackCount("modifier_invoker_invoke_lua_behaivor", self:GetCaster())
    if Behavior ~= 0 then
        return Behavior + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE
    end
    return DOTA_ABILITY_BEHAVIOR_POINT + DOTA_ABILITY_BEHAVIOR_UNIT_TARGET + DOTA_ABILITY_BEHAVIOR_IGNORE_CHANNEL + DOTA_ABILITY_BEHAVIOR_NOT_LEARNABLE
end

function invoker_invoke_lua:OnAbilityUpgrade(hUpgradeAbility)
	if not self.invoker_quas and hUpgradeAbility:GetAbilityName() == "invoker_quas_lua" and hUpgradeAbility:bIsUpgraded() then
		self.invoker_quas = true
	end
    if not self.invoker_wex and hUpgradeAbility:GetAbilityName() == "invoker_wex_lua" and hUpgradeAbility:bIsUpgraded() then
		self.invoker_wex = true
	end
	if not self.invoker_exort and hUpgradeAbility:GetAbilityName() == "invoker_exort_lua" and hUpgradeAbility:bIsUpgraded() then
		self.invoker_exort = true
    end
    if self.invoker_quas and self.invoker_wex and self.invoker_exort and not self.is_upgraded then
        self.is_upgraded = true
        local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
        if player then
            add_ability_level("invoker_invoke_lua", 1)
            add_ability_level("invoker_invoke", 1)

            send_max_level_event("invoker_invoke_lua", self:GetCaster(), nil)
            CustomGameEventManager:Send_ServerToPlayer(player, "invoker_max_level", {})
            self.listener = CustomGameEventManager:RegisterListener( "ivoker_unlock_cast", function(_, data)
                self:ivoker_unlock_cast(data)
            end)
        end
        self.remenant = CreateHeroForPlayer(self:GetCaster():GetClassname(), self:GetCaster():GetPlayerOwner())
        Timers:CreateTimer(FrameTime(),function()
            if not self.remenant then
                return FrameTime()
            end
            _G.remenant = self.remenant
            self.remenant:AddNewModifier(self:GetCaster(), self, "modifier_invoker_remenant_lua_hidden", {})
        end)
    end
end

function invoker_invoke_lua:ivoker_unlock_cast(data)
    local caster = self:GetCaster()
    if not caster or caster:IsNull() then
        return
    end

    local player_id = tonumber(data.PlayerID)
    local owner_id = caster:GetPlayerOwnerID()
    if player_id == nil or owner_id ~= player_id then
        return
    end

    CustomGameEventManager:UnregisterListener(self.listener)
    ABILITIES_SPECIAL_UPGRADE_FLAGS.invoker_flag = true
    CustomNetTables:SetTableValue("dota_no_limit", "special_upgrade_flags", ABILITIES_SPECIAL_UPGRADE_FLAGS)
    caster:RemoveAbility("invoker_empty1")
    caster:RemoveAbility("invoker_empty2")

    local quas = caster:FindAbilityByName("invoker_quas")
    local level = quas:GetLevel()
    -- caster:AddAbility("invoker_quas_lua"):SetLevel(level)
    -- caster:SwapAbilities("invoker_quas", "invoker_quas_lua", false, true)
    caster:RemoveAbility("invoker_quas")

    local wex = caster:FindAbilityByName("invoker_wex")
    level = wex:GetLevel()
    -- caster:AddAbility("invoker_wex_lua"):SetLevel(level)
    -- caster:SwapAbilities("invoker_wex", "invoker_wex_lua", false, true)
    caster:RemoveAbility("invoker_wex")

    local exort = caster:FindAbilityByName("invoker_exort")
    level = exort:GetLevel()
    -- caster:AddAbility("invoker_exort_lua"):SetLevel(level)
    -- caster:SwapAbilities("invoker_exort", "invoker_exort_lua", false, true)
    caster:RemoveAbility("invoker_exort")

    caster:AddAbility("invoker_nature_lua")
    caster:SwapAbilities(caster:GetAbilityByIndex(3):GetAbilityName(), "invoker_nature_lua", false, true)

    caster:AddAbility("invoker_chaos_lua")
    caster:SwapAbilities(caster:GetAbilityByIndex(4):GetAbilityName(), "invoker_chaos_lua", false, true)

    self:SetHidden(false)
    caster:SwapAbilities("invoker_invoke", "invoker_invoke_lua", false, true)


    caster:RemoveAllModifiersOfName("modifier_invoker_quas_instance")
    caster:RemoveAllModifiersOfName("modifier_invoker_wex_instance")
    caster:RemoveAllModifiersOfName("modifier_invoker_exort_instance")

    caster:RemoveModifierByName("modifier_unlock_limits_invoker_spesial")
    caster:AddNewModifier(caster, nil, "modifier_unlock_limits", {})
end

function invoker_invoke_lua:OnSpellStart()
    OrbController.invoker_invoke_lua = self
    local spell_name = OrbController:GetSpellName()
    if spell_name ~= nil and self[spell_name] then
        self.current_ability = spell_name
        if self.remenant ~= nil and self[spell_name .. "_remenant"] and not self.remenant:HasModifier("modifier_invoker_remenant_lua_hidden") then
            self[spell_name .. "_remenant"](self)
            self.remenant:StartGesture(self:GetCastAnimation())
        end
        self[spell_name](self)
        if not IsInToolsMode() then
            OrbController:RemoveAllOrbs()
        end
        self:GetCaster():FindModifierByName("modifier_invoker_invoke_lua_texture"):SetStackCount(0)
    else
        local player = PlayerResource:GetPlayer(self:GetCaster():GetPlayerOwnerID())
        if player then
            CustomGameEventManager:Send_ServerToPlayer(player, "CreateIngameErrorMessage", { message = "Способность не найдена" })
        end
        self:EndCooldown()
        self:RefundManaCost()
    end
end

function invoker_invoke_lua:GetIntrinsicModifierName()
    return "modifier_invoker_invoke_lua_behaivor"
end

modifier_invoker_invoke_lua_behaivor = class({})
--Classifications template
function modifier_invoker_invoke_lua_behaivor:IsHidden()
    return true
end

function modifier_invoker_invoke_lua_behaivor:IsDebuff()
    return false
end

function modifier_invoker_invoke_lua_behaivor:IsPurgable()
    return false
end

function modifier_invoker_invoke_lua_behaivor:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_invoke_lua_behaivor:IsStunDebuff()
    return false
end

function modifier_invoker_invoke_lua_behaivor:RemoveOnDeath()
    return false
end

function modifier_invoker_invoke_lua_behaivor:DestroyOnExpire()
    return false
end

function modifier_invoker_invoke_lua_behaivor:OnCreated()
    if not IsServer() then
        return
    end
    _G.OrbController.caster = self:GetCaster()
    self.cast_range = self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_invoke_lua_cast_range", {})
    self.aoe_radius = self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_invoke_lua_aoe_radius", {})
    self.cast_animation = self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_invoke_lua_cast_animation", {})
    self.texture = self:GetParent():AddNewModifier(self:GetCaster(), self:GetAbility(), "modifier_invoker_invoke_lua_texture", {})
    local spell_name = OrbController:GetSpellName()
    if spell_name ~= nil then
        local kv = GetAbilityKeyValuesByName(spell_name)
        if kv.AbilityCastRange ~= nil then
            self.cast_range:SetStackCount(tonumber(kv.AbilityCastRange))
        else
            self.cast_range:SetStackCount(0)
        end
        if kv.AoERadius ~= nil then
            if spell_name == "invoker_sprout_lua" then
                local kvv = OrbController:GetAbilityKV("invoker_sprout_lua")
                self.aoe_radius:SetStackCount(tonumber(kvv.radius))
            else
                self.aoe_radius:SetStackCount(tonumber(kv.AoERadius))
            end
        else
            self.aoe_radius:SetStackCount(0)
        end
        if kv.AbilityCastAnimation ~= nil then
            local animation = GetCastAnimationInt(kv.AbilityCastAnimation)
            self.cast_animation:SetStackCount(animation)
        else
            self.cast_animation:SetStackCount(0)
        end
        if kv.AbilityTextureName ~= nil then
            local texture = TextureNameToInt(kv.AbilityTextureName)
            self.texture:SetStackCount(texture)
        else
            self.texture:SetStackCount(0)
        end
        if kv.AbilityBehavior ~= nil then
            local behavior = GetBehaviorFromString(kv.AbilityBehavior)
            if spell_name == "invoker_purge_heal_lua" then
                local custom_cd = self:GetCaster():FindAllModifiersByName("modifier_invoker_purge_heal_lua_cast_cd")
                if #custom_cd > 0 then
                    self:SetStackCount(behavior)
                else
                    self:SetStackCount(behavior - DOTA_ABILITY_BEHAVIOR_IGNORE_PSEUDO_QUEUE - DOTA_ABILITY_BEHAVIOR_IMMEDIATE)
                end
            else
                self:SetStackCount(behavior)
            end
        else
            self:SetStackCount(0)
        end
    end
end

function modifier_invoker_invoke_lua_behaivor:OnRefresh()
    self:OnCreated()
end

modifier_invoker_invoke_lua_cast_range = class({})
--Classifications template
function modifier_invoker_invoke_lua_cast_range:IsHidden()
    return true
end

function modifier_invoker_invoke_lua_cast_range:IsDebuff()
    return false
end

function modifier_invoker_invoke_lua_cast_range:IsPurgable()
    return false
end

function modifier_invoker_invoke_lua_cast_range:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_invoke_lua_cast_range:IsStunDebuff()
    return false
end

function modifier_invoker_invoke_lua_cast_range:RemoveOnDeath()
    return false
end

function modifier_invoker_invoke_lua_cast_range:DestroyOnExpire()
    return false
end

modifier_invoker_invoke_lua_aoe_radius = class({})
--Classifications template
function modifier_invoker_invoke_lua_aoe_radius:IsHidden()
    return true
end

function modifier_invoker_invoke_lua_aoe_radius:IsDebuff()
    return false
end

function modifier_invoker_invoke_lua_aoe_radius:IsPurgable()
    return false
end

function modifier_invoker_invoke_lua_aoe_radius:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_invoke_lua_aoe_radius:IsStunDebuff()
    return false
end

function modifier_invoker_invoke_lua_aoe_radius:RemoveOnDeath()
    return false
end

function modifier_invoker_invoke_lua_aoe_radius:DestroyOnExpire()
    return false
end

modifier_invoker_invoke_lua_cast_animation = class({})
--Classifications template
function modifier_invoker_invoke_lua_cast_animation:IsHidden()
    return true
end

function modifier_invoker_invoke_lua_cast_animation:IsDebuff()
    return false
end

function modifier_invoker_invoke_lua_cast_animation:IsPurgable()
    return false
end

function modifier_invoker_invoke_lua_cast_animation:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_invoke_lua_cast_animation:IsStunDebuff()
    return false
end

function modifier_invoker_invoke_lua_cast_animation:RemoveOnDeath()
    return false
end

function modifier_invoker_invoke_lua_cast_animation:DestroyOnExpire()
    return false
end

modifier_invoker_invoke_lua_texture = class({})
--Classifications template
function modifier_invoker_invoke_lua_texture:IsHidden()
    return true
end

function modifier_invoker_invoke_lua_texture:IsDebuff()
    return false
end

function modifier_invoker_invoke_lua_texture:IsPurgable()
    return false
end

function modifier_invoker_invoke_lua_texture:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_invoker_invoke_lua_texture:IsStunDebuff()
    return false
end

function modifier_invoker_invoke_lua_texture:RemoveOnDeath()
    return false
end

function modifier_invoker_invoke_lua_texture:DestroyOnExpire()
    return false
end

invoker_invoke_lua.int_to_texture = {
    [0] = "invoker_invoke_30lvl",
    [1] = "invoker_cold_snap",
    [2] = "invoker_emp",
    [3] = "invoker_sun_strike",
    [4] = "invoker_ghost_walk",
    [5] = "invoker_tornado",
    [6] = "invoker_alacrity",
    [7] = "invoker_chaos_meteor",
    [8] = "invoker_forge_spirit",
    [9] = "invoker_ice_wall",
    [10] = "invoker_deafening_blast",
    [11] = "invoker_nature_wall_lua",
    [12] = "invoker_comet_lua",
    [13] = "invoker_fireshtorm_lua",
    [14] = "invoker_nature_shield_lua",
    [15] = "invoker_pit_lua",
    [16] = "invoker_heallig_tree_lua",
    [17] = "invoker_heavy_wind_lua",
    [18] = "invoker_remenant_lua",
    [19] = "invoker_ball_light_lua",
    [20] = "invoker_flame_guard_lua",
    [21] = "invoker_frost_era_lua",
    [22] = "invoker_frost_blast_lua",
    [23] = "invoker_chaos_explotion_lua",
    [24] = "invoker_surge_lua",
    [25] = "invoker_storm_wind_lua",
    [26] = "invoker_tower_forge_lua",
    [27] = "invoker_black_hole_lua",
    [28] = "invoker_purge_heal_lua",
    [29] = "invoker_sprout_lua",
    [30] = "invoker_target_root_lua",
}

invoker_invoke_lua.int_to_manacost = {
    [0] = 0,
    [1] = 100,
    [2] = 125,
    [3] = 175,
    [4] = 175,
    [5] = 140,
    [6] = 90,
    [7] = 200,
    [8] = 75,
    [9] = 125,
    [10] = 250,
    [11] = 300,
    [12] = 300,
    [13] = 300,
    [14] = 300,
    [15] = 300,
    [16] = 300,
    [17] = 300,
    [18] = 300,
    [19] = 300,
    [20] = 300,
    [21] = 300,
    [22] = 300,
    [23] = 300,
    [24] = 300,
    [25] = 300,
    [26] = 300,
    [27] = 300,
    [28] = 300,
    [29] = 300,
    [30] = 300,
}