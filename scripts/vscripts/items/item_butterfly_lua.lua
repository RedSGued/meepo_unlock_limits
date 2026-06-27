item_butterfly_lua = class({})

function item_butterfly_lua:GetIntrinsicModifierName()
	return "modifier_item_butterfly_lua"
end

modifier_item_butterfly_lua = class({})

LinkLuaModifier("modifier_item_butterfly_lua", "items/item_butterfly_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_butterfly_lua:IsHidden()
	return true
end

function modifier_item_butterfly_lua:IsDebuff()
	return false
end

function modifier_item_butterfly_lua:IsPurgable()
	return false
end

function modifier_item_butterfly_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_butterfly_lua:IsStunDebuff()
	return false
end

function modifier_item_butterfly_lua:RemoveOnDeath()
	return false
end

function modifier_item_butterfly_lua:DestroyOnExpire()
	return false
end

function modifier_item_butterfly_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_butterfly_lua:OnCreated()
	self.base_attack_speed = GetUnitKeyValuesByName(self:GetParent():GetUnitName())["BaseAttackSpeed"]
end

function modifier_item_butterfly_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS
	}
end

function modifier_item_butterfly_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_attack_speed_pct") / 100 * (self.base_attack_speed + self:GetParent():GetAgility())
end

function modifier_item_butterfly_lua:GetModifierPreAttack_BonusDamage()
	return self:GetAbility():GetSpecialValueFor("bonus_damage")
end

function modifier_item_butterfly_lua:GetModifierEvasion_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_evasion")
end

function modifier_item_butterfly_lua:GetModifierBonusStats_Agility()
	return self:GetAbility():GetSpecialValueFor("bonus_agility")
end
