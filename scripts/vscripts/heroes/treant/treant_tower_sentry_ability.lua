LinkLuaModifier("modifier_treant_tower_sentry_ability", "heroes/treant/treant_tower_sentry_ability", LUA_MODIFIER_MOTION_NONE)

treant_tower_sentry_ability = class({})

function treant_tower_sentry_ability:GetIntrinsicModifierName()
    return "modifier_treant_tower_sentry_ability"
end

modifier_treant_tower_sentry_ability = class({})

function modifier_treant_tower_sentry_ability:IsHidden() return true end
function modifier_treant_tower_sentry_ability:IsPurgable() return false end
function modifier_treant_tower_sentry_ability:IsPurgeException() return false end

function modifier_treant_tower_sentry_ability:IsAura()
    return true
end

function modifier_treant_tower_sentry_ability:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_DAMAGEOUTGOING_PERCENTAGE,
        MODIFIER_PROPERTY_INCOMING_DAMAGE_PERCENTAGE
    }
end

function modifier_treant_tower_sentry_ability:GetModifierDamageOutgoing_Percentage(event)
    if not IsServer() then return end
    if not event.target then return 0 end
    if event.target:IsBuilding() then
        return -175
    end
    return 0
end

function modifier_treant_tower_sentry_ability:GetModifierIncomingDamage_Percentage(event)
    if not IsServer() then return end
    if not event.attacker then return 0 end
    if event.attacker:IsBuilding() then
        return -80
    end
    return 0
end

function modifier_treant_tower_sentry_ability:GetAuraRadius()
    return 900
end

function modifier_treant_tower_sentry_ability:GetModifierAura()
    return "modifier_truesight"
end
 
function modifier_treant_tower_sentry_ability:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_treant_tower_sentry_ability:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES
end

function modifier_treant_tower_sentry_ability:GetAuraSearchType()
    return DOTA_UNIT_TARGET_ALL
end

function modifier_treant_tower_sentry_ability:GetAuraDuration()
    return 0
end