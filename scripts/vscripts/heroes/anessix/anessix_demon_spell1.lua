anessix_demon_spell1 = class({})

LinkLuaModifier("modifier_anessix_demon_spell1_aura", "heroes/anessix/anessix_demon_spell1", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_demon_spell1", "heroes/anessix/anessix_demon_spell1", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_demon_revenge_controll", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_demon_revenge_target", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)

function anessix_demon_spell1:Precache(context)
    PrecacheResource( "particle", 'particles/anessix/anessix_demon_inferno/anessix_demon_inferno_ambient.vpcf', context )
end

function anessix_demon_spell1:OnSpellStart()
    local mod = self:GetCaster():FindModifierByName("modifier_anessix_demon_revenge_controll")
    local target = mod.target
    mod:Destroy()
    local order = {
        UnitIndex = self:GetCaster():entindex(),
        OrderType = DOTA_UNIT_ORDER_ATTACK_TARGET,
        TargetIndex = target:entindex(),
    }
    ExecuteOrderFromTable( order )
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_demon_revenge_controll", {target = target:entindex()})
    self:GetCaster():FindAbilityByName("anessix_demon_spell2"):SetActivated(false)
    self:GetCaster():FindAbilityByName("anessix_demon_spell3"):SetActivated(false)
    local mod = self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_demon_spell1_aura", {})
    local pcf = ParticleManager:CreateParticle("particles/anessix/anessix_demon_inferno/anessix_demon_inferno_ambient.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(pcf, 1, Vector(300,0,0))
    mod:AddParticle(pcf, false, false, -1, false, false)
end

modifier_anessix_demon_spell1_aura = class({})
--Classifications template
function modifier_anessix_demon_spell1_aura:IsHidden()
    return true
end

function modifier_anessix_demon_spell1_aura:IsDebuff()
    return false
end

function modifier_anessix_demon_spell1_aura:IsPurgable()
    return false
end

function modifier_anessix_demon_spell1_aura:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_demon_spell1_aura:IsStunDebuff()
    return false
end

function modifier_anessix_demon_spell1_aura:RemoveOnDeath()
    return true
end

function modifier_anessix_demon_spell1_aura:DestroyOnExpire()
    return true
end

--------------------------------------------------------------------------------
-- Aura Effects
function modifier_anessix_demon_spell1_aura:IsAura()
    return true
end

function modifier_anessix_demon_spell1_aura:GetModifierAura()
    return "modifier_anessix_demon_spell1"
end

function modifier_anessix_demon_spell1_aura:GetAuraRadius()
    return self:GetAbility():GetSpecialValueFor("radius")
end

function modifier_anessix_demon_spell1_aura:GetAuraDuration()
    return 0.5
end

function modifier_anessix_demon_spell1_aura:GetAuraSearchTeam()
    return DOTA_UNIT_TARGET_TEAM_ENEMY
end

function modifier_anessix_demon_spell1_aura:GetAuraSearchType()
    return DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC
end

function modifier_anessix_demon_spell1_aura:GetAuraSearchFlags()
    return 0
end

modifier_anessix_demon_spell1 = class({})
--Classifications template
function modifier_anessix_demon_spell1:IsHidden()
    return false
end

function modifier_anessix_demon_spell1:IsDebuff()
    return true
end

function modifier_anessix_demon_spell1:IsPurgable()
    return false
end

function modifier_anessix_demon_spell1:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_demon_spell1:IsStunDebuff()
    return false
end

function modifier_anessix_demon_spell1:RemoveOnDeath()
    return true
end

function modifier_anessix_demon_spell1:DestroyOnExpire()
    return true
end

function modifier_anessix_demon_spell1:OnCreated()
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
    self.slow = self:GetAbility():GetSpecialValueFor("slow")
    if not IsServer() then
        return
    end
    self:StartIntervalThink(1)
end

function modifier_anessix_demon_spell1:OnIntervalThink()
    ApplyDamage({
        victim = self:GetParent(),
        attacker = self:GetCaster(),
        damage = self.damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
        damage_flags = 0,
        ability = self:GetAbility()
    })
end

function modifier_anessix_demon_spell1:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
    }
end

function modifier_anessix_demon_spell1:GetModifierMoveSpeedBonus_Percentage()
    return -self.slow
end