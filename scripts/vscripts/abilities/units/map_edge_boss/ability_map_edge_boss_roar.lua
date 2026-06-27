LinkLuaModifier("modifier_ability_map_edge_boss_roar", "abilities/units/map_edge_boss/ability_map_edge_boss_roar", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_ability_map_edge_boss_roar_slow", "abilities/units/map_edge_boss/ability_map_edge_boss_roar", LUA_MODIFIER_MOTION_NONE)

ability_map_edge_boss_roar = class({})

function ability_map_edge_boss_roar:Precache(context)
	PrecacheResource("particle", "particles/status_fx/status_effect_brewmaster_thunder_clap.vpcf", context)
	PrecacheResource("particle", "particles/units/heroes/hero_brewmaster/brewmaster_thunder_clap_debuff.vpcf", context)
end

function ability_map_edge_boss_roar:OnAbilityPhaseStart()
    if not IsServer() then return end
    self:GetCaster():StartGestureFadeWithSequenceSettings(ACT_DOTA_CAST_ABILITY_2)
end

function ability_map_edge_boss_roar:OnAbilityPhaseInterrupted()
    if not IsServer() then return end
    self:GetCaster():RemoveGesture(ACT_DOTA_CAST_ABILITY_2)
end

function ability_map_edge_boss_roar:OnSpellStart()
    if not IsServer() then return end
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_ability_map_edge_boss_roar", {duration = 2})
    self:GetCaster():EmitSound("Roshan.RevengeRoar")
    local units = FindUnitsInRadius(self:GetCaster():GetTeamNumber(), self:GetCaster():GetAbsOrigin(), nil, 1000, DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, 0, 0, false)
    for _, unit in ipairs(units) do
        local direction = unit:GetAbsOrigin() - self:GetCaster():GetAbsOrigin()
        direction.z = 0
        local length = direction:Length2D()
        direction = direction:Normalized()
        length = 1000 - length

        unit:AddNewModifier(
            self:GetCaster(),
            self,
            "modifier_generic_knockback_lua",
            {
                direction_x = direction.x,
                direction_y = direction.y,
                distance = length,
                height = 150,
                duration = 1.5,
            }
        )
        unit:AddNewModifier(unit, self, "modifier_ability_map_edge_boss_roar_slow", {duration = 3.5})
    end
end

modifier_ability_map_edge_boss_roar = class({})
function modifier_ability_map_edge_boss_roar:IsHidden() return true end
function modifier_ability_map_edge_boss_roar:IsPurgable() return false end
function modifier_ability_map_edge_boss_roar:IsPurgeException() return false end
function modifier_ability_map_edge_boss_roar:RemoveOnDeath() return false end
function modifier_ability_map_edge_boss_roar:CheckState()
    return
    {
        [MODIFIER_STATE_STUNNED] = true,
    }
end

modifier_ability_map_edge_boss_roar_slow = class({})
function modifier_ability_map_edge_boss_roar_slow:IsHidden() return true end
function modifier_ability_map_edge_boss_roar_slow:IsPurgable() return false end
function modifier_ability_map_edge_boss_roar_slow:IsPurgeException() return false end
function modifier_ability_map_edge_boss_roar_slow:DeclareFunctions()
    return
    {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_ability_map_edge_boss_roar_slow:GetModifierMoveSpeedBonus_Percentage()
    return -100
end

function modifier_ability_map_edge_boss_roar_slow:GetStatusEffectName()
    return "particles/status_fx/status_effect_brewmaster_thunder_clap.vpcf"
end

function modifier_ability_map_edge_boss_roar_slow:GetEffectName()
    return "particles/units/heroes/hero_brewmaster/brewmaster_thunder_clap_debuff.vpcf"
end

function modifier_ability_map_edge_boss_roar_slow:GetEffectAttachType()
    return PATTACH_ABSORIGIN_FOLLOW
end

function modifier_ability_map_edge_boss_roar_slow:StatusEffectPriority()
    return 3
end
