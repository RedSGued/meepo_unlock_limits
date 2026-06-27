item_yasha_lua = class({})

function item_yasha_lua:GetIntrinsicModifierName()
	return "modifier_item_yasha_lua"
end

modifier_item_yasha_lua = class({})

LinkLuaModifier("modifier_item_yasha_lua", "items/item_yasha_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_yasha_lua:IsHidden()
	return true
end

function modifier_item_yasha_lua:IsDebuff()
	return false
end

function modifier_item_yasha_lua:IsPurgable()
	return false
end

function modifier_item_yasha_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_yasha_lua:IsStunDebuff()
	return false
end

function modifier_item_yasha_lua:RemoveOnDeath()
	return false
end

function modifier_item_yasha_lua:DestroyOnExpire()
	return false
end

function modifier_item_yasha_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_yasha_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE
	}
end

function modifier_item_yasha_lua:GetModifierBonusStats_Agility()
	return self:GetAbility():GetSpecialValueFor("bonus_agility")
end

function modifier_item_yasha_lua:GetModifierAttackSpeedBonus_Constant()
	return self:GetAbility():GetSpecialValueFor("bonus_attack_speed")
end

function modifier_item_yasha_lua:GetModifierMoveSpeedBonus_Percentage()
	return self:GetAbility():GetSpecialValueFor("movement_speed_percent_bonus")
end