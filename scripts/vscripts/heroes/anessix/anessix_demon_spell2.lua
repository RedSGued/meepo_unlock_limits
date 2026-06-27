anessix_demon_spell2 = class({})

LinkLuaModifier("modifier_anessix_demon_spell2", "heroes/anessix/anessix_demon_spell2", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_demon_revenge_controll", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)
LinkLuaModifier("modifier_anessix_demon_revenge_target", "heroes/anessix/anessix_demon_revenge.lua", LUA_MODIFIER_MOTION_NONE)

function anessix_demon_spell2:Precache(context)
    PrecacheResource( "particle", 'particles/anessix/anessix_demon_rage/anessix_demon_rage_ambient.vpcf', context )
end

function anessix_demon_spell2:OnSpellStart()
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
    self:GetCaster():FindAbilityByName("anessix_demon_spell1"):SetActivated(false)
    self:GetCaster():FindAbilityByName("anessix_demon_spell3"):SetActivated(false)
    self:GetCaster():AddNewModifier(self:GetCaster(), self, "modifier_anessix_demon_spell2", {})
    local pcf = ParticleManager:CreateParticle("particles/anessix/anessix_demon_rage/anessix_demon_rage_ambient.vpcf", PATTACH_POINT_FOLLOW, self:GetCaster())
    ParticleManager:SetParticleControl(pcf, 1, Vector(135,0,0))
    ParticleManager:ReleaseParticleIndex(pcf)
end

modifier_anessix_demon_spell2 = class({})
--Classifications template
function modifier_anessix_demon_spell2:IsHidden()
    return true
end

function modifier_anessix_demon_spell2:IsDebuff()
    return false
end

function modifier_anessix_demon_spell2:IsPurgable()
    return false
end

function modifier_anessix_demon_spell2:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_demon_spell2:IsStunDebuff()
    return false
end

function modifier_anessix_demon_spell2:RemoveOnDeath()
    return true
end

function modifier_anessix_demon_spell2:DestroyOnExpire()
    return true
end

function modifier_anessix_demon_spell2:OnCreated()
    self.armor = self:GetAbility():GetSpecialValueFor("armor")
    self.damage = self:GetAbility():GetSpecialValueFor("damage")
end

function modifier_anessix_demon_spell2:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
        MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS
    }
end

function modifier_anessix_demon_spell2:GetModifierPreAttack_BonusDamage()
    return self.damage
end

function modifier_anessix_demon_spell2:GetModifierPhysicalArmorBonus()
    return self.armor
end