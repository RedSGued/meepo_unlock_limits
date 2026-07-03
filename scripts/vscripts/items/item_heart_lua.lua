item_heart_lua = class({})

function item_heart_lua:GetIntrinsicModifierName()
	return "modifier_item_heart_lua"
end

modifier_item_heart_lua = class({})

LinkLuaModifier("modifier_item_heart_lua", "items/item_heart_lua.lua", LUA_MODIFIER_MOTION_NONE)

--Classifications template
function modifier_item_heart_lua:IsHidden()
	return true
end

function modifier_item_heart_lua:IsDebuff()
	return false
end

function modifier_item_heart_lua:IsPurgable()
	return false
end

function modifier_item_heart_lua:IsPurgeException()
	return false
end

-- Optional Classifications
function modifier_item_heart_lua:IsStunDebuff()
	return false
end

function modifier_item_heart_lua:RemoveOnDeath()
	return false
end

function modifier_item_heart_lua:DestroyOnExpire()
	return false
end

function modifier_item_heart_lua:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_heart_lua:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
		MODIFIER_PROPERTY_HEALTH_REGEN_PERCENTAGE
	}
end

function modifier_item_heart_lua:GetModifierBonusStats_Strength()
	return self:GetAbility():GetSpecialValueFor("bonus_strength")
end

function modifier_item_heart_lua:GetModifierConstantHealthRegen()
	local hp_regen = self:GetAbility():GetSpecialValueFor("hp_regen")
	local missing_regen_pct = self:GetAbility():GetSpecialValueFor("missing_health_regen")
	local parent = self:GetParent()
	local missing_hp = parent:GetMaxHealth() - parent:GetHealth()
	return hp_regen + missing_hp * missing_regen_pct / 100
end

function modifier_item_heart_lua:GetModifierHealthRegenPercentage()
	return self:GetAbility():GetSpecialValueFor("health_regen_pct")
end