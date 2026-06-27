anessix_demon_main_spell = class({})

LinkLuaModifier("modifier_anessix_demon_main_spell", "heroes/anessix/anessix_demon_main_spell.lua", LUA_MODIFIER_MOTION_NONE)

function anessix_demon_main_spell:GetIntrinsicModifierName()
    return "modifier_anessix_demon_main_spell"
end

modifier_anessix_demon_main_spell = class({})
--Classifications template
function modifier_anessix_demon_main_spell:IsHidden()
    return true
end

function modifier_anessix_demon_main_spell:IsDebuff()
    return false
end

function modifier_anessix_demon_main_spell:IsPurgable()
    return false
end

function modifier_anessix_demon_main_spell:IsPurgeException()
    return false
end

-- Optional Classifications
function modifier_anessix_demon_main_spell:IsStunDebuff()
    return false
end

function modifier_anessix_demon_main_spell:RemoveOnDeath()
    return false
end

function modifier_anessix_demon_main_spell:DestroyOnExpire()
    return false
end

function modifier_anessix_demon_main_spell:OnCreated()
	self.max_as = self:GetAbility():GetSpecialValueFor( "maximum_attack_speed" )
	self.max_threshold = self:GetAbility():GetSpecialValueFor( "hp_threshold_max" )
end

function modifier_anessix_demon_main_spell:OnRefresh()
	self.max_as = self:GetAbility():GetSpecialValueFor( "maximum_attack_speed" )
	self.max_threshold = self:GetAbility():GetSpecialValueFor( "hp_threshold_max" )
end

function modifier_anessix_demon_main_spell:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT
    }
end

function modifier_anessix_demon_main_spell:GetModifierAttackSpeedBonus_Constant()
	local pct = math.min((100 - self:GetParent():GetHealthPercent()) / 90, 1)
	return pct * self.max_as
end