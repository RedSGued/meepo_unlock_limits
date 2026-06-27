LinkLuaModifier("modifier_fymryn_ability_5", "heroes/fymryn/fymryn_ability_5", LUA_MODIFIER_MOTION_NONE)

fymryn_ability_5 = class({})

function fymryn_ability_5:Spawn()
    if not IsServer() then return end
    if not self:IsTrained() then
        self:SetLevel(1)
    end
end

function fymryn_ability_5:GetIntrinsicModifierName()
    return "modifier_fymryn_ability_5"
end

modifier_fymryn_ability_5 = class({})
function modifier_fymryn_ability_5:IsHidden() return true end
function modifier_fymryn_ability_5:IsDebuff() return false end
function modifier_fymryn_ability_5:IsPurgable() return false end
function modifier_fymryn_ability_5:IsPurgeException() return false end
function modifier_fymryn_ability_5:IsStunDebuff() return false end
function modifier_fymryn_ability_5:RemoveOnDeath() return false end
function modifier_fymryn_ability_5:DestroyOnExpire() return false end

function modifier_fymryn_ability_5:IsAura()
    return true
end

function modifier_fymryn_ability_5:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("aoe_true_sight")
end

function modifier_fymryn_ability_5:GetModifierAura()
    return "modifier_truesight"
end
   
function modifier_fymryn_ability_5:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_fymryn_ability_5:GetAuraSearchFlags()
    return DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES + DOTA_UNIT_TARGET_FLAG_INVULNERABLE
end

function modifier_fymryn_ability_5:GetAuraSearchType()
    return DOTA_UNIT_TARGET_ALL
end

function modifier_fymryn_ability_5:GetAuraDuration()
    return 0.1
end